"""Tests de la chaîne audio (python3 -m unittest discover tools/audio). Prérequis : numpy, ffmpeg."""
import os
import sys
import unittest

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from importer import RATE, fold_loop, measure  # noqa: E402


class ImporterTest(unittest.TestCase):
    def test_short_sound_is_measured_like_a_long_one(self):
        # Bug du 9 décembre : un son de moins de 400 ms était mesuré à -70 LUFS (aucun bloc
        # ebur128), donc poussé jusqu'à sa crête ; ui_focus sortait à -36 LUFS au lieu de -20.
        t = np.arange(int(0.3 * RATE)) / RATE
        tone = (0.1 * np.sin(2 * np.pi * 1000 * t))[:, None]
        lufs, _ = measure(tone)
        self.assertGreater(lufs, -40.0)

    def test_fold_loop_adds_tail_to_start(self):
        x = np.zeros((10, 1))
        x[8] = 1.0
        x[2] = 0.5
        y = fold_loop(x, 6)
        self.assertEqual(len(y), 6)
        self.assertAlmostEqual(float(y[2, 0]), 1.5)


if __name__ == "__main__":
    unittest.main()
