"""Doyen Tchakounté : la chemise ne passe plus pour des bras nus (chemise_tchakounte.py)."""
from __future__ import annotations

import sys
import unittest
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE / "coiffure"), str(HERE / "visage")]
import chemise_tchakounte as ct  # noqa: E402
import coiffure_hd as hd  # noqa: E402
import corps_etonde as ce  # noqa: E402
import peau_corps as pc  # noqa: E402
from glb_alleger import read_glb  # noqa: E402


class ChemiseTest(unittest.TestCase):
    def test_sleeves_and_arms_differ(self) -> None:
        """Bug vu à Sombé : manches orange, plus claires que le visage, et une bande pâle avant le bras."""
        r = ct.reglages()
        for nom in ct.FICHIERS:
            with self.subTest(fichier=nom):
                gltf, blob = read_glb(str(ct.DOSSIER / f"{nom}.glb"))
                noeud = gltf["nodes"][hd.body_index(gltf)]
                image = ce.image_de(gltf, blob, gltf["meshes"][noeud["mesh"]]["primitives"][0])[1]
                pos, plein = pc.places(ce.lire(gltf, blob, noeud), *image.shape[:2])
                x, haut = np.abs(pos[..., 0]), plein & (pos[..., 1] > 1.15)
                manche = np.median(image[haut & (x > 0.22) & (x < 0.33)], 0)
                peau = np.median(image[haut & (x > 0.42) & (x < 0.54)], 0)
                self.assertLess(manche @ ct.LUMA, 0.85 * (peau @ ct.LUMA), "plus sombre que la peau")
                self.assertGreater(manche[0] / manche[1], 1.8, "franchement rouge")
                bande = np.median(image[haut & (x > r["manche_x"][1] + 0.004) & (x < 0.375)], 0)
                self.assertLess(np.abs(bande - peau).max(), 0.05, "aucune bande pâle sous le revers")

    def test_shirt_is_not_in_the_skin_mask(self) -> None:
        gltf, blob = read_glb(str(ct.DOSSIER / "tchakounte.glb"))
        noeud = gltf["nodes"][hd.body_index(gltf)]
        masque = pc.lire_masque(ct.DOSSIER / "tchakounte_peau.png", (1024, 1024))[..., 0]
        pos, plein = pc.places(ce.lire(gltf, blob, noeud), 1024, 1024)
        x, haut = np.abs(pos[..., 0]), plein & (pos[..., 1] > 1.15)
        self.assertLess((masque[haut & (x > 0.21) & (x < 0.335)] > 0.5).mean(), 0.02)
        self.assertGreater((masque[haut & (x > 0.36) & (x < 0.55)] > 0.5).mean(), 0.95)


if __name__ == "__main__":
    unittest.main()
