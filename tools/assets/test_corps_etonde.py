"""Corps de Mère Étondè et de Mère Aya (corps_etonde.py) : étoffe à elle, aucun or, colliers posés sur le corps."""
from __future__ import annotations

import json
import sys
import unittest
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path[:0] = [str(HERE), str(HERE / "coiffure"), str(HERE / "visage")]
import coiffure_hd as hd  # noqa: E402
import corps_etonde as ce  # noqa: E402
from glb_alleger import read_glb  # noqa: E402

DOSSIER = ROOT / "assets/personnages/etonde"


class EtondeTest(unittest.TestCase):
    def test_no_metal_on_the_skin(self) -> None:
        """Bug : l'étoffe dorée de la tenue débordait sur la peau, rendue en métal (bras chromés)."""
        for nom in ("etonde_0", "etonde_visage"):
            image = np.asarray(Image.open(DOSSIER / f"{nom}.jpg").convert("RGB"), float) / 255
            r, v, b = image[..., 0], image[..., 1], image[..., 2]
            dore = (r > 0.55) & (v > 0.6 * r) & (b < 0.55 * r)
            self.assertLess(dore.mean(), 0.0005, nom)

    def test_she_no_longer_shares_the_armed_body(self) -> None:
        fiche = json.loads((ROOT / "data/personnages/modeles.json").read_text(encoding="utf-8"))
        texte = json.dumps(fiche.get("etonde", fiche.get("modeles", {}).get("etonde")))
        self.assertIn("etonde/etonde.glb", texte)
        self.assertNotIn("tenue", texte)

    def test_arms_are_skin_in_the_mask(self) -> None:
        gltf, blob = read_glb(str(DOSSIER / "etonde.glb"))
        corps = ce.lire(gltf, blob, gltf["nodes"][hd.body_index(gltf)])
        masque = np.asarray(Image.open(DOSSIER / "etonde_peau.png").convert("RGB"), float)[..., 0] / 255
        h, w = masque.shape
        x = np.abs(corps["pos"][:, 0])
        main = corps["uv"][(x > 0.68) & (corps["pos"][:, 1] > 1)] % 1
        valeurs = masque[np.minimum((main[:, 1] * h).astype(int), h - 1), np.minimum((main[:, 0] * w).astype(int), w - 1)]
        self.assertGreater((valeurs > 0.5).mean(), 0.95)

    def test_neckline_is_a_clean_curve(self) -> None:
        """Défaut : encolure en bande bleu sombre à bord déchiqueté."""
        r = json.loads((ROOT / "data/personnages/corps_etonde.json").read_text(encoding="utf-8"))["tenue"]
        gltf, blob = read_glb(str(DOSSIER / "etonde.glb"))
        noeud = gltf["nodes"][hd.body_index(gltf)]
        corps = ce.lire(gltf, blob, noeud)
        image = ce.image_de(gltf, blob, gltf["meshes"][noeud["mesh"]]["primitives"][0])[1]
        h, w = image.shape[:2]
        ids, bary, _ = ce.rasterize((corps["uv"] % 1.0)[corps["tri"]] * [w, h], None, w, h)
        pos = ce.interpolate(corps["pos"].astype(np.float32), corps["tri"], ids, bary)
        ecart = ce.bord_robe(pos, r["encolure"])
        haut = (ids >= 0) & (pos[..., 1] > 1.25)
        bleu = image[..., 2] > image[..., 0] * 1.3
        self.assertGreater(bleu[haut & (ecart < -0.004)].mean(), 0.97)
        self.assertLess(bleu[haut & (ecart > 0.004)].mean(), 0.02)
        self.assertLess((image[haut & (ecart < -0.012)][:, 2] < 0.5).mean(), 0.05)  # plus de bande sombre

    def test_ray_stops_at_the_first_surface(self) -> None:
        pos = np.array([[-1, -1, 0], [1, -1, 0], [0, 1, 0], [-1, -1, 1], [1, -1, 1], [0, 1, 1]], float)
        tri = np.array([[0, 1, 2], [3, 4, 5]])
        p = ce.pose(np.array([0, 0, 5.0]), np.array([0, 0, -1.0]), pos, tri)
        self.assertTrue(np.allclose(p, [0, 0, 1]))
        self.assertTrue(np.isnan(ce.pose(np.array([5.0, 0, 5]), np.array([0, 0, -1.0]), pos, tri)).all())

    def test_hanging_end_keeps_the_cloth(self) -> None:
        """Bug : le bout du foulard partageait la carte de la nuque et sortait couleur de peau."""
        tete = {"pos": np.array([[0, 0, 0], [1, 0, 0], [0, 1, 0], [0, 0, -1], [1, 0, -1.0]]), "nrm": np.ones((5, 3)),
                "uv": np.full((5, 2), 0.7), "w": np.ones((5, 1)), "tri": np.array([[0, 1, 2], [3, 4, 0]])}
        out = ce.pan(tete, -0.5, 0.25)
        self.assertTrue(np.allclose(out["uv"][out["tri"][1], 1], 0.45))
        self.assertTrue(np.allclose(out["uv"][out["tri"][0], 1], 0.7))

    def test_no_scarf_line_across_the_face(self) -> None:
        """Bug : un filet d'étoffe d'un texel traversait le nez, entre le tracé du visage et le cou."""
        for nom in ("etonde", "mere_aya"):
            v = ce.reglages(nom)["visage"]
            face, _ = ce.tete(np.full((1024, 2048, 3), 0.3), v)
            bande = face[650:720, 1000:1060] @ ce.LUMA
            self.assertLess(np.ptp(np.median(bande, 1)), 0.02, nom)


