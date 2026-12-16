"""Régression du film faussement validé : images noires et poussières seules refusées."""
import unittest
from check_lance_originale import visible_frame


class VisibleFrameTest(unittest.TestCase):
    def test_black_with_a_few_sparks_is_rejected(self):
        self.assertFalse(visible_frame(bytes(2048)))
        self.assertFalse(visible_frame(bytes([0] * 2040 + [220] * 8)))
        self.assertFalse(visible_frame(b""))

    def test_a_dark_scene_with_a_readable_subject_is_accepted(self):
        self.assertTrue(visible_frame(bytes([8] * 1900 + [50] * 148)))


if __name__ == "__main__":
    unittest.main()
