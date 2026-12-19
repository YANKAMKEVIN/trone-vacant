import json
from pathlib import Path
import unittest
from unittest.mock import patch
from check_serment import check

class SermentProofTests(unittest.TestCase):
    def setUp(self):
        self.data = json.loads((Path(__file__).resolve().parents[2] / "tests/fixtures/capture/serment_du_ciel.json").read_text())

    def test_complete_engine_receipt_passes(self):
        check(self.data)

    def test_multiple_resolutions_are_rejected(self):
        self.data["resolutions"] = 2
        with self.assertRaises(AssertionError): check(self.data)

    def test_missing_recovery_is_rejected(self):
        self.data["images"] = self.data["images"][:-1]
        with self.assertRaises(AssertionError): check(self.data)

    def test_cropped_crown_is_rejected(self):
        self.data["images"][5]["cadre"][4][1] = -.1
        with self.assertRaises(AssertionError): check(self.data)

    def test_new_campaign_unlock_is_rejected(self):
        self.data["catalogue_inchange"] = False
        with self.assertRaises(AssertionError): check(self.data)

    def test_drifting_body_or_camera_is_rejected(self):
        self.data["derive_m"] = .1
        with self.assertRaises(AssertionError): check(self.data)

    def test_video_with_sound_is_rejected(self):
        self.data["rendu"] = True
        probe = {"streams": [{"codec_type": "video", "width": 1280, "height": 720}, {"codec_type": "audio"}],
                 "format": {"duration": "10.87"}}
        with patch("check_serment.check_image"), patch("check_serment.subprocess.check_output", return_value=json.dumps(probe).encode()):
            with self.assertRaises(AssertionError): check(self.data)

    def test_spear_going_through_the_guard_cannot_pass_as_contact(self):
        self.data["images"][3]["pointe"][0] += .6
        with self.assertRaises(AssertionError): check(self.data)

    def test_final_strike_must_reach_the_ground(self):
        self.data["images"][8]["pointe"][1] = .4
        with self.assertRaises(AssertionError): check(self.data)

    def test_actor_cannot_stay_in_guard_during_the_crown_shot(self):
        shot = self.data["images"][5]
        shot["pointe"][1] = shot["hero"][1] + 1.2
        with self.assertRaises(AssertionError): check(self.data)
