"""Tests de ciel_peint.py : la bande peinte fait le tour du ciel sans couture, et ses couleurs
mesurées sont celles du haut et du bas.

Lancer : python3 -m unittest discover tools/assets -p "test_*.py"
"""
from __future__ import annotations

import json
import os
import sys
import tempfile
import unittest
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(__file__))
import ciel_peint  # noqa: E402


class CielPeint(unittest.TestCase):
    def test_bands_wrap_without_seam(self) -> None:
        # Un dégradé horizontal brutal : du noir à gauche au blanc à droite.
        pixels = np.tile(np.linspace(0, 255, 400, dtype=np.float32)[None, :, None], (10, 1, 3))
        out = ciel_peint.raccord(pixels, 0.25)
        self.assertEqual(out.shape[1], 300)
        # Le dernier pixel retrouve (presque) le premier : plus de saut au raccord.
        jump = abs(float(out[0, -1, 0]) - float(out[0, 0, 0]))
        step = abs(float(out[0, 1, 0]) - float(out[0, 0, 0]))
        self.assertLess(jump, 3.0 * max(step, 1.0))

    def test_measures_top_and_bottom_colors(self) -> None:
        pixels = np.zeros((100, 20, 3), dtype=np.float32)
        pixels[:50] = (20, 40, 120)
        pixels[50:] = (240, 200, 160)
        self.assertEqual(ciel_peint.mesure(pixels), ("#142878", "#F0C8A0"))

    def test_writes_textures_and_colors(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "data/climat").mkdir(parents=True)
            (root / "data/climat/ciel.json").write_text(json.dumps({"peintures": {}}))
            source = root / "png"
            source.mkdir()
            Image.new("RGB", (2520, 1080), (90, 130, 200)).save(source / "capitale_soir.png")
            Image.new("RGB", (800, 700), (230, 230, 220)).save(source / "lune.png")
            sys.argv = ["ciel_peint.py", str(source), "--racine", str(root)]
            ciel_peint.main()
            data = json.loads((root / "data/climat/ciel.json").read_text())
            entry = data["peintures"]["capitale"]["soir"]
            self.assertEqual(entry["image"], "res://assets/decor/ciel/capitale_soir.webp")
            self.assertEqual(entry["haut"], "#5A82C8")
            sky = Image.open(root / "assets/decor/ciel/capitale_soir.webp")
            self.assertEqual(sky.width, ciel_peint.LARGEUR)
            self.assertEqual(Image.open(root / "assets/decor/ciel/lune.webp").size, (512, 512))


if __name__ == "__main__":
    unittest.main()
