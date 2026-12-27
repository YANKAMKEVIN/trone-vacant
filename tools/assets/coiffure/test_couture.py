"""Couture du visage et du crâne (couture.py), et la tête de Tidiane adulte qui en sort."""
import json
import sys
import unittest
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent), str(HERE.parent / "visage")]
import coiffure_hd as hd  # noqa: E402
import couture as ct  # noqa: E402
from corps_etonde import lire  # noqa: E402
from couronne import geodesique  # noqa: E402
from glb_alleger import read_glb  # noqa: E402
from meches import unit  # noqa: E402

ROOT = HERE.parents[2]
POLE = np.array([0.0, 0.5, -0.866])
REGLAGES = {"points": 90, "rangs": 3}


def boule(rayon: float, n: int, y: float = 1.7) -> dict:
    d, tri = geodesique(n)
    return {"pos": d * rayon + [0, y, 0], "nrm": d, "uv": d[:, :2], "w": np.eye(4)[np.zeros(len(d), int)], "tri": tri}


def tranche(piece: dict, ecart: float, visage: bool) -> tuple[dict, np.ndarray]:
    f = ct.polaire(unit(piece["pos"] - [0, 1.7, 0]), POLE)[1] - ecart
    return ct.couper(piece, f if visage else -f)


class Couture(unittest.TestCase):
    def test_the_cut_is_clean_not_sawtoothed(self) -> None:
        moitie, bords = tranche(boule(0.1, 12), 80, True)
        ecart = ct.polaire(unit(moitie["pos"][np.unique(bords)] - [0, 1.7, 0]), POLE)[1]
        self.assertLess(np.abs(ecart - 80).max(), 0.3)

    def test_two_different_heads_are_sewn_without_a_hole(self) -> None:
        centre = np.array([0, 1.7, 0])
        tout = ct.coudre(*tranche(boule(0.1, 12), 86, True), *tranche(boule(0.104, 9), 74, False), centre, POLE, REGLAGES)
        tri = np.vstack([tout["tri"], tout["neufs"]])
        self.assertEqual(len(ct.aretes_du_bord(tout | {"tri": tri}, (0, 9), 9)), 0)
        a, b, c = (tout["pos"][tri[:, k]] for k in range(3))
        dehors = (np.cross(b - a, c - a) * (a - centre)).sum(1)
        self.assertGreater(dehors.min(), -1e-9)  # aucune facette retournée

    def test_the_hidden_inner_skin_is_dropped(self) -> None:
        peau, dedans = boule(0.1, 8), boule(0.09, 8)
        n = len(peau["pos"])
        double = {k: np.vstack([peau[k], dedans[k] + (n if k == "tri" else 0)]) for k in peau}
        moitie, bords = tranche(double, 80, True)
        ids = ct.boucle(moitie, bords, np.array([0, 1.7, 0]))
        seule = ct.peau_du_bord(moitie, ids)
        loin = np.linalg.norm(seule["pos"][seule["tri"]] - [0, 1.7, 0], axis=2)
        self.assertGreater(loin.min(), 0.095)


class TidianeAdulte(unittest.TestCase):
    def test_no_hole_between_the_jaw_the_ear_and_the_nape(self) -> None:
        chemin = str(ROOT / "assets/personnages/tidiane_adulte/tidiane_adulte.glb")
        gltf, blob = read_glb(chemin)
        tete = lire(gltf, blob, gltf["nodes"][hd.find(gltf, "Visage")])
        menton = tete["pos"][:, 2].argmax()
        peau = ct.peau_du_bord(tete, np.array([menton]))
        self.assertGreater(len(peau["tri"]), 5000)
        # Du bas de la mâchoire à la lisière des cheveux ; plus haut, le crâne est ouvert sous la coque.
        self.assertEqual(len(ct.aretes_du_bord(peau, (1.53, 1.572), 1)), 0)

    def test_both_eyes_blink_alike(self) -> None:
        yeux = json.loads((ROOT / "data/personnages/mimiques.json").read_text(encoding="utf-8"))["visages"]["tidiane_adulte"]
        g, d = yeux["oeil_g"], yeux["oeil_d"]
        self.assertEqual(g[2:], d[2:])
        self.assertAlmostEqual(g[1] - g[0], d[1] - d[0], places=3)


if __name__ == "__main__":
    unittest.main()
