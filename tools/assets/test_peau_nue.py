"""Peau nue sous les tenues recolorées (peau_nue.py) : ni bras bleus, ni tempes blanches."""
from __future__ import annotations

import json
import sys
import unittest
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

sys.path.insert(0, str(Path(__file__).resolve().parent))
import peau_nue as pn  # noqa: E402

TENUES = json.loads((pn.ROOT / "data/personnages/tenues.json").read_text(encoding="utf-8"))["tenues"]

# Gardent (presque) l'étoffe d'origine de Sékou, avant comme après : pas de part reteinte à exiger.
SANS_RETEINTE = {"pa_eboa", "ancien_ekok"}


def image(chemin: Path, taille: tuple[int, int] | None = None) -> np.ndarray:
    im = Image.open(chemin).convert("RGB")
    return np.asarray(im.resize(taille, Image.LANCZOS) if taille else im, float) / 255


class PeauNueTest(unittest.TestCase):
    def test_outfits_leave_bare_skin_alone(self) -> None:
        """Bug : Néné avait les bras bleus, Bilong les bras dorés, Tamo l'oreille et l'épaule blanches."""
        for corps in pn.reglages():
            origine = image(pn.ROOT / f"assets/personnages/{corps}/{corps}_0.jpg")
            nue = pn.nue(corps, origine) > 0.95
            self.assertGreater(nue.mean(), pn.reglages()[corps].get("part", 0.08), corps)
            for nom, tenue in TENUES.items():
                if tenue["corps"] != corps:
                    continue
                chemin = pn.ROOT / f"assets/personnages/variantes/{nom}.jpg"
                habit = image(chemin, origine.shape[1::-1])
                # L'origine passe par la taille de la tenue : la netteté perdue n'est pas une reteinte.
                petite = Image.open(pn.ROOT / f"assets/personnages/{corps}/{corps}_0.jpg").convert("RGB")
                petite = petite.resize(Image.open(chemin).size, Image.LANCZOS).resize(origine.shape[1::-1], Image.LANCZOS)
                ecart = np.abs(habit - np.asarray(petite, float) / 255).max(-1)
                self.assertLess((ecart[nue] > 0.15).mean(), 0.01, nom)
                if nom not in SANS_RETEINTE:
                    self.assertGreater((ecart[~nue] > 0.15).mean(), 0.05, nom + " : la tenue est bien reteinte")

    def test_no_skin_texel_changes_on_retinted_guests(self) -> None:
        """Bug : à la fête, un invité avait l'épaule, le crâne et les pieds bleus, une porteuse les pieds verdâtres.
        Aucun texel de peau, de cheveux ou de pied ne s'écarte de la texture d'origine (hors bord flou du JPEG)."""
        habitants = json.loads((pn.ROOT / "data/monde/habitants/grande_cour.json").read_text(encoding="utf-8"))["habitants"]
        invites = sorted({h["corps"] for h in habitants if h["corps"] in TENUES})
        self.assertGreaterEqual(len(invites), 14)
        for nom in invites:
            corps = TENUES[nom]["corps"]
            self.assertIn(corps, pn.reglages(), nom + " : corps sans réglage de peau nue")
            origine = image(pn.ROOT / f"assets/personnages/{corps}/{corps}_0.jpg")
            habit = image(pn.ROOT / f"assets/personnages/variantes/{nom}.jpg")
            taille = habit.shape[1::-1]
            nue = pn.filtre(pn.nue(corps, origine) > 0.95, ImageFilter.MinFilter(9))
            masque = Image.open(pn.ROOT / f"assets/personnages/{corps}/{corps}_peau.png").convert("RGB")
            charte = pn.filtre(np.asarray(masque, float)[..., :2].max(-1) > 200, ImageFilter.MinFilter(9))
            peau = np.maximum(*(np.asarray(Image.fromarray((m * 255).astype(np.uint8)).resize(taille, Image.BOX))
                                for m in (nue, charte))) > 250
            self.assertGreater(peau.mean(), 0.01, nom)
            ecart = np.abs(habit - image(pn.ROOT / f"assets/personnages/{corps}/{corps}_0.jpg", taille)).max(-1)
            self.assertEqual(int((ecart[peau] > 0.2).sum()), 0, nom)

    def test_skin_mask_holds_the_arms(self) -> None:
        """Bug : les bras d'Ahou restaient hors du masque, gris à côté d'un visage brun."""
        for corps, r in pn.reglages().items():
            if not any(z.get("masque") for z in r["zones"]):
                continue
            origine = image(pn.ROOT / f"assets/personnages/{corps}/{corps}_0.jpg")
            masque = image(pn.ROOT / r.get("sortie", f"assets/personnages/{corps}/{corps}_peau.png"), origine.shape[1::-1])
            nue = pn.nue(corps, origine, masque=True) > 0.95
            self.assertGreater(((masque[..., 0] > 0.5) | (masque[..., 1] > 0.5))[nue].mean(), 0.97, corps)

    def test_cloth_is_not_skin(self) -> None:
        """Les bandes claires des avant-bras d'Ahou et la robe ne sont pas prises pour de la peau."""
        origine = image(pn.ROOT / "assets/personnages/ahou/ahou_0.jpg")
        nue = pn.nue("ahou", origine) > 0.5
        self.assertLess((origine[nue] @ pn.LUMA > 0.6).mean(), 0.02)


if __name__ == "__main__":
    unittest.main()
