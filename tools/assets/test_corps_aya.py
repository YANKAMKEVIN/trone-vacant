"""Corps de Mère Aya (corps_aya.py) : une seule peau, et la silhouette de sa figure 2D."""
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
import coiffure_hd as hd  # noqa: E402
import corps_aya as ca  # noqa: E402
import corps_etonde as ce  # noqa: E402
import habit  # noqa: E402
from glb_alleger import read_glb  # noqa: E402

DOSSIER = ROOT / "assets/personnages/mere_aya"


def image(nom: str) -> np.ndarray:
    return np.asarray(Image.open(DOSSIER / nom).convert("RGB"), float) / 255


class AyaTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        gltf, blob = read_glb(str(DOSSIER / "mere_aya.glb"))
        cls.corps = ce.lire(gltf, blob, gltf["nodes"][hd.body_index(gltf)])
        cls.atlas, cls.masque = image("mere_aya_0.jpg"), image("mere_aya_peau.png")[..., 0]
        cls.x, cls.y, cls.z = cls.corps["pos"].T

    def lu(self, choix: np.ndarray, source: np.ndarray) -> np.ndarray:
        h, w = source.shape[:2]
        uv = self.corps["uv"][choix] % 1
        return source[np.minimum((uv[:, 1] * h).astype(int), h - 1), np.minimum((uv[:, 0] * w).astype(int), w - 1)]

    def test_hands_and_feet_match_the_face(self) -> None:
        """Défaut : bras dorés, puis en aplat brique, sous un visage brun et peint."""
        ton = np.median(image("mere_aya_visage.jpg")[560:640, 860:960].reshape(-1, 3), 0)
        peau = json.loads((ROOT / "data/personnages/peau.json").read_text(encoding="utf-8"))["personnages"]
        mesure = ce.hex_rgb(peau["mere_aya"]["mesuree"])
        self.assertLess(np.abs(ton - mesure).max(), 0.05)
        mains = (np.abs(self.x) > 0.66) & (self.y > 1)
        pieds = (self.y > 0.03) & (self.y < 0.2) & (self.lu(np.ones(len(self.x), bool), self.masque) > 0.5)
        self.assertGreater((self.lu(mains, self.masque) > 0.5).mean(), 0.95)
        self.assertGreater(pieds.sum(), 200)
        for zone in (mains, pieds):
            self.assertLess(np.abs(np.median(self.lu(zone, self.atlas), 0) - mesure).max(), 0.06)

    def test_hands_are_painted_not_flat(self) -> None:
        r = ce.reglages("mere_aya")["habit"]["cases"]
        x, y, w, h = r["dessus_gauche"]
        zone, peau = self.atlas[y:y + h, x:x + w] @ ce.LUMA, self.atlas[y:y + h, x:x + w]
        chair = peau[..., 0] > peau[..., 2] * 1.5
        bas, haut = np.percentile(zone[chair], [10, 90])
        self.assertGreater(haut / bas, 1.25)

    def test_long_ivory_sleeves(self) -> None:
        """La figure 2D porte des manches longues à galon, pas des bras nus ni des manchettes."""
        r = ce.reglages("mere_aya")["habit"]
        x, y, w, h = r["cases"]["manche"]
        u, v = self.corps["uv"].T * habit.COTE
        etoffe = (u > x) & (u < x + w) & (v > y) & (v < y + h)
        self.assertEqual(self.lu(etoffe, self.masque).max(), 0)
        self.assertGreater(np.median(self.lu(etoffe, self.atlas) @ ce.LUMA), 0.6)
        profil = np.array(r["manche"]["profil"])
        for cote in (1, -1):
            ici = self.x[etoffe] * cote
            self.assertTrue(ici.max() > 0.6 and ici[ici > 0].min() < 0.2)
            # La peau qui reste à cette hauteur du bras est bien dans la manche.
            bras = (self.x * cote > 0.25) & (self.x * cote < 0.58) & (self.y > 1.2)
            bras &= self.lu(np.ones(len(self.x), bool), self.masque) > 0.5
            cy, cz, rayon = (np.interp(self.x[bras] * cote, profil[:, 0], profil[:, k]) for k in (1, 2, 3))
            self.assertLess((np.hypot(self.y[bras] - cy, self.z[bras] - cz) - rayon).max(), -0.004)

    def test_shawl_on_the_left_shoulder_only(self) -> None:
        x, y, w, h = ce.reglages("mere_aya")["habit"]["cases"]["chale"]
        u, v = self.corps["uv"].T * habit.COTE
        bleu = (u > x) & (u < x + w) & (v > y) & (v < y + h)
        self.assertGreater(bleu.sum(), 200)
        self.assertGreater(self.x[bleu].min(), 0)
        c = np.median(self.lu(bleu, self.atlas), 0)
        self.assertGreater(c[2], c[0] * 1.15)
        self.assertTrue((self.z[bleu] > 0.05).any() and (self.z[bleu] < -0.1).any())

    def test_scarf_is_cloth_and_nape_is_skin(self) -> None:
        masque = image("mere_aya_visage_peau.png")[..., 0]
        self.assertLess(masque[:150].max(), 0.05)
        self.assertGreater(masque[360:].min(), 0.9)

    def test_trim_has_ink_and_cloth(self) -> None:
        d, s = np.meshgrid(np.linspace(-0.01, 0.07, 160), np.linspace(0, 0.4, 800), indexing="ij")
        encre = ca.frise(d, s, 0.06, 0.05, 0.0005)
        self.assertEqual(encre[(d < 0) | (d > 0.06)].max(), 0)
        self.assertTrue(0.15 < encre[(d > 0) & (d < 0.06)].mean() < 0.5)

    def test_skirt_folds_close_on_themselves(self) -> None:
        self.assertAlmostEqual(float(habit.plis(np.array(-np.pi))), float(habit.plis(np.array(np.pi))), 6)


if __name__ == "__main__":
    unittest.main()
