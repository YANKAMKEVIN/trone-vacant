"""Préserver le dessin validé et les miroirs exacts de la planche étendue."""
import unittest
from PIL import Image, ImageChops, ImageOps
from kame_lance_duel_2d import ROOT, assemble


class AtlasTest(unittest.TestCase):
    def test_original_twelve_frames_are_pixel_identical(self):
        atlas, _ = assemble()
        original = Image.open(ROOT / 'assets/deux_d/figures/kame_lance.webp').convert('RGBA')
        for side in range(2):
            copied = atlas.crop((0, side * 1260, 1734, side * 1260 + 840))
            self.assertEqual(copied.tobytes(), original.crop((0, side * 840, 1734, side * 840 + 840)).tobytes())

    def test_new_frames_are_exact_mirrors_with_visible_margin(self):
        atlas, points = assemble()
        for i, pose in enumerate(points):
            right = atlas.crop((i * 578, 840, (i + 1) * 578, 1260))
            left = atlas.crop((i * 578, 2100, (i + 1) * 578, 2520))
            self.assertEqual(ImageOps.mirror(right).tobytes(), left.tobytes())
            box = right.getchannel('A').getbbox()
            self.assertGreater(box[0], 5)
            self.assertLess(box[2], 573)
            self.assertGreater(box[1], 5)
            self.assertLessEqual(box[3], 420)
            for point in points[pose].values():
                self.assertTrue(0 <= point[0] <= 578 and 0 <= point[1] <= 420)

    def test_delivered_complement_matches_the_calibration_without_downscaling(self):
        atlas, _ = assemble()
        delivered = Image.open(ROOT / 'assets/deux_d/figures/kame_lance_duel.webp').convert('RGBA')
        self.assertEqual(delivered.size, (1734, 840))
        for side, source_y in enumerate([840, 2100]):
            self.assertEqual(delivered.crop((0,side*420,1734,(side+1)*420)).tobytes(),
                             atlas.crop((0,source_y,1734,source_y+420)).tobytes())


if __name__ == '__main__':
    unittest.main()
