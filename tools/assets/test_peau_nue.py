"""Peau nue sous les tenues recolorées (peau_nue.py) : ni bras bleus, ni tempes blanches."""
from __future__ import annotations

import json
import sys
import unittest
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import peau_nue as pn  # noqa: E402

TENUES = json.loads((pn.ROOT / "data/personnages/tenues.json").read_text(encoding="utf-8"))["tenues"]


def image(chemin: Path, taille: tuple[int, int] | None = None) -> np.ndarray:
    im = Image.open(chemin).convert("RGB")
    return np.asarray(im.resize(taille, Image.LANCZOS) if taille else im, float) / 255


class PeauNueTest(unittest.TestCase):
    def test_outfits_leave_bare_skin_alone(self) -> None:
        """Bug : Néné avait les bras bleus, Bilong les bras dorés, Tamo l'oreille et l'épaule blanches."""
        for corps in pn.reglages():
            origine = image(pn.ROOT / f"assets/personnages/{corps}/{corps}_0.jpg")
            nue = pn.nue(corps, origine) > 0.95
            self.assertGreater(nue.mean(), 0.08, corps)
            for nom, tenue in TENUES.items():
                if tenue["corps"] != corps:
                    continue
                habit = image(pn.ROOT / f"assets/personnages/variantes/{nom}.jpg", origine.shape[1::-1])
                ecart = np.abs(habit - origine).max(-1)
                self.assertLess((ecart[nue] > 0.15).mean(), 0.01, nom)
                self.assertGreater((ecart[~nue] > 0.15).mean(), 0.05, nom + " : la tenue est bien reteinte")

    def test_skin_mask_holds_the_arms(self) -> None:
        """Bug : les bras d'Ahou restaient hors du masque, gris à côté d'un visage brun."""
        for corps in pn.reglages():
            origine = image(pn.ROOT / f"assets/personnages/{corps}/{corps}_0.jpg")
            masque = image(pn.ROOT / f"assets/personnages/{corps}/{corps}_peau.png", origine.shape[1::-1])
            nue = pn.nue(corps, origine, masque=True) > 0.95
            self.assertGreater(((masque[..., 0] > 0.5) | (masque[..., 1] > 0.5))[nue].mean(), 0.97, corps)

    def test_cloth_is_not_skin(self) -> None:
        """Les bandes claires des avant-bras d'Ahou et la robe ne sont pas prises pour de la peau."""
        origine = image(pn.ROOT / "assets/personnages/ahou/ahou_0.jpg")
        nue = pn.nue("ahou", origine) > 0.5
        self.assertLess((origine[nue] @ pn.LUMA > 0.6).mean(), 0.02)


if __name__ == "__main__":
    unittest.main()
