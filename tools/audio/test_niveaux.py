"""Tests de la passe de mixage (python3 -m unittest discover tools/audio -p "test_niveaux.py").
Bibliothèque standard seulement : ni ffmpeg ni numpy (la CI des contrôles n'en a pas besoin)."""
import json
import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import niveaux as nv  # noqa: E402

LOG = """
[Parsed_ebur128_1] t: 0.1  TARGET:-23 LUFS    M:-120.7 S:-120.7     I: -70.0 LUFS
[Parsed_ebur128_1] t: 0.4  TARGET:-23 LUFS    M: -18.2 S:-120.7     I: -18.2 LUFS
[Parsed_ebur128_1] t: 0.5  TARGET:-23 LUFS    M: -22.9 S:-120.7     I: -19.9 LUFS
[Parsed_ebur128_1] t: 0.8  TARGET:-23 LUFS    M:   nan S:-120.7     I: -21.6 LUFS
  Integrated loudness:
    I:         -21.6 LUFS
  True peak:
    Peak:       -8.3 dBFS
"""

MIXAGE = {
    "crete_max_dbtp": -1.0,
    "familles": {
        "musique": {"mesure": "integre", "cible_lufs": -18.0, "tolerance_lu": 1.0},
        "combat": {"mesure": "crete_momentanee", "cible_lufs": -18.0, "tolerance_lu": 4.0,
                   "garder_ecarts": True},
    },
    "rapports": [{"famille": "combat", "reference": "musique", "ecart_min_lu": 1.0}],
}


def entry(ident, famille, fichiers, vol):
    return {"id": ident, "famille": famille, "source": "x.json", "chemin": [],
            "fichiers": fichiers, "volume_db": vol}


def mesure(lufs_i, m_max, peak):
    return {"lufs_i": lufs_i, "lufs_m_max": m_max, "crete_dbtp": peak}


class ParseTest(unittest.TestCase):
    def test_summary_and_loudest_moment(self):
        r = nv.parse_ebur128(LOG)
        self.assertEqual(r, {"lufs_i": -21.6, "lufs_m_max": -18.2, "crete_dbtp": -8.3})

    def test_incomplete_log_is_refused(self):
        with self.assertRaises(ValueError):
            nv.parse_ebur128("rien")


class LevelTest(unittest.TestCase):
    def test_played_level_adds_volume_and_uses_family_measure(self):
        m = {"a": mesure(-20.0, -14.0, -3.0)}
        self.assertEqual(nv.played(entry("x", "musique", ["a"], 2.0), m,
                                   MIXAGE["familles"]["musique"])["lufs"], -18.0)
        self.assertEqual(nv.played(entry("x", "combat", ["a"], -2.0), m,
                                   MIXAGE["familles"]["combat"])["lufs"], -16.0)

    def test_several_files_average_loudness_and_keep_worst_peak(self):
        m = {"a": mesure(0, -20.0, -6.0), "b": mesure(0, -16.0, -2.0)}
        lvl = nv.played(entry("x", "combat", ["a", "b"], 0.0), m, MIXAGE["familles"]["combat"])
        self.assertEqual((lvl["lufs"], lvl["crete_dbtp"]), (-18.0, -2.0))

    def test_correction_reaches_target(self):
        m = {"a": mesure(-21.0, 0, -8.0)}
        e = entry("x", "musique", ["a"], -4.0)
        self.assertEqual(nv.corrected_volume(e, m, MIXAGE["familles"]["musique"], MIXAGE), 3.0)

    def test_correction_never_exceeds_peak(self):
        # Un fichier déjà crête à −1,3 dBTP ne monte pas, même loin sous sa cible.
        m = {"a": mesure(-22.0, 0, -1.3)}
        e = entry("x", "musique", ["a"], -4.0)
        self.assertEqual(nv.corrected_volume(e, m, MIXAGE["familles"]["musique"], MIXAGE), 0.0)

    def test_correction_rounding_stays_in_range(self):
        # Cible + écart bornée à −17 ; l'arrondi au demi-décibel ne doit pas sortir à −16,8.
        mix = dict(MIXAGE, ecarts={"x": 3.0})
        m = {"a": mesure(-20.2, 0, -12.0)}
        e = entry("x", "musique", ["a"], 0.0)
        vol = nv.corrected_volume(e, m, mix["familles"]["musique"], mix)
        self.assertLessEqual(-20.2 + vol, -17.0)

    def test_offsets_keep_intended_hierarchy(self):
        es = [entry("coup", "combat", [], -2.0), entry("souffle", "combat", [], -6.0),
              entry("m", "musique", [], -4.0)]
        self.assertEqual(nv.intended_offsets(es, MIXAGE), {"coup": 2.0, "souffle": -2.0})


