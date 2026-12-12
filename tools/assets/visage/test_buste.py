"""Tests du buste HD (tenues de près, docs/tech/visage.md « Buste ») sur un vrai personnage du dépôt (Fatou, hors du lot : jamais de buste)."""
from __future__ import annotations

import sys
import unittest
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import buste_hd  # noqa: E402
from glb_alleger import read_glb  # noqa: E402

GLB = HERE.parents[2] / "assets" / "personnages" / "fatou" / "fatou.glb"


@unittest.skipUnless(GLB.exists(), "modèle de Fatou absent")
class BusteTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        gltf, blob = read_glb(str(GLB))
        if any(n.get("name") == buste_hd.NODE_NAME for n in gltf["nodes"]):
            raise unittest.SkipTest("Fatou a déjà son buste")
        cls.bust = buste_hd.build_bust(gltf, blob)

    def test_bust_is_upper_body_only(self) -> None:
        pos = self.bust["pos"]
        self.assertLessEqual(np.ptp(pos[:, 1]), buste_hd.HAUTEUR + 1e-6)
        self.assertGreater(len(self.bust["tri"]), 300)

    def test_uv_inside_texture_with_back_seam(self) -> None:
        uv = self.bust["uv"]
        self.assertTrue(((uv[:, 1] >= 0) & (uv[:, 1] <= 1)).all())
        self.assertTrue(((uv[:, 0] >= 0) & (uv[:, 0] <= 2)).all())

    def test_fade_reaches_the_border(self) -> None:
        fade = self.bust["fade"]
        self.assertEqual(fade.min(), 0.0)
        self.assertEqual(fade.max(), 1.0)

    def test_deterministic(self) -> None:
        gltf, blob = read_glb(str(GLB))
        again = buste_hd.build_bust(gltf, blob)
        np.testing.assert_array_equal(again["tri"], self.bust["tri"])
        np.testing.assert_array_equal(again["uv"], self.bust["uv"])


if __name__ == "__main__":
    unittest.main()
