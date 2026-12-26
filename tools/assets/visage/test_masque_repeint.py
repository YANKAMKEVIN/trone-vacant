#!/usr/bin/env python3
"""Tests du masque de peau d'un visage repeint (lot A14)"""
from __future__ import annotations

import sys
import unittest
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
from masque_repeint import TAILLE, masque  # noqa: E402

PEAU = (120, 78, 52)
CHEVEUX = (24, 20, 18)
TISSU = (40, 90, 160)


def texture() -> Image.Image:
    w, h = TAILLE
    a = np.zeros((h, w, 3), np.uint8)
    a[:] = PEAU
    a[: int(0.3 * h), :] = CHEVEUX          # haut de la tête : cheveux
    a[int(0.85 * h):, :] = TISSU            # bas : col de tissu bleu
    return Image.fromarray(a)


class MasqueRepeintTest(unittest.TestCase):
    def test_peau_et_cheveux(self) -> None:
        m = np.asarray(masque(texture()), np.float64) / 255.0
        h = m.shape[0]
        milieu, haut, bas = m[int(0.5 * h)], m[int(0.1 * h)], m[int(0.95 * h)]
        assert milieu[:, 0].mean() > 0.95 and milieu[:, 1].mean() < 0.05, "le milieu du visage est de la peau"
        assert haut[:, 0].mean() < 0.05 and haut[:, 1].mean() < 0.05, "cheveux peints : ni peau ni relief du shader"
        assert bas[:, 0].mean() < 0.05 and bas[:, 1].mean() < 0.05, "le tissu n'est ni peau ni cheveux"


    def test_plancher_de_chroma_sort_la_coiffe_grise_du_masque(self) -> None:
        w, h = TAILLE
        a = np.zeros((h, w, 3), np.uint8)
        a[:] = (88, 62, 52)                       # peau sombre, peu saturée
        a[: int(0.3 * h), :] = (140, 136, 132)    # coiffe blanche dans l'ombre : gris moyen
        sans = np.asarray(masque(Image.fromarray(a)), np.float64) / 255.0
        avec = np.asarray(masque(Image.fromarray(a), (6.5, 9.5)), np.float64) / 255.0
        assert sans[int(0.1 * h), :, 0].mean() > 0.2, "sans plancher, le tissu gris passait pour de la peau"
        assert avec[int(0.1 * h), :, 0].mean() < 0.02, "avec plancher, la coiffe n'est plus teintée"
        assert avec[int(0.5 * h), :, 0].mean() > 0.95, "le visage reste de la peau"

    def test_barbe_sombre_basse_pas_cheveux(self) -> None:
        w, h = TAILLE
        a = np.asarray(texture()).copy()
        a[int(0.7 * h):int(0.8 * h), :] = CHEVEUX  # barbe sous la bouche
        m = np.asarray(masque(Image.fromarray(a)), np.float64) / 255.0
        barbe = m[int(0.75 * h)]
        assert barbe[:, 1].mean() < 0.05, "une barbe basse ne reçoit pas le relief des cheveux"


    def test_tissu_de_meme_teinte_detache_du_visage_hors_peau(self) -> None:
        # Bug du lot A14 (Abena) : le haut du foulard, de teinte voisine, passait pour de la peau.
        w, h = TAILLE
        a = np.asarray(texture()).copy()
        a[: int(0.3 * h), :] = PEAU               # tissu couleur peau en haut…
        a[int(0.3 * h):int(0.34 * h), :] = CHEVEUX  # …séparé par la racine des cheveux
        m = np.asarray(masque(Image.fromarray(a)), np.float64) / 255.0
        self.assertLess(m[int(0.1 * h), :, 0].mean(), 0.05)
        self.assertGreater(m[int(0.5 * h), :, 0].mean(), 0.95)


if __name__ == "__main__":
    unittest.main()
