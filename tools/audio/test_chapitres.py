"""Tests des musiques des chapitres 12 à 14 (python3 -m unittest discover -s tools/audio)."""
import glob
import os
import shutil
import sys
import unittest

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chapitres import MORCEAUX, UNE_FOIS  # noqa: E402
from importer import RATE, read_wav, section_length  # noqa: E402

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
OGG = os.path.join(ROOT, "assets", "audio", "musique", "chapitres")


class PiecesTest(unittest.TestCase):
    def test_sections_and_lengths(self):
        expected = {"musique_siege": ["jour", "nuit"], "musique_infiltration": ["nuit"],
                    "musique_duel_essomba": ["phase1", "phase2", "phase3"], "musique_boss_siege": ["combat"]}
        for name, secs in expected.items():
            proj = MORCEAUX[name]()["project"]
            self.assertEqual([m["name"] for m in proj["markers"]], secs, name)
            for s in secs:
                self.assertTrue(30 <= section_length(proj, s) / RATE <= 80, f"{name}/{s}")
        for name in UNE_FOIS:
            proj = MORCEAUX[name]()["project"]
            self.assertEqual(len(proj["markers"]), 1, name)

    def test_reproducible(self):
        self.assertEqual(MORCEAUX["musique_siege"](), MORCEAUX["musique_siege"]())


@unittest.skipUnless(shutil.which("ffmpeg"), "ffmpeg absent")
class FilesTest(unittest.TestCase):
    def test_loops_wrap_without_a_click(self):
        files = [f for f in sorted(glob.glob(os.path.join(OGG, "*.ogg")))
                 if os.path.basename(f)[:-4] not in UNE_FOIS]
        self.assertEqual(len(files), 7)
        for path in files:
            x = read_wav(path)
            jump = float(np.max(np.abs(x[0] - x[-1])))
            step = float(np.percentile(np.abs(np.diff(x, axis=0)), 99.9))
            self.assertLess(jump, 1.5 * step, os.path.basename(path))

    def test_one_shots_end_in_silence(self):
        for name, low, high in (("musique_fin_couronnement", 50, 70), ("musique_fin_prix_fort", 50, 70),
                                ("musique_fin_exil", 50, 70), ("jingle_chapitre", 5, 10)):
            x = read_wav(os.path.join(OGG, name + ".ogg"))
            self.assertTrue(low <= len(x) / RATE <= high, name)
            self.assertLess(float(np.max(np.abs(x[-50:]))), 0.01, name)


if __name__ == "__main__":
    unittest.main()
