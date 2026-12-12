"""Tests du recadrage des vues repeintes (lot A14)."""
from __future__ import annotations

import sys
import unittest
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from cadrer_repeint import boite, boite_tete, cadrer, combler, couper_triptyque  # noqa: E402


def tete(taille: tuple[int, int], ellipse: tuple[int, int, int, int], gris: int, teinte: tuple) -> Image.Image:
    image = Image.new("RGB", taille, (gris, gris, gris))
    ImageDraw.Draw(image).ellipse(ellipse, fill=teinte)
    return image


class CadrerRepeintTest(unittest.TestCase):
    def test_boite_de_la_tete_sur_fond_uni(self) -> None:
        image = tete((200, 200), (50, 40, 150, 170), 107, (120, 80, 60))
        self.assertEqual(boite(np.asarray(image, dtype=np.float64)), (50, 40, 151, 171))

    def test_tete_repeinte_ramenee_dans_le_cadre_de_la_vue(self) -> None:
        vue = tete((256, 256), (78, 40, 178, 200), 107, (200, 160, 130))
        # Capture plus large, tête plus petite et décalée, fond d'un autre gris.
        peint = tete((480, 260), (300, 60, 350, 140), 128, (90, 55, 40))
        sortie = cadrer(vue, peint)
        self.assertEqual(sortie.size, vue.size)
        x0, y0, x1, y1 = boite(np.asarray(sortie, dtype=np.float64))
        self.assertLessEqual(abs(x0 - 78) + abs(y0 - 40) + abs(x1 - 179) + abs(y1 - 201), 4)
        self.assertEqual(sortie.getpixel((128, 120)), (90, 55, 40))
        self.assertEqual(sortie.getpixel((5, 5)), (107, 107, 107))

    def test_triptyque_coupe_en_trois_tiers(self) -> None:
        image = Image.new("RGB", (300, 100), (107, 107, 107))
        tiers = couper_triptyque(image)
        self.assertEqual([t.size for t in tiers], [(100, 100)] * 3)

    def test_epaules_ajoutees_hors_de_la_tete(self) -> None:
        vue = tete((256, 256), (78, 40, 178, 200), 107, (200, 160, 130))
        peint = tete((256, 256), (98, 20, 158, 120), 107, (90, 55, 40))
        ImageDraw.Draw(peint).rectangle((20, 150, 236, 255), fill=(120, 30, 40))
        x0, y0, x1, y1 = boite(np.asarray(cadrer(vue, peint), dtype=np.float64))
        self.assertLessEqual(abs(x0 - 78) + abs(x1 - 179), 4)
        self.assertEqual(cadrer(vue, peint).getpixel((128, 120)), (90, 55, 40))

    def test_bord_assombri_et_corps_flou_hors_de_la_tete(self) -> None:
        # Bug du lot A14 (Boué, vue -40) : le bord gauche assombri du fond et un corps flou ajouté
        # sous la tête élargissaient la boîte jusqu'au bord de l'image.
        image = tete((300, 400), (100, 40, 200, 170), 107, (120, 80, 60))
        draw = ImageDraw.Draw(image)
        draw.rectangle((0, 60, 30, 399), fill=(80, 80, 80))
        draw.rectangle((40, 220, 299, 399), fill=(150, 70, 50))
        x0, y0, x1, _ = boite_tete(np.asarray(image, dtype=np.float64), 1.3)
        self.assertEqual((x0, y0, x1), (100, 40, 201))

    def test_tete_de_la_vue_hors_repeinture_garde_le_rendu(self) -> None:
        # Bug du lot A14 : le gris du fond, recollé au bas du cou après recalage, virait au verdâtre.
        vue = tete((100, 100), (20, 10, 80, 95), 107, (150, 100, 70))
        peint = tete((100, 100), (20, 10, 80, 60), 107, (90, 55, 40))
        sortie = np.asarray(combler(vue, peint))
        self.assertEqual(tuple(sortie[85, 50]), (150, 100, 70))
        self.assertEqual(tuple(sortie[30, 50]), (90, 55, 40))
        self.assertEqual(tuple(sortie[5, 5]), (107, 107, 107))


if __name__ == "__main__":
    unittest.main()
