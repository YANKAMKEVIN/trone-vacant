"""Le compagnon adulte fait face au héros : son plan d'épaule est légitime."""
import unittest
from check_dialogue_frames import check_rows


class DialogueFramesTest(unittest.TestCase):
    def rows(self):
        return [{"image": f"{who}_{kind}.png", "plan": kind if who == "tidiane_adulte" else "rapproche",
                 "graphismes": "haut", "audio": "Dummy"}
                for who in ("sekou", "tidiane", "tidiane_adulte")
                for kind in ("rapproche", "gros_plan", "epaule")]

    def test_adult_reverse_shot_is_allowed(self):
        check_rows(self.rows())

    def test_court_still_requires_camera_in_front_of_the_actor(self):
        rows = self.rows()
        rows[0]["plan"] = "epaule"
        with self.assertRaises(AssertionError):
            check_rows(rows)

    def test_missing_adult_frame_is_rejected(self):
        with self.assertRaises(AssertionError):
            check_rows(self.rows()[:-1])


if __name__ == "__main__":
    unittest.main()
