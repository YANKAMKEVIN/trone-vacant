import json
from pathlib import Path
import unittest
from unittest.mock import patch
from check_signature_percee import check

FIXTURE = Path(__file__).resolve().parents[2] / "tests/fixtures/capture/signature_percee.json"


class SignatureProofTests(unittest.TestCase):
    def setUp(self):
        self.data = json.loads(FIXTURE.read_text())

    def test_complete_engine_receipt_passes(self):
        check(self.data)

    def test_missing_recovery_cannot_pass_as_a_finished_attack(self):
        self.data["actions"][1]["phases"].remove("recuperation")
        with self.assertRaises(AssertionError):
            check(self.data)

    def test_cost_is_not_changed_for_the_spectacle(self):
        self.data["actions"][1]["energie"] = 50
        with self.assertRaises(AssertionError):
            check(self.data)

    def test_refused_action_is_not_a_valid_visual_hit(self):
        self.data["actions"][2]["consequences"] = ["refus"]
        with self.assertRaises(AssertionError):
            check(self.data)

    def test_same_body_is_used_for_ordinary_and_powered_attacks(self):
        self.data["actions"][1]["corps_id"] = "replacement"
        with self.assertRaises(AssertionError):
            check(self.data)

    def test_missing_charge_picture_is_rejected(self):
        self.data["images"] = [s for s in self.data["images"] if s["nom"] != "foudre_adulte_preparation"]
        with self.assertRaises(AssertionError):
            check(self.data)

    def test_native_video_must_have_no_audio_track(self):
        self.data["rendu"] = True
        probe = {"streams": [{"codec_type": "video", "width": 1280, "height": 720},
                              {"codec_type": "audio"}], "format": {"duration": "21.8"}}
        with patch("check_signature_percee.check_image"), patch(
                "check_signature_percee.subprocess.check_output", return_value=json.dumps(probe).encode()):
            with self.assertRaises(AssertionError):
                check(self.data)
