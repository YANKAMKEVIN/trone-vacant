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

    def test_new_proof_requires_real_upright_torso_contact_and_two_visible_bodies(self):
        check(self.data)
        for defect in ["torso", "mask", "guard"]:
            data = json.loads(json.dumps(self.data))
            if defect == "torso": data["actions"][0]["distances_torse_reel_m"] = [.36]
            if defect == "guard": data["garde_adverse"] = "ancienne_fente"
            if defect == "mask":
                shot = next(s for s in data["images"] if s["nom"].endswith("_contact"))
                shot["poses"]["garde_essomba#1"]["torse_ecran"][0] = shot["poses"]["kame"]["torse_ecran"][0]
            with self.subTest(defect=defect), self.assertRaises(AssertionError):
                check(data)

    def test_real_effect_receipt_has_one_matching_contact_at_the_actual_weapon_head(self):
        path = Path(__file__).resolve().parents[2] / "tests/fixtures/capture/duel_masse_effets.json"
        data = json.loads(path.read_text())
        check(data)
        for defect in ["missing", "wrong", "offset", "duplicate", "particles"]:
            broken = json.loads(json.dumps(data))
            action = broken["actions"][0]
            if defect == "missing": action["fx_contacts"] = [[]]
            if defect == "wrong": action["fx_contacts"][0][0]["type"] = "contact_lance"
            if defect == "offset": action["fx_contacts"][0][0]["distance_tete_m"] = .3
            if defect == "duplicate": action["fx_contacts"][0] *= 2
            if defect == "particles": broken["sans_particules"] = True
            with self.subTest(defect=defect), self.assertRaises(AssertionError):
                check(broken)
