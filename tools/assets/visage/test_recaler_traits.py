"""Tests du recalage d'une tête repeinte sur les traits de la vue (lot A14)."""
from __future__ import annotations

import sys
import unittest
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from recaler_traits import recaler  # noqa: E402

GRIS = (107, 107, 107)


def visage(echelle: float = 1.0, dx: int = 0, dy: int = 0, peau=(150, 105, 80)) -> Image.Image:
    image = Image.new("RGB", (512, 512), GRIS)
    d = ImageDraw.Draw(image)

    def p(x: float, y: float) -> tuple[float, float]:
        return 256 + (x - 256) * echelle + dx, 256 + (y - 256) * echelle + dy

    def ellipse(x0, y0, x1, y1, fill) -> None:
        a, b = p(x0, y0), p(x1, y1)
        d.ellipse((a[0], a[1], b[0], b[1]), fill=fill)

    ellipse(156, 96, 356, 416, peau)
    ellipse(196, 206, 236, 226, (30, 20, 15))   # yeux
    ellipse(276, 206, 316, 226, (30, 20, 15))
    ellipse(246, 260, 266, 300, (110, 70, 50))  # nez
    ellipse(216, 330, 296, 350, (90, 40, 40))   # bouche
    return image


class RecalerTraitsTest(unittest.TestCase):
    def test_tete_agrandie_et_decalee_ramenee_sur_les_traits(self) -> None:
        vue = visage()
        masque = np.abs(np.asarray(vue, np.float64) - GRIS).sum(-1) > 36
        peint = visage(echelle=1.15, dx=10, dy=18, peau=(120, 80, 60))
        sortie, detail = recaler(vue, peint, masque, GRIS)
        self.assertTrue(detail["garde"], detail)
        a = np.asarray(sortie.convert("L"), np.float64)
        # Œil gauche de la vue : centre (216, 216), sombre après recalage.
        self.assertLess(a[216, 216], 80, detail)

    def test_traits_sans_rapport_gardent_le_cadre(self) -> None:
        vue = visage()
        masque = np.abs(np.asarray(vue, np.float64) - GRIS).sum(-1) > 36
        bruit = Image.fromarray(np.random.default_rng(1).integers(0, 255, (512, 512, 3), dtype=np.uint8))
        sortie, detail = recaler(vue, bruit, masque, GRIS)
        self.assertFalse(detail["garde"], detail)
        self.assertIs(sortie, bruit)


if __name__ == "__main__":
    unittest.main()
