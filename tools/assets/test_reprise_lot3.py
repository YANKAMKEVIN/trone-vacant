"""Défauts vus à la revue du lot 3 (Boué, Tidiane adulte) : ils ne doivent pas revenir."""
import json
import sys
import unittest
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE / "coiffure"), str(HERE / "visage")]
import reprise_personnage as rp  # noqa: E402
from coiffure_hd import body_index, find  # noqa: E402
from corps_etonde import lire  # noqa: E402
from couronne import geodesique  # noqa: E402
from glb_alleger import read_glb  # noqa: E402
from modele_visage import lisser_normales  # noqa: E402
from PIL import Image  # noqa: E402
from ras import sommet  # noqa: E402
from texture import hex_rgb  # noqa: E402

ASSETS = HERE.parent.parent / "assets/personnages"
REGLAGES = json.loads((HERE.parent.parent / "data/personnages/reprises.json").read_text())["personnages"]


def teinte(code: str) -> tuple[float, float]:
    """(teinte, saturation) lues par le matériau, en valeurs linéaires ; teinte négative : vers le violet."""
    r, v, b = np.where((c := hex_rgb(code)) <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    haut, bas = max(r, v, b), min(r, v, b)
    return ((v - b) / (haut - bas) / 6, (haut - bas) / haut)


class Lot3(unittest.TestCase):
    def test_dark_cloth_never_reads_as_gloss_leather(self) -> None:
        # Blocs gris la nuit : teinte au seuil du cuir (0,02), que le bruit JPEG franchit par carrés.
        boue, tidiane = REGLAGES["boue"]["corps"]["zones"], REGLAGES["tidiane_adulte"]["corps"]
        for code in [boue[2]["couleur"], boue[3]["couleur"], tidiane["zones"][0]["couleur"], tidiane["sellerie"]["sangle"]]:
            self.assertLess(teinte(code)[0], 0.012, code)
        for nom in ("boue", "tidiane_adulte"):
            self.assertLess(teinte(REGLAGES[nom]["tete"]["cheveux"]["couleur"])[1], 0.25, nom)

    def test_a_slit_in_the_cloth_is_filled(self) -> None:
        lum = np.full((80, 80), 0.4)
        lum[30:50, 40:43] = 0.1
        plein = rp.combler(lum, np.ones((80, 80), bool), np.zeros((80, 80), bool))
        self.assertGreater(plein[30:50, 40:43].min(), 0.35)

    def test_the_collar_never_mixes_three_colours(self) -> None:
        # Compression en blocs de 4 texels : crème, galon et tunique ensemble y devenaient des carrés gris.
        for r in REGLAGES.values():
            for z in r["corps"]["zones"]:
                if "motif" in z:
                    self.assertGreaterEqual(z["motif"]["marge"], 0.01)

    def test_the_armhole_border_has_no_gap(self) -> None:
        # Creux derrière l'épaule, plus près du corps que la bande : il restait couleur de tunique.
        zones = REGLAGES["boue"]["corps"]["zones"]
        galon = [z for z in zones if z["couleur"] == zones[2]["couleur"] and "motif" not in z]
        creux = np.array([[[x, y, -0.117] for x in (0.177, 0.184, 0.195)] for y in (1.27, 1.3)])
        self.assertTrue(np.any([rp.boite(creux, z) for z in galon], 0).all())

    def test_hair_mask_has_no_speckles(self) -> None:
        for nom in ("boue", "tidiane_adulte"):
            m = np.asarray(Image.open(ASSETS / nom / f"{nom}_visage_peau.png").convert("RGB"), float)[..., 0]
            front = m[40:200, 420:620]  # du sommet au front : le masque ne fait que monter
            self.assertLess(np.maximum(front[:-1] - front[1:], 0).max(), 40, nom)

    def test_the_crown_is_not_stretched(self) -> None:
        d, tri = geodesique(8)
        lon, lat = np.arctan2(d[:, 0], d[:, 2]), np.arcsin(d[:, 1])
        uv = np.stack([0.5 + lon / 6.283, 0.55 * (1 - lat / 1.571)], 1)
        neuf = sommet({"pos": d * 0.1, "nrm": d, "uv": uv, "w": d, "tri": tri}, np.zeros(3), 60)
        haut = neuf["pos"][neuf["tri"]][:, :, 1].min(1) > 0.0995 * np.sin(np.radians(75))
        self.assertTrue(haut.any())
        self.assertLess(np.ptp(neuf["uv"][neuf["tri"][haut]], 1).max(), 0.1)
        self.assertEqual(len(neuf["tri"]), len(tri))

    def test_a_crease_under_the_eye_is_softened(self) -> None:
        g = np.stack(np.meshgrid(np.arange(9), np.arange(9)), -1).reshape(-1, 2).astype(float)
        tri = [(a, a + 1, a + 9) for y in range(8) for a in range(y * 9, y * 9 + 8)]
        nrm = np.tile([0.0, 0, 1], (81, 1))
        nrm[40] = [1.0, 0, 0]
        piece = {"pos": np.c_[g, np.zeros(81)], "nrm": nrm, "uv": g / 8 * 0.9, "tri": np.array(tri)}
        neuf = lisser_normales(piece, [[45, 45, 20, 20]], 45, (100, 100))
        self.assertGreater(neuf[40, 2], 0.9)
        np.testing.assert_allclose(neuf[0], nrm[0], atol=1e-6)

    def test_neck_paint_is_one_tone(self) -> None:
        g, b = read_glb(str(ASSETS / "boue/boue.glb"))
        n = g["nodes"][body_index(g)]
        self.assertIsNotNone(find(g, "Visage"))
        c = lire(g, b, n)
        im = np.asarray(Image.open(ASSETS / "boue/boue_0.jpg").convert("RGB"), float)
        cou = c["uv"][(c["pos"][:, 1] > 1.40) & (np.abs(c["pos"][:, 0]) < 0.05)] % 1
        ton = im[(cou[:, 1] * 1023).astype(int), (cou[:, 0] * 1023).astype(int)]
        self.assertLess(ton.std(0).max(), 6, "un rectangle d'un autre ton se voyait sur le cou")


if __name__ == "__main__":
    unittest.main()
