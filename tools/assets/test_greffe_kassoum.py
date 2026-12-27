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

    def test_not_a_twin_of_boue(self) -> None:
        """Bug : de près, il passait pour Boué, dont il a reçu la tête."""
        r, tete = self.r, self.pieces["visage"][0]
        gltf, blob = read_glb(str(gk.ROOT / r["donneur"]))
        boue = lire(gltf, blob, gltf["nodes"][hd.find(gltf, "Visage")])
        boue["pos"] = boue["pos"] * r["echelle"] + r["decalage_m"]
        joue, menton = (0.03, 0.075), (1.55, 1.58)

        def largeur(p: np.ndarray) -> float:
            zone = (p[:, 2] > joue[0]) & (p[:, 2] < joue[1]) & (p[:, 1] > menton[0]) & (p[:, 1] < menton[1])
            return float(np.percentile(np.abs(p[zone, 0]), 90))

        self.assertLess(largeur(tete["pos"]), 0.94 * largeur(boue["pos"]))
        lum = self.pieces["visage"][1] @ gk.LUMA
        tempes, sommet = lum[230:340, 480:640].mean(), lum[40:120, 900:1160].mean()
        self.assertGreater(tempes, 1.25 * sommet)

    def test_strap_lies_over_the_cape(self) -> None:
        """Le cuir fait le tour du corps, et aucun pli de la cape ne passe devant lui."""
        corps, image = self.pieces["corps"]
        u0, v0, u1, v1 = self.r["traits"]["baudrier"]["case"]
        uv = corps["uv"]
        cuir = (uv[:, 0] > u0 - 1e-4) & (uv[:, 0] < u1 + 1e-4) & (uv[:, 1] > v0 - 1e-4) & (uv[:, 1] < v1 + 1e-4)
        self.assertGreater(cuir.sum(), 300)
        p, reste = corps["pos"], np.unique(corps["tri"][~cuir[corps["tri"]].any(1)])
        self.assertGreater(np.ptp(p[cuir, 1]), 0.4)
        milieu = cuir & (np.abs(uv[:, 1] - (v0 + v1) / 2) < 0.45 * (v1 - v0)) & (p[:, 1] > 1.15) & (p[:, 1] < 1.4)
        for q in p[milieu]:
            pres = p[reste][np.hypot(p[reste, 0] - q[0], p[reste, 1] - q[1]) < 0.012]
            pres = pres[pres[:, 2] * q[2] > 0]
            if len(pres):
                self.assertGreater(abs(q[2]), np.abs(pres[:, 2]).max() - 0.002)

    def test_shoulders_are_narrow_and_hands_untouched(self) -> None:
        gltf, blob = read_glb(str(gk.ROOT / "assets/personnages/frere_tamo/frere_tamo.glb"))
        tamo = lire(gltf, blob, gltf["nodes"][hd.body_index(gltf)])["pos"]
        lui = self.pieces["corps"][0]["pos"]
        carrure = [np.abs(p[(p[:, 1] > 1.25) & (p[:, 1] < 1.35), 0]).max() for p in (lui, tamo)]
        self.assertAlmostEqual(carrure[0] / carrure[1], 0.85, delta=0.02)
        self.assertAlmostEqual(np.abs(lui[:, 0]).max(), np.abs(tamo[:, 0]).max(), places=3)


if __name__ == "__main__":
    unittest.main()
