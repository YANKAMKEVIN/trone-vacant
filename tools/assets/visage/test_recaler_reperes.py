"""Tests de la similitude entre repères du visage (lot A14), sans MediaPipe."""
from __future__ import annotations

import sys
import unittest
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from recaler_reperes import appliquer, similitude  # noqa: E402


class RecalerReperesTest(unittest.TestCase):
    def test_similitude_retrouve_echelle_rotation_decalage(self) -> None:
        source = np.random.default_rng(3).uniform(0, 500, (478, 2))
        angle = np.radians(4.0)
        r = np.array([[np.cos(angle), -np.sin(angle)], [np.sin(angle), np.cos(angle)]])
        cible = (0.8 * (r @ source.T)).T + np.array([40.0, -25.0])
        s, r2, t = similitude(source, cible)
        self.assertAlmostEqual(s, 0.8, places=6)
        np.testing.assert_allclose(r2, r, atol=1e-6)
        np.testing.assert_allclose(t, [40.0, -25.0], atol=1e-4)

    def test_appliquer_porte_un_point_ou_le_dit_la_similitude(self) -> None:
        image = Image.new("RGB", (200, 200), (107, 107, 107))
        ImageDraw.Draw(image).ellipse((95, 95, 105, 105), fill=(0, 0, 0))
        sortie = np.asarray(appliquer(image, 0.5, np.eye(2), np.array([20.0, 10.0]), (107, 107, 107)))
        self.assertLess(int(sortie[60, 70].sum()), 100)  # (100,100) → (70,60)
        self.assertGreater(int(sortie[100, 100].sum()), 300)


if __name__ == "__main__":
    unittest.main()
