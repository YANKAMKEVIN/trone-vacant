import json
from pathlib import Path
import unittest
from check_duel_adulte import check

class AdultProofTests(unittest.TestCase):
    def setUp(self):
        self.data=json.loads((Path(__file__).resolve().parents[2]/"tests/fixtures/capture/duel_adulte.json").read_text())
    def test_complete_engine_receipt_passes(self): check(self.data)
    def test_child_cannot_replace_the_adult(self):
        self.data["modele"]="res://assets/personnages/kame/kame.glb"
        with self.assertRaises(AssertionError):check(self.data)
    def test_missing_contact_is_rejected(self):
        self.data["actions"][0]["contacts_s"]=[]
        with self.assertRaises(AssertionError):check(self.data)
    def test_missing_recovery_picture_is_rejected(self):
        self.data["images"].pop()
        with self.assertRaises(AssertionError):check(self.data)
    def test_refused_action_cannot_validate_the_duel(self):
        self.data["actions"][2]["events"].append({"type":"refus"})
        with self.assertRaises(AssertionError):check(self.data)
