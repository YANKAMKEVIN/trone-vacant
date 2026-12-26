"""Cheveux courts crépus de Kamé enfant (boucles.py) : sombres, mats, posés sur le crâne."""
from __future__ import annotations

import io
import json
import sys
import unittest
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent.parent
sys.path[:0] = [str(HERE), str(HERE.parent), str(HERE.parent / "visage")]
import coiffure_hd as hd  # noqa: E402
from boucles import lisiere, lire_corps  # noqa: E402
from glb_alleger import read_glb  # noqa: E402

DOSSIER = ROOT / "assets/personnages/kame"


class BouclesTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.r = json.loads((ROOT / "data/personnages/boucles.json").read_text(encoding="utf-8"))["tetes"]["kame"]
        cls.gltf, cls.blob = read_glb(str(DOSSIER / "kame.glb"))
        cls.piece = lire_corps(cls.gltf, cls.blob, cls.gltf["nodes"][hd.find(cls.gltf, hd.NODE)])

    def test_hairline_leaves_the_face_bare(self) -> None:
        a = np.radians([10, 30, 60, 85])
        d = np.stack([np.zeros(4), np.sin(a), np.cos(a)], 1)
        dans = lisiere(d, self.r)
        self.assertTrue((dans[:2] < 0).all() and (dans[2:] > 0).all())

    def test_hair_stays_close_to_the_skull(self) -> None:
        loin = np.linalg.norm(self.piece["pos"] - np.array(self.r["centre"]), axis=1)
        self.assertLess(loin.max(), self.r["portee_m"])
        self.assertGreater(loin.min(), 0.05)
        self.assertTrue(np.allclose(self.piece["w"].sum(1), 1, atol=0.02))

    def test_hair_is_dark_without_blond_curls(self) -> None:
        # Le défaut d'origine : boucles à reflets roses et blanchis.
        i = next(i for i in self.gltf["images"] if i.get("name", "").startswith("coiffure"))
        v = self.gltf["bufferViews"][i["bufferView"]]
        a = v.get("byteOffset", 0)
        image = np.asarray(Image.open(io.BytesIO(self.blob[a:a + v["byteLength"]])).convert("L"), float) / 255
        self.assertLess(np.percentile(image, 95), 0.35)

    def test_front_hairline_has_no_teeth(self) -> None:
        # Défaut d'origine : lisière du front en dents de scie, vagues de plus de deux degrés.
        lon, elev = np.meshgrid(np.radians(np.linspace(-26, 26, 80)), np.radians(np.linspace(34, 46, 400)))
        d = np.stack([np.sin(lon) * np.cos(elev), np.sin(elev), np.cos(lon) * np.cos(elev)], -1).reshape(-1, 3)
        bord = np.degrees(elev[(lisiere(d, self.r).reshape(elev.shape) > 0).argmax(0), 0])
        self.assertLess(np.ptp(bord), 2.4)
        m = np.asarray(Image.open(DOSSIER / "kame_peau.png").convert("RGB"))
        self.assertEqual(m[..., 1].max(), 0)  # le velours blanchissait la peinture du bord

    def test_mask_never_says_skin_and_hair_together(self) -> None:
        m = np.asarray(Image.open(DOSSIER / "kame_peau.png").convert("RGB"), float) / 255
        self.assertLess(((m[..., 0] > 0.6) & (m[..., 1] > 0.6)).mean(), 0.001)


if __name__ == "__main__":
    unittest.main()
