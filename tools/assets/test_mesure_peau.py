"""La teinte mesurée de chaque personnage est une vraie peau (lot A14).

Les textures cuites par TRELLIS ont des trous presque noirs sous les mains : la mesure y tombait
(L* de 4 à 12) et la peau entière était mal corrigée. Garde-fou : aucune teinte mesurée sous
CLARTE_MIN.
"""
from __future__ import annotations

import json
import sys
import unittest
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from masque_peau import CLARTE_MIN, reference_de, srgb_vers_lab  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]


class MesurePeauTest(unittest.TestCase):
    def test_aucune_teinte_mesuree_presque_noire(self) -> None:
        data = json.loads((ROOT / "data/personnages/peau.json").read_text(encoding="utf-8"))
        for ident, entry in data["personnages"].items():
            if not isinstance(entry, dict) or "mesuree" not in entry:
                continue
            h = entry["mesuree"]
            lab = srgb_vers_lab(np.array([[int(h[i:i + 2], 16) for i in (0, 2, 4)]], dtype=np.float64))[0]
            self.assertGreaterEqual(lab[0], CLARTE_MIN, f"{ident} : teinte mesurée {h} presque noire")

    def test_trous_noirs_ecartes_de_la_reference(self) -> None:
        pixels = np.zeros((4, 4, 3))
        pixels[:, :2] = (120, 80, 60)   # peau
        pixels[:, 2:] = (8, 6, 5)       # trou de texture
        uv = np.array([[(x + 0.5) / 4, (y + 0.5) / 4] for y in range(4) for x in range(4)])
        lab, rgb = reference_de(pixels, uv)
        self.assertGreater(lab[0], CLARTE_MIN)
        self.assertTrue(np.allclose(rgb, (120, 80, 60)))


if __name__ == "__main__":
    unittest.main()
