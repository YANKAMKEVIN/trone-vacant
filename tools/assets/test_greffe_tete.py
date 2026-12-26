"""Tête greffée de Tchakounté (greffe_tete.py) : cou fermé, toque posée, rien qui vire à l'or."""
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
import greffe_tete as gt  # noqa: E402
from corps_etonde import lire  # noqa: E402
from glb_alleger import read_glb  # noqa: E402

DOSSIER = ROOT / "assets/personnages/tchakounte"
R = json.loads((ROOT / "data/personnages/greffes_tete.json").read_text(encoding="utf-8"))["tetes"]["tchakounte"]


class GreffeTest(unittest.TestCase):
    def test_both_files_carry_the_same_head(self) -> None:
        tetes = []
        for nom in ("tchakounte", "tchakounte_haut"):
            gltf, blob = read_glb(str(DOSSIER / f"{nom}.glb"))
            tetes.append(lire(gltf, blob, gltf["nodes"][hd.find(gltf, "Visage")]))
            corps = lire(gltf, blob, gltf["nodes"][hd.body_index(gltf)])
            vus = corps["pos"][np.unique(corps["tri"])]
            self.assertLess(vus[np.abs(vus[:, 0]) < 0.06, 1].max(), 1.53, nom + " : reste de l'ancienne tête")
        self.assertTrue(np.allclose(tetes[0]["pos"], tetes[1]["pos"]))
        haut = tetes[0]["pos"][:, 1] > 1.6
        self.assertTrue((tetes[0]["w"][haut].max(1) > 0.99).all())  # la tête suit un seul os

    def test_no_gold_on_the_leather(self) -> None:
        """Bug : le tablier fauve passait le seuil de l'or et sortait chromé."""
        for nom in ("tchakounte_0", "tchakounte_haut_0"):
            image = np.asarray(Image.open(DOSSIER / f"{nom}.jpg").convert("RGB"), float) / 255
            haut, bas = image.max(-1), image.min(-1)
            jaune = (image[..., 0] >= image[..., 1]) & (image[..., 1] > bas + 0.4 * (haut - bas))
            self.assertLess((jaune & (haut > 0.5) & (haut - bas > 0.5 * haut)).mean(), 0.002, nom)

    def test_cap_goes_around_the_skull(self) -> None:
        a = np.linspace(-np.pi, np.pi, 200)
        y = np.repeat(np.linspace(1.60, 1.70, 8), 200)
        crane = np.stack([np.tile(np.sin(a), 8) * 0.08, y, np.tile(np.cos(a), 8) * 0.1 + R["toque"]["axe_z"]], 1)
        t = gt.toque(crane, R["toque"], np.array([1.0]))
        rayon = np.hypot(t["pos"][:, 0] / 0.08, (t["pos"][:, 2] - R["toque"]["axe_z"]) / 0.1)
        mur = (t["pos"][:, 1] > R["toque"]["bas_y"] + 0.002) & (t["pos"][:, 1] < R["toque"]["bas_y"] + 0.02)
        self.assertGreater(rayon[mur].min(), 0.95)  # la toque se resserre vers le haut
        dehors = t["pos"] - [0, 1.66, R["toque"]["axe_z"]]
        self.assertGreater(((t["nrm"] * dehors).sum(1)[mur] > 0).mean(), 0.99)

    def test_points_are_pulled_into_the_neck(self) -> None:
        pos = np.array([[0.2, 1.45, -0.045], [0.0, 1.45, -0.045]])
        gt.rentrer(pos, np.ones(2), R["cou"])
        self.assertLess(abs(pos[0, 0]), np.interp(1.45, *np.array(R["cou"]["anneaux"]).T[:2]))
        self.assertEqual(pos[1, 0], 0.0)


class TablierTest(unittest.TestCase):
    def test_straps_are_even_leather(self) -> None:
        """Défaut : pavés roses et gris sur les bretelles, visibles de près."""
        dossier = Path(__file__).resolve().parents[2] / "assets/personnages/tchakounte"
        for nom in ("tchakounte", "tchakounte_haut"):
            gltf, blob = gt.read_glb(str(dossier / f"{nom}.glb"))
            noeud = gltf["nodes"][gt.hd.body_index(gltf)]
            corps = gt.lire(gltf, blob, noeud)
            image = gt.image_de(gltf, blob, gltf["meshes"][noeud["mesh"]]["primitives"][0])[1]
            h, w = image.shape[:2]
            ids, bary, _ = gt.rasterize((corps["uv"] % 1.0)[corps["tri"]] * [w, h], None, w, h)
            pos = gt.interpolate(corps["pos"].astype(np.float32), corps["tri"], ids, bary)
            x, y = np.abs(pos[..., 0]), pos[..., 1]
            cuir = image[(ids >= 0) & (x > 0.075) & (x < 0.098) & (y > 1.375) & (y < 1.43)]
            teinte = cuir[:, 1] / np.maximum(cuir[:, 0], 0.03)
            self.assertLess(np.ptp(np.percentile(teinte, [5, 95])), 0.08, nom)


if __name__ == "__main__":
    unittest.main()
