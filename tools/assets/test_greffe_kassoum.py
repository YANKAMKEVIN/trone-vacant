"""Tête greffée de Kassoum (greffe_kassoum.py) : des yeux lisibles, une peau d'un seul ton, une cape sans peau."""
from __future__ import annotations

import sys
import unittest
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE / "coiffure"), str(HERE / "visage")]
import coiffure_hd as hd  # noqa: E402
import greffe_kassoum as gk  # noqa: E402
from corps_etonde import image_de, lire  # noqa: E402
from glb_alleger import read_glb  # noqa: E402


class KassoumTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.r = gk.reglages()
        gltf, blob = read_glb(str(gk.DOSSIER / "kassoum.glb"))
        cls.pieces = {}
        for nom, i in (("corps", hd.body_index(gltf)), ("visage", hd.find(gltf, "Visage"))):
            noeud = gltf["nodes"][i]
            prim = gltf["meshes"][noeud["mesh"]]["primitives"][0]
            cls.pieces[nom] = (lire(gltf, blob, noeud), image_de(gltf, blob, prim)[1])

    def test_eyes_have_white_and_iris(self) -> None:
        """Bug : deux traînées sombres à la place des yeux, en gros plan au camp."""
        lum = self.pieces["visage"][1] @ gk.LUMA
        for x, y, rx, ry in self.r["yeux"]:
            oeil = lum[y - ry : y + ry, x - rx : x + rx]
            self.assertGreater(np.percentile(oeil, 98), 0.5)
            self.assertLess(np.percentile(oeil, 5), 0.15)

    def test_nothing_left_of_the_old_head(self) -> None:
        corps = self.pieces["corps"][0]
        vus = corps["pos"][np.unique(corps["tri"])]
        self.assertLess(vus[np.abs(vus[:, 0]) < 0.06, 1].max(), 1.53)
        tete = self.pieces["visage"][0]
        self.assertTrue((tete["w"][tete["pos"][:, 1] > 1.56].max(1) > 0.99).all())

    def test_cape_collar_goes_all_around(self) -> None:
        """Bug de la première greffe : le col partait avec le cou, et on voyait au travers."""
        corps = self.pieces["corps"][0]
        p = corps["pos"][np.unique(corps["tri"])] - [0, 0, -0.02]
        rayon, angle = np.hypot(p[:, 0], p[:, 2]), np.arctan2(p[:, 0], p[:, 2])
        for a in np.linspace(-np.pi, np.pi, 12, endpoint=False):
            pres = (rayon < 0.16) & (np.cos(angle - a) > np.cos(np.pi / 12))
            self.assertGreater(p[pres, 1].max(initial=0), 1.42, round(float(a), 2))

    def test_one_skin_tone(self) -> None:
        tons = []
        for nom, fichier in (("corps", "peau"), ("visage", "visage_peau")):
            image = self.pieces[nom][1]
            masque = gk.lire_masque(gk.DOSSIER / f"kassoum_{fichier}.png", image.shape[:2])[..., 0]
            tons.append(np.median(image[masque > 0.9], 0))
        self.assertLess(np.abs(tons[0] - tons[1]).max(), 0.05, tons)

    def test_no_skin_on_the_cape(self) -> None:
        """Bug : le masque prenait les galons de la cape pour des bras."""
        corps, _ = self.pieces["corps"]
        masque = np.asarray(Image.open(gk.DOSSIER / "kassoum_peau.png").convert("RGB"))[..., 0]
        milieu = corps["pos"][corps["tri"]].mean(1)
        uv = corps["uv"][corps["tri"]].mean(1) % 1.0
        lu = masque[(uv[:, 1] * 512).astype(int) % 512, (uv[:, 0] * 512).astype(int) % 512] > 128
        self.assertLess(lu[milieu[:, 1] > 1.23].mean(), 0.01)
        self.assertGreater(lu[(np.abs(milieu[:, 0]) > 0.45)].mean(), 0.9)


if __name__ == "__main__":
    unittest.main()
