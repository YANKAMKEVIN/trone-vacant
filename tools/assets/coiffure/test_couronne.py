"""Couronne de cheveux de Sékou (couronne.py) et retouche de visage (retouche_visage.py)."""
from __future__ import annotations

import sys
import unittest
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent.parent
sys.path[:0] = [str(HERE), str(HERE.parent), str(HERE.parent / "visage")]
import coiffure_hd as hd  # noqa: E402
from couronne import carte_rayons, geodesique  # noqa: E402
from glb_alleger import accessor_array, read_glb  # noqa: E402
from retouche_visage import recouvrir  # noqa: E402


def piece(gltf: dict, blob: bytes, nom: str) -> tuple[np.ndarray, np.ndarray]:
    pos, tri, n = [], [], 0
    for prim in gltf["meshes"][gltf["nodes"][hd.find(gltf, nom)]["mesh"]]["primitives"]:
        p = accessor_array(gltf, blob, prim["attributes"]["POSITION"]).astype(float)
        pos.append(p)
        tri.append(accessor_array(gltf, blob, prim["indices"]).reshape(-1, 3).astype(int) + n)
        n += len(p)
    return np.concatenate(pos), np.concatenate(tri)


class CouronneTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        gltf, blob = read_glb(str(ROOT / "assets/personnages/sekou/sekou.glb"))
        cls.visage, cls.cheveux = piece(gltf, blob, "Visage"), piece(gltf, blob, "Coiffure")
        haut = cls.cheveux[0]
        cls.centre = np.array([haut[:, 0].mean(), np.percentile(haut[:, 1], 30), haut[:, 2].mean()])

    def test_sphere_is_closed(self) -> None:
        d, tri = geodesique(3)
        self.assertEqual(len(tri), 180)
        aretes = np.sort(np.concatenate([tri[:, [0, 1]], tri[:, [1, 2]], tri[:, [2, 0]]]), axis=1)
        self.assertTrue((np.unique(aretes, axis=0, return_counts=True)[1] == 2).all())

    def test_skull_has_no_hole(self) -> None:
        """Bug : fente noire entre la calotte et le crâne, trou du visage au sommet."""
        carte = carte_rayons(*self.visage, self.centre)
        lignes = carte.shape[0]  # 0 = sommet ; le pôle même est mal défini en longitude
        self.assertGreater((carte[lignes // 40:lignes // 4] > 0).mean(), 0.99)

    def test_hair_stays_against_the_skull(self) -> None:
        """Bug : plaques décollées ; aucun cheveu à plus de 2 cm du crâne."""
        peau = carte_rayons(*self.visage, self.centre)
        poil = carte_rayons(*self.cheveux, self.centre)
        deux = (peau > 0) & (poil > 0)
        self.assertGreater(deux.sum(), 200)
        self.assertLess(np.percentile((poil - peau)[deux], 99), 0.02)


class RetoucheTest(unittest.TestCase):
    def test_patch_takes_the_local_tone(self) -> None:
        image = np.repeat(np.linspace(0.3, 0.6, 200)[None, :, None], 120, 0).repeat(3, 2)
        propre = image.copy()
        image[50:70, 90:110] = 0
        out = recouvrir(image, {"zone": [100, 60, 20, 20], "de": [45, 0]}, 100)
        self.assertLess(np.abs(out - propre).max(), 0.04)


if __name__ == "__main__":
    unittest.main()
