"""Tests des musiques de région (python3 -m unittest discover -s tools/audio)."""
import glob
import os
import shutil
import sys
import unittest

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from composer_regions import REGIONS  # noqa: E402
from importer import RATE, read_wav, section_length, step_seconds  # noqa: E402
from regional import Piece, chord, pitch, tune  # noqa: E402

REGIONS_CLIMAT = {"capitale", "monts_voiles", "source", "hautes_savanes", "lacs_de_brume",
                  "collines_de_fer", "foret_des_racines", "grand_fleuve", "hautes_terres", "gue_et_camp"}
V38 = {"r_abalafon", "r_akalimba", "r_ambira", "r_osaxtenor"}


class NotationTest(unittest.TestCase):
    def test_pitch_names(self):
        self.assertEqual(pitch("c4"), 60)
        self.assertEqual(pitch("a4"), 69)
        self.assertEqual(pitch("bb3"), 58)
        self.assertEqual(pitch("c#5"), 73)
        self.assertEqual(pitch("b4"), 71)

    def test_tune_and_rests(self):
        self.assertEqual(tune("a4.3 -.6"), [(69, 3.0), (None, 6.0)])

    def test_chords(self):
        self.assertEqual(chord("Dm"), ([50, 53, 57], 38))
        self.assertEqual(chord("Bb7")[0], [58, 62, 65, 68])
        self.assertEqual(chord("F#")[1], 42)
        self.assertEqual(chord("G/F"), ([55, 59, 62], 41))

    def test_melody_off_the_bar_is_refused(self):
        pc = Piece("essai", 80)
        sec = pc.section("jour", ["C"])
        with self.assertRaises(ValueError):
            sec.melody(pc.track("f", "Flûte", "r_oflute"), "c5.5")


class RegionsTest(unittest.TestCase):
    def test_one_piece_per_climate_region(self):
        self.assertEqual(set(REGIONS), REGIONS_CLIMAT)

    def test_each_piece_has_a_day_and_a_night_loop(self):
        for name, build in REGIONS.items():
            proj = build()["project"]
            self.assertEqual([m["name"] for m in proj["markers"]], ["jour", "nuit"], name)
            exp = proj["exp"]
            self.assertEqual((exp["range"], exp["fmt"], exp["game"]), ("marks", "ogg", True), name)
            for sec in ("jour", "nuit"):
                seconds = section_length(proj, sec) / RATE
                self.assertTrue(30 <= seconds <= 70, f"{name}/{sec} : {seconds:.1f} s")

    def test_notes_stay_inside_their_section(self):
        for name, build in REGIONS.items():
            proj = build()["project"]
            night = proj["markers"][1]["s"]
            total = proj["tracks"][0]["clips"][0]["len"]
            for t in proj["tracks"]:
                for n in t["clips"][0].get("notes", []):
                    end = n["s"] + n["l"]
                    self.assertLessEqual(end, total + 0.01, f"{name}/{t['name']}")
                    if n["s"] < night:
                        self.assertLessEqual(end, night + 0.01, f"{name}/{t['name']} déborde sur la nuit")

    def test_african_instruments_of_v38_are_used(self):
        used = set()
        for build in REGIONS.values():
            used |= {t["synth"]["preset"] for t in build()["project"]["tracks"] if t["type"] == "synth"}
        self.assertEqual(V38 & used, V38)

    def test_pieces_are_reproducible(self):
        self.assertEqual(REGIONS["source"](), REGIONS["source"]())
        self.assertGreater(step_seconds(REGIONS["source"]()["project"]), 0)



@unittest.skipUnless(shutil.which("ffmpeg"), "ffmpeg absent")
class LoopSeamTest(unittest.TestCase):
    def test_loops_wrap_without_a_click(self):
        # Bug du 10 décembre : en 0.38, la section « nuit » rendue gardait la fin du « jour »
        # (réverb, notes tenues) à son début : un saut net à chaque reprise de la boucle.
        root = os.path.join(os.path.dirname(__file__), "..", "..", "assets", "audio", "musique", "regions")
        files = sorted(glob.glob(os.path.join(root, "*.ogg")))
        self.assertEqual(len(files), 20)
        for path in files:
            x = read_wav(path)
            jump = float(np.max(np.abs(x[0] - x[-1])))
            typical = float(np.median(np.abs(np.diff(x[:RATE], axis=0))))
            self.assertLess(jump, max(10 * typical, 0.006), os.path.basename(path))


if __name__ == "__main__":
    unittest.main()
