"""Tests de tools/check_droits.py : chaque asset doit avoir sa ligne au registre des droits."""
from __future__ import annotations

import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import check_droits as cd  # noqa: E402

REGISTRE = (
    "| `assets/a/*.webp` et `assets/b/{x,y}.glb` | Kling |\n"
    "| `assets/c/<région>_<moment>.webp` | Higgsfield |\n"
    "| `assets/d/**` | Codex |\n"
    "| `assets/e/` | maison |\n"
    "| `assets/f/{1..3}.ogg` | synthèse |\n"
    "| `docs/hors/assets.png` | ignoré |\n"
)


class DroitsTest(unittest.TestCase):
    def setUp(self) -> None:
        self.patterns = cd.registry_patterns(REGISTRE)

    def test_fichier_couvert(self) -> None:
        for f in ("assets/a/x.webp", "assets/b/y.glb", "assets/c/foret_nuit.webp",
                  "assets/d/z/profond.png", "assets/e/n/m.txt", "assets/f/2.ogg"):
            self.assertEqual(cd.uncovered([f], self.patterns), [], f)

    def test_fichier_sans_ligne_refuse(self) -> None:
        for f in ("assets/a/sous/x.webp", "assets/b/z.glb", "assets/a/x.png",
                  "assets/g/nouveau.ogg", "assets/f/4.ogg"):
            self.assertEqual(cd.uncovered([f], self.patterns), [f], f)

    def test_ligne_sans_fichier_signalee(self) -> None:
        self.assertIn("assets/b/y.glb", cd.unused(["assets/b/x.glb"], self.patterns))

    def test_le_depot_est_en_regle(self) -> None:
        self.assertEqual(cd.uncovered(cd.asset_files(), cd.registry_patterns(
            open(cd.REGISTRE, encoding="utf-8").read())), [])


if __name__ == "__main__":
    unittest.main()
