"""Une animation seule ne prouve ni les dégâts ni la réaction du combat."""
import unittest
from check_duel_vivant import check, check_video


def proof():
    return {
        "meme_corps": True, "corps_id": "42", "vitesse": 1.0, "duree_s": 36,
        "graphismes": "haut",
        "visibilite": {"images_evaluees": 1080, "images_masquees": 0},
        "excursion_buste_m": .017, "rendu": False, "issue": "victoire",
        "reactions": [{"angle_rad": .08, "chute": False}] * 2 + [
            {"angle_rad": 0, "chute": True}],
        "actions": [
            {"acteur": actor, "technique": technique, "derive_racine_m": 0,
             "debut_s": i * 8, "fin_s": i * 8 + 7, "contacts_s": [4],
             "consequences": ["action", "degats"], "degats": [{"montant": 30}]}
            for i, (actor, technique) in enumerate([
                ("kame", "frapper_lance"), ("garde_essomba#1", "frapper_garde"),
                ("kame", "frapper_lance")])],
    }


class DuelProofTests(unittest.TestCase):
    def test_shorter_duel_still_requires_full_visibility_sampling(self):
        data = proof()
        data["duree_s"] = 24
        data["visibilite"]["images_evaluees"] = 720
        check(data)
        data["visibilite"]["images_evaluees"] = 300
        with self.assertRaises(AssertionError):
            check(data)

    def test_native_quality_must_be_explicit(self):
        data = proof()
        data["graphismes"] = ""
        with self.assertRaises(AssertionError):
            check(data)

    def test_complete_real_actions_are_accepted(self):
        check(proof())

    def test_refused_action_cannot_pass_as_a_visible_hit(self):
        data = proof()
        data["actions"][1]["consequences"] = ["refus"]
        data["actions"][1]["degats"] = []
        with self.assertRaises(AssertionError):
            check(data)

    def test_damage_without_body_reaction_is_not_enough(self):
        data = proof()
        data["reactions"][0] = {"angle_rad": 0, "chute": False}
        with self.assertRaises(AssertionError):
            check(data)

    def test_foreground_post_must_not_hide_the_opponent(self):
        data = proof()
        data["visibilite"]["images_masquees"] = 1
        with self.assertRaises(AssertionError):
            check(data)

    def test_video_uses_the_same_full_frame_as_the_stills(self):
        probe = {"streams": [{"codec_type": "video", "width": 1280, "height": 720}],
                 "format": {"duration": "36.3"}}
        check_video(probe, 36.3)

    def test_old_cropped_movie_resolution_is_rejected(self):
        probe = {"streams": [{"codec_type": "video", "width": 1170, "height": 540}],
                 "format": {"duration": "36.3"}}
        with self.assertRaises(AssertionError):
            check_video(probe, 36.3)

    def test_audio_is_rejected_even_with_the_right_frame(self):
        probe = {"streams": [{"codec_type": "video", "width": 1280, "height": 720},
                             {"codec_type": "audio"}], "format": {"duration": "36.3"}}
        with self.assertRaises(AssertionError):
            check_video(probe, 36.3)
