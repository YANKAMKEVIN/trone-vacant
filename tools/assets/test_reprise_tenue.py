"""Ngando (reprise_tenue.py) : boucles sombres, hors du masque, sans toucher au corps partagé de Koffi."""
from __future__ import annotations

import json
import sys
import unittest
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path[:0] = [str(HERE), str(HERE / "coiffure"), str(HERE / "visage")]
from reprise_tenue import oeil  # noqa: E402

DOSSIER = ROOT / "assets/personnages"


def pixels(chemin: str) -> np.ndarray:
    return np.asarray(Image.open(DOSSIER / chemin).convert("RGB").resize((512, 512), Image.BOX), float) / 255


class NgandoTest(unittest.TestCase):
    def test_curls_are_dark_and_neutral(self) -> None:
        # Le défaut d'origine : boucles dorées. Les cheveux sont ceux du masque de Koffi.
        poils = pixels("koffi/koffi_peau.png")[..., 1] > 0.95
        c = pixels("variantes/ngando.jpg")[poils]
        self.assertLess(np.percentile(c.max(1), 95), 0.25)
        self.assertLess(np.median(c.max(1) - c.min(1)), 0.04)
        self.assertLess(pixels("variantes/ngando_peau.png")[..., 1].max(), 0.02)

    def test_own_mask_is_declared(self) -> None:
        peau = json.loads((ROOT / "data/personnages/peau.json").read_text(encoding="utf-8"))["personnages"]
        self.assertTrue(peau["ngando"]["masque"].endswith("variantes/ngando_peau.png"))
        self.assertTrue(peau["koffi"]["masque"].endswith("koffi/koffi_peau.png"))

    def test_eye_is_wider_than_open(self) -> None:
        r = json.loads((ROOT / "data/personnages/reprises_tenue.json").read_text(encoding="utf-8"))
        o = dict(r["personnages"]["ngando"]["yeux"][0], centre=[0, 0])
        gx, gy = np.meshgrid((np.arange(300) - 150) / 5000, (100 - np.arange(200)) / 5000)
        fond = np.full((200, 300, 3), 0.35)
        change = np.abs(oeil(fond, gx, gy, o) - fond).max(-1) > 0.12
        ys, xs = np.nonzero(change)
        self.assertGreater(np.ptp(xs), 1.8 * np.ptp(ys))


if __name__ == "__main__":
    unittest.main()