class CheckTest(unittest.TestCase):
    def test_out_of_range_and_clipping_are_refused(self):
        m = {"a": mesure(-25.0, 0, -0.5)}
        errors = nv.check([entry("x", "musique", ["a"], 0.0)], m, MIXAGE)
        self.assertTrue(any("hors de la plage" in e for e in errors))
        self.assertTrue(any("sature" in e for e in errors))

    def test_exception_lowers_floor(self):
        mix = dict(MIXAGE, exceptions={"x": {"plancher_lufs": -22.0, "raison": "crête"}})
        m = {"a": mesure(-21.5, 0, -1.2)}
        self.assertEqual(nv.check([entry("x", "musique", ["a"], 0.0)], m, mix), [])

    def test_unmeasured_file_is_refused(self):
        errors = nv.check([entry("x", "musique", ["absent"], 0.0)], {}, MIXAGE)
        self.assertIn("non mesuré", errors[0])

    def test_family_ratio(self):
        m = {"a": mesure(-18.0, 0, -6.0), "b": mesure(0, -18.5, -6.0)}
        errors = nv.check([entry("m", "musique", ["a"], 0.0), entry("c", "combat", ["b"], 0.0)],
                          m, MIXAGE)
        self.assertTrue(any(e.startswith("rapport") for e in errors))


class EditTest(unittest.TestCase):
    TEXT = ('{\n  "musiques": {\n    "combat": {"fichier": "a", "volume_db": -3.0}\n  },\n'
            '  "sons": {\n    "combat": {\n      "fichier": "b",\n      "volume_db": -16\n    }\n'
            '  }\n}\n')

    def test_edit_targets_the_right_entry_and_keeps_layout(self):
        out = nv.set_volume_text(self.TEXT, ["sons", "combat"], -5.5)
        data = json.loads(out)
        self.assertEqual(data["sons"]["combat"]["volume_db"], -5.5)
        self.assertEqual(data["musiques"]["combat"]["volume_db"], -3.0)
        self.assertEqual(out.count("\n"), self.TEXT.count("\n"))

    def test_missing_entry_raises(self):
        with self.assertRaises(KeyError):
            nv.set_volume_text(self.TEXT, ["sons", "absent"], 0.0)


class LimiterPlanTest(unittest.TestCase):
    def test_sound_free_to_reach_target_is_left_alone(self):
        m = {"a": mesure(-21.0, 0, -8.0)}
        self.assertEqual(nv.limiter_plan([entry("x", "musique", ["a"], 0.0)], m, MIXAGE), {})

    def test_peak_bound_sound_gets_a_crest_goal(self):
        # −22 LUFS, crête −1,3 : pour jouer à −18 sans dépasser −1 dBTP (marge 0,5),
        # la crête doit rester 16,5 dB au-dessus du niveau (écart actuel 20,7).
        m = {"a": mesure(-22.0, 0, -1.3)}
        plan = nv.limiter_plan([entry("x", "musique", ["a"], 0.0)], m, MIXAGE)
        self.assertEqual(plan, {"a": {"ecart_max": 16.5, "mesure": "integre"}})

    def test_several_files_keep_their_place_and_only_the_sharp_one_is_cut(self):
        # Coup visé à −18 : fichiers à −20 et −22 (moyenne −21), volume voulu +3.
        m = {"a": mesure(0, -20.0, -1.0), "b": mesure(0, -22.0, -10.0)}
        plan = nv.limiter_plan([entry("x", "combat", ["a", "b"], 0.0)], m, MIXAGE)
        self.assertEqual(list(plan), ["a"])
        self.assertAlmostEqual(plan["a"]["ecart_max"], 15.5)

    def test_shared_file_takes_the_tightest_goal(self):
        mix = dict(MIXAGE, ecarts={"y": 2.0})
        m = {"a": mesure(0, -22.0, -1.0)}
        plan = nv.limiter_plan([entry("x", "combat", ["a"], 0.0),
                                entry("y", "combat", ["a"], 0.0)], m, mix)
        self.assertAlmostEqual(plan["a"]["ecart_max"], 14.5)


class DataTest(unittest.TestCase):
    def test_real_data_inventory_covers_every_source(self):
        fams = {e["famille"] for e in nv.inventory()}
        self.assertLessEqual({"musique", "combat", "interface", "ambiance", "faune"}, fams)
        mix = nv.load_json(nv.MIXAGE)
        self.assertLessEqual(fams, set(mix["familles"]))


if __name__ == "__main__":
    unittest.main()
