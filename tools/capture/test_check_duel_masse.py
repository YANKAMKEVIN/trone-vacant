import json
from pathlib import Path
import unittest
from check_duel_adulte import check


class MassProofTests(unittest.TestCase):
    def setUp(self):
        path = Path(__file__).resolve().parents[2] / "tests/fixtures/capture/duel_masse.json"
        self.data = json.loads(path.read_text())

    def test_real_engine_receipt_passes(self):
        check(self.data)

    def test_missed_head_cost_walk_or_missing_timing_cannot_pass(self):
        for defect in ["head", "cost", "walk", "timing", "contact", "damage", "return"]:
            data = json.loads(json.dumps(self.data))
            action = data["actions"][1]
            if defect == "head": action["distances_tete_m"][0] = .3
            if defect == "cost": action["energie"] = 100
            if defect == "walk": action["trajets"] = ["pas"]
            if defect == "timing": action["offense"] = []
            if defect == "contact": action["contacts_s"] = []
            if defect == "damage": action["events"] = [{"type": "action"}]
            if defect == "return": action["derive_m"] = .2
            with self.subTest(defect=defect), self.assertRaises(AssertionError):
                check(data)

    def test_child_effects_or_cut_feet_cannot_pass(self):
        for defect in ["child", "particles", "foot", "recovery", "grip"]:
            data = json.loads(json.dumps(self.data))
            if defect == "child": data["adulte"] = False
            if defect == "particles": data["sans_particules"] = False
            if defect == "foot": data["images"][3]["poses"]["kame"]["cadre_pieds"][0][1] = 1.1
            if defect == "recovery": data["images"].pop()
            if defect == "grip": data["images"][3]["poses"]["kame"]["ecart_main_m"] = .04
            with self.subTest(defect=defect), self.assertRaises(AssertionError):
                check(data)
