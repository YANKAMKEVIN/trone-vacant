"""Personnages repris par le calcul (reprise_personnage.py) : visage sans éclats, peau unie, cheveux sombres."""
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
from corps_etonde import image_de, lire  # noqa: E402
from couronne import carte_rayons, geodesique  # noqa: E402
from couronne import lire as rayons  # noqa: E402
from glb_alleger import read_glb  # noqa: E402
from ras import tresses  # noqa: E402
from modele_visage import rayons_peints  # noqa: E402
from raster import interpolate, rasterize  # noqa: E402
from reprise_personnage import PART_HAUT, centre_uv, encolure, miroir, plis, unir  # noqa: E402
from retouche_visage import LUMA, ellipse, flou  # noqa: E402
from texture import hex_rgb  # noqa: E402

REPRISES = json.loads((ROOT / "data/personnages/reprises.json").read_text(encoding="utf-8"))["personnages"]


def peinture(id_: str) -> np.ndarray:
    gltf, blob = read_glb(str(ROOT / f"assets/personnages/{id_}/{id_}.glb"))
    noeud = gltf["nodes"][hd.find(gltf, "Visage")]
    return image_de(gltf, blob, gltf["meshes"][noeud["mesh"]]["primitives"][0])[1]


class ReprisesTest(unittest.TestCase):
    def test_no_dark_flakes_left_on_the_cheeks(self) -> None:
        # Le défaut d'origine : une joue couverte d'éclats noirs, l'autre peinte en orange.
        for id_, r in REPRISES.items():
            image, t = peinture(id_), r["tete"]
            lum = image @ LUMA
            for x, y in t["joues"]:
                for cx in (x, 2 * t["axe"] - x):
                    joue = ellipse(lum.shape, cx, y, 45, 45)
                    fin = np.abs(lum - flou(lum, 6))[joue]
                    self.assertLess(np.percentile(fin, 99), 0.06, f"{id_} : joue en {cx}")

    def test_both_cheeks_share_one_tone(self) -> None:
        for id_, r in REPRISES.items():
            image, t = peinture(id_), r["tete"]
            for x, y in t["joues"]:
                a, b = (image[ellipse(image.shape[:2], cx, y, 45, 45)].mean(0) for cx in (x, 2 * t["axe"] - x))
                self.assertLess(np.abs(a - b).max(), 0.05, id_)

    def test_mask_says_skin_on_cheeks_and_never_on_eyes(self) -> None:
        for id_, r in REPRISES.items():
            m = np.asarray(Image.open(ROOT / f"assets/personnages/{id_}/{id_}_visage_peau.png").convert("RGB")) / 255
            for x, y in r["tete"]["joues"]:
                self.assertGreater(m[y // 2, x // 2, 0], 0.9, id_)
            for x, y, *_ in r["tete"]["yeux"]:
                self.assertLess(m[y // 2, x // 2, 0], 0.3, id_)


    def test_shared_body_keeps_one_skin(self) -> None:
        # Yandé et Ngambi portent le corps de Ramata : bras pâles sous un visage foncé sinon.
        for id_, r in REPRISES.items():
            m = Image.open(ROOT / f"assets/personnages/{id_}/{id_}_peau.png").convert("RGB")
            for nom in r.get("variantes", []):
                image = Image.open(ROOT / f"assets/personnages/variantes/{nom}.jpg").convert("RGB")
                peau = np.asarray(m.resize(image.size))[..., 0] > 250
                ton = np.median((np.asarray(image, float) / 255)[peau], 0)
                self.assertLess(np.abs(ton - hex_rgb(r["corps"]["peau"])).max(), 0.06, nom)

    def test_no_pale_skin_left_at_the_armhole(self) -> None:
        # Liseré blanc de Ramata : l'ancienne chair claire restait entre la tunique et le bras.
        gltf, blob = read_glb(str(ROOT / "assets/personnages/ramata/ramata.glb"))
        noeud = gltf["nodes"][hd.body_index(gltf)]
        corps = lire(gltf, blob, noeud)
        image = image_de(gltf, blob, gltf["meshes"][noeud["mesh"]]["primitives"][0])[1]
        h, w = image.shape[:2]
        ids, bary, _ = rasterize((corps["uv"] % 1.0)[corps["tri"]] * [w, h], None, w, h)
        pos = interpolate(corps["pos"].astype(np.float32), corps["tri"], ids, bary)
        x, y = pos[..., 0], pos[..., 1]
        bord = (ids >= 0) & (np.abs(x) > 0.13) & (np.abs(x) < 0.2) & (y > 1.28) & (y < 1.38)
        sature = 1 - image.min(-1) / np.maximum(image.max(-1), 0.03)
        pale = bord & (image @ LUMA > 0.42) & (sature > 0.3) & (image[..., 1] > 0.6 * image[..., 0])
        self.assertLess(pale.sum() / bord.sum(), 0.01)

    def test_no_sculpted_tail_left(self) -> None:
        # Queue de cheveux de Ramata en « corne » : rien ne dépasse derrière la tête sous le chignon.
        gltf, blob = read_glb(str(ROOT / "assets/personnages/ramata/ramata.glb"))
        p = lire(gltf, blob, gltf["nodes"][hd.find(gltf, "Visage")])["pos"]
        self.assertGreater(p[p[:, 1] < 1.62, 2].min(), -0.12)


    def test_grown_tidiane_matches_the_child(self) -> None:
        # Défaut d'origine : peau claire, chignon brun. Enfant : peau foncée, torsades noires.
        image = peinture("tidiane_adulte")
        self.assertLess(image[40:240].max(-1).mean(), 0.16)
        self.assertLess((image[665, 1235] @ LUMA), 0.4)

    def test_grown_tidiane_has_brown_eyes(self) -> None:
        # Défaut : iris gris-bleu de jour comme de nuit.
        image, t = peinture("tidiane_adulte"), REPRISES["tidiane_adulte"]["tete"]
        x, y, rayon = t["oeil"]["iris"]
        for cx in (x, 2 * t["axe"] - x):
            iris = image[ellipse(image.shape[:2], cx, y + rayon * 0.68, 7, 3)].mean(0)
            self.assertGreater(iris[0], iris[2] * 1.5)

    def test_shaved_hair_fades_into_the_skin(self) -> None:
        # Défaut : « bonnet » noir à frange dure ; la peau se devine sous les cheveux ras de Boué.
        lum = peinture("boue") @ LUMA
        axe = REPRISES["boue"]["tete"]["axe"]
        colonne = lum[60:330, axe - 40:axe + 40].mean(1)
        self.assertGreater(np.count_nonzero((colonne > 0.14) & (colonne < 0.26)), 25)
        self.assertLess(np.abs(np.diff(colonne)).max(), 0.03)

    def test_grown_tidiane_has_a_closed_skull(self) -> None:
        # Crâne repris de Boué : aucune direction vide au-dessus du visage, ni pointe derrière le cou.
        gltf, blob = read_glb(str(ROOT / "assets/personnages/tidiane_adulte/tidiane_adulte.glb"))
        m = lire(gltf, blob, gltf["nodes"][hd.find(gltf, "Visage")])
        centre, _ = centre_uv(m["pos"], m["uv"], PART_HAUT)
        d = geodesique(12)[0]
        rayon = rayons(carte_rayons(m["pos"], m["tri"], centre), d[(d[:, 1] > -0.4) & (d[:, 1] < 0.99)])
        self.assertGreater(rayon.min(), 0.05)
        cou = m["pos"][m["pos"][:, 1] < centre[1] - 0.08] - centre
        self.assertGreater(cou[:, 2].min(), -0.11)
        self.assertTrue(np.allclose(np.linalg.norm(m["nrm"], axis=1), 1, atol=0.02))


class OutilsTest(unittest.TestCase):
    def test_relief_ignores_hidden_faces(self) -> None:
        # Bug : des faces cachées sur la même place de la carte peignaient un camouflage sur le visage.
        d, tri = geodesique(8)
        piece = {"pos": np.vstack([d * 0.1, d * 0.06]), "tri": np.vstack([tri, tri + len(d)])}
        rayon = rayons_peints(piece, (64, 128), np.zeros(3), 0.1)
        self.assertGreater(rayon[4:50].min(), 0.095)

    def test_braids_meet_at_the_bun(self) -> None:
        r = {"vers": [0, 0.75, -0.75], "nombre": 26, "brins": 60}
        t = np.linspace(-0.6, 0.6, 400)
        front = np.stack([np.sin(t), np.full(400, 0.8), np.cos(t)], 1)
        relief, _ = tresses(front / np.linalg.norm(front, axis=1, keepdims=True), r)
        sillons = np.count_nonzero(np.diff((relief < 0.4).astype(int)) == 1)
        self.assertGreaterEqual(sillons, 3)

    def test_mirror_keeps_the_good_half(self) -> None:
        image = np.zeros((4, 100, 3))
        image[:, 60:] = 1
        out = miroir(image, 50, "droite")
        self.assertTrue(np.allclose(out[:, 80], 1) and np.allclose(out[:, 20], 1))
        self.assertTrue(np.allclose(out[:, 55], 0, atol=0.01))

    def test_even_tone_removes_a_wide_stain(self) -> None:
        image = np.full((80, 80, 3), 0.4)
        image[:, 40:] *= [1.5, 1.0, 0.7]
        out = unir(image, np.ones((80, 80), bool), np.array([0.4, 0.4, 0.4]), 6, 1.0)
        self.assertLess(np.abs(out[40, 70] - 0.4).max(), 0.01)

    def test_folds_ignore_the_neighbour_piece(self) -> None:
        lum = np.full((60, 60), 0.2)
        lum[:, 30:] = 0.6
        lab = np.where(np.arange(60)[None] < 30, 1, 2) * np.ones((60, 1), int)
        self.assertTrue(np.allclose(plis(lum, np.ones((60, 60), bool), lab, 8, 1.0), 1, atol=0.01))

    def test_neckline_is_lower_in_front(self) -> None:
        b = {"z": 0, "devant": 1.25, "dos": 1.3, "haut": 1.35, "large": 0.12}
        h = encolure(np.array([[[0, 1.28, 0.1], [0, 1.28, -0.1], [0.2, 1.4, 0]]]), b)[0]
        self.assertTrue(h[0] > 0 > h[1] and h[2] < 0)


if __name__ == "__main__":
    unittest.main()
