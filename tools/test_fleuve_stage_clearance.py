"""Le dégagement de la scène ne laisse pas un collider invisible et reste idempotent."""
import copy
import importlib.util
import json
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location("clearance", ROOT / "tools/region/fleuve_stage_clearance.py")
CLEAR = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(CLEAR)


class BankClearance(unittest.TestCase):
    def test_visual_tree_and_collider_leave_together_without_touching_other_plants(self):
        tree = [-96, 50.2, 185, 1.18]
        far = [-90.5, 52.4, 195, 1.07]
        data = {"semis_region": [{"piece": "paletuvier_b", "points": [tree, far]},
                                 {"piece": "nenuphars", "points": [tree.copy()]}],
                "blocs": [{"id": "paletuvier_b_48", "position": [-96.01, -.3, 50.24]},
                          {"id": "paletuvier_b_1", "position": [-90.5, -.3, 52.41]},
                          {"id": "berge", "position": [-94, 0, 49]}],
                "herbes": {"pied": "31421f", "vides": [{"centre": [0, 0], "taille": [1, 1]}]}}
        CLEAR.apply(data)
        self.assertEqual(data["semis_region"][0]["points"], [far])
        self.assertEqual(data["semis_region"][1]["points"], [tree])
        self.assertEqual([x["id"] for x in data["blocs"]], ["paletuvier_b_1", "berge"])
        self.assertEqual(data["herbes"]["pied"], "31421f")
        self.assertEqual(len(data["herbes"]["vides"]), 2)
        once = copy.deepcopy(data)
        CLEAR.apply(data)
        self.assertEqual(data, once)

    def test_the_delivered_region_is_already_calibrated(self):
        data = json.loads((ROOT / "data/lieux/fleuve_region.json").read_text())
        before = copy.deepcopy(data)
        CLEAR.apply(data)
        self.assertEqual(data, before)


if __name__ == "__main__":
    unittest.main()