class AyaTest(unittest.TestCase):
    """Défaut : avant-bras doré ou noir sous un visage brun, foulard taché de brun, nuque blanche."""

    def setUp(self) -> None:
        self.dossier = ROOT / "assets/personnages/mere_aya"
        self.gltf, self.blob = read_glb(str(self.dossier / "mere_aya.glb"))

    def lu(self, corps: dict, choix: np.ndarray, image: np.ndarray) -> np.ndarray:
        h, w = image.shape[:2]
        uv = corps["uv"][choix] % 1
        return image[np.minimum((uv[:, 1] * h).astype(int), h - 1), np.minimum((uv[:, 0] * w).astype(int), w - 1)]

    def test_arms_match_the_face(self) -> None:
        corps = ce.lire(self.gltf, self.blob, self.gltf["nodes"][hd.body_index(self.gltf)])
        image = np.asarray(Image.open(self.dossier / "mere_aya_0.jpg").convert("RGB"), float) / 255
        masque = np.asarray(Image.open(self.dossier / "mere_aya_peau.png").convert("RGB"), float)[..., 0] / 255
        x, haut = np.abs(corps["pos"][:, 0]), corps["pos"][:, 1] > 1
        face = np.asarray(Image.open(self.dossier / "mere_aya_visage.jpg").convert("RGB"), float) / 255
        ton = np.median(face[560:640, 860:960].reshape(-1, 3), 0)
        peau = json.loads((ROOT / "data/personnages/peau.json").read_text(encoding="utf-8"))["personnages"]
        mesure = ce.hex_rgb(peau["mere_aya"]["mesuree"])
        self.assertLess(np.abs(ton - mesure).max(), 0.05)
        for zone in (haut & (x > 0.25) & (x < 0.45), haut & (x > 0.68)):
            self.assertGreater((self.lu(corps, zone, masque) > 0.5).mean(), 0.95)
            # L'outil garde un modelé de ±16 % sur la peau (`tenue`) : 0,07 au plus sur le rouge.
            self.assertLess(np.abs(np.median(self.lu(corps, zone, image), 0) - mesure).max(), 0.07)

    def test_scarf_is_cloth_and_nape_is_skin(self) -> None:
        masque = np.asarray(Image.open(self.dossier / "mere_aya_visage_peau.png").convert("RGB"), float)[..., 0] / 255
        self.assertLess(masque[:150].max(), 0.05)
        self.assertGreater(masque[360:].min(), 0.9)


if __name__ == "__main__":
    unittest.main()
