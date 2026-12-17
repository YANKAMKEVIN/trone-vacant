"""Régression de découpe : les gestes 3–5 occupent la seconde ligne de chaque côté."""
import json
import unittest
from PIL import Image, ImageChops, ImageOps, ImageStat, ImageFilter
from garde_lance_2d import ROOT, ART, prepare, point


class GuardAtlasTest(unittest.TestCase):
    def assert_painting_matches(self, actual, target):
        # Pillow 11.3 /13 : le Lanczos RGBA d'une réduction >3 peut différer sur
        # l'anticrénelage (mesuré : alpha 12/255, RMS prémultiplié <0,19/255).
        # Les contours restent dans un pixel ; la peinture doit rester identique.
        delta = ImageChops.difference(actual.convert("RGBa"), target.convert("RGBa"))
        self.assertLessEqual(max(hi for lo, hi in delta.getextrema()), 16)
        self.assertLessEqual(max(ImageStat.Stat(delta).rms), 0.5)
        mask = actual.getchannel("A").point(lambda v: 255 if v > 128 else 0)
        expected = target.getchannel("A").point(lambda v: 255 if v > 128 else 0)
        self.assertIsNone(ImageChops.subtract(mask, expected.filter(ImageFilter.MaxFilter(3))).getbbox())
        self.assertIsNone(ImageChops.subtract(expected.filter(ImageFilter.MinFilter(3)), mask).getbbox())

    def test_all_twelve_cells_match_their_source_without_clipping(self):
        spec = json.loads((ART / "calibrage.json").read_text())
        atlas = Image.open(ROOT / "assets/deux_d/figures/garde_lance.webp").convert("RGBA")
        w, h = spec["cellule"]
        self.assertEqual(atlas.size, (3 * w, 4 * h))
        ref = json.loads((ROOT / "data/deux_d/lance_reference.json").read_text())["porteurs"]["garde_essomba"]
        for i, pose in enumerate(spec["poses"]):
            source = Image.open(ART / "sources" / pose["source"])
            expected, transform = prepare(source, pose["scale"], (w, h), spec["sol"], spec["seuil_bruit_alpha"])
            for side in range(2):
                x, y = (i % 3) * w, (i // 3 + side * 2) * h
                actual = atlas.crop((x, y, x + w, y + h))
                target = expected if side else ImageOps.mirror(expected)
                self.assert_painting_matches(actual, target)
                if side:
                    opposite = atlas.crop((x, y - 2 * h, x + w, y - h))
                    self.assertEqual(actual.tobytes(), ImageOps.mirror(opposite).tobytes())
                box = actual.getchannel("A").getbbox()
                self.assertGreaterEqual(min(box), 8)
                self.assertLessEqual(box[2], w - 8)
                self.assertLessEqual(box[3], h - 8)
            support = point(pose["appui_gauche"], transform, w)
            self.assertEqual(support, ref["appuis"][pose["pose"]])
            # Un appui déclaré sur du vide déplacerait le personnage et son ombre à tort.
            px, py = round(w - support[0]), round(support[1])
            self.assertGreater(expected.getpixel((px, py))[3], 100, pose["pose"])

    def test_comparison_rejects_a_missing_spear_blade(self):
        atlas = Image.open(ROOT / "assets/deux_d/figures/garde_lance.webp").convert("RGBA")
        target = atlas.crop((0, 1024, 680, 1536))
        broken = target.copy()
        broken.paste((0, 0, 0, 0), (95, 250, 190, 290))
        with self.assertRaises(AssertionError):
            self.assert_painting_matches(broken, target)


if __name__ == "__main__":
    unittest.main()
