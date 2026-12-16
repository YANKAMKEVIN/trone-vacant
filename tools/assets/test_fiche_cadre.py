import unittest
from fiche_cadre import orthographic_scale


class ReferenceFrameTest(unittest.TestCase):
    def test_broad_colossus_fits_the_portrait_reference(self):
        height, width, aspect = 2.724, 2.465, 700 / 1100
        scale = orthographic_scale(height, width, aspect)
        self.assertGreater(scale, height)
        self.assertGreater(scale * aspect, width, "les bras ne sont pas coupés")

    def test_a_long_creature_fits_landscape_in_both_axes(self):
        height, width, aspect = 2.0, 4.0, 1100 / 700
        scale = orthographic_scale(height, width, aspect)
        self.assertGreater(scale, width)
        self.assertGreater(scale / aspect, height)

    def test_portrait_profiles_and_square_keep_their_margin(self):
        for aspect in (700 / 1100, 1.0, 1100 / 700):
            scale = orthographic_scale(3.0, 1.2, aspect)
            self.assertGreaterEqual(scale / max(1.0, aspect), 3.0 * 1.08)
            self.assertGreaterEqual(scale / max(1.0, 1.0 / aspect), 1.2 * 1.08)


if __name__ == "__main__":
    unittest.main()
