"""Lecture des accesseurs entiers normalisés : les modèles quantifiés ont fait échouer le contrôle des bustes (24/12)."""
import os
import sys
import unittest

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from glb_alleger import accessor_array  # noqa: E402


class AccessorTest(unittest.TestCase):
    def test_normalized_integers_come_back_as_reals(self):
        for kind, code in ((np.int8, 5120), (np.int16, 5122), (np.uint8, 5121), (np.uint16, 5123)):
            top = np.iinfo(kind).max
            blob = np.array([[top, 0, 0], [0, top, top]], kind).tobytes()
            acc = {"bufferView": 0, "componentType": code, "count": 2, "type": "VEC3", "normalized": True}
            out = accessor_array({"accessors": [acc], "bufferViews": [{"buffer": 0, "byteLength": len(blob)}]}, blob, 0)
            np.testing.assert_allclose(out, [[1, 0, 0], [0, 1, 1]])


if __name__ == "__main__":
    unittest.main()
