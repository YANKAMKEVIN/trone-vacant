import os
import tempfile
import unittest

import check_unused_2d as cu


class UnusedTest(unittest.TestCase):
    def test_named_image_is_used_and_stray_one_is_not(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            os.makedirs(os.path.join(tmp, "lieux"))
            for name in ("vu.webp", "perdu.webp", "vu.webp.import"):
                open(os.path.join(tmp, "lieux", name), "w").close()
            cu.ASSETS, cu.ROOT = tmp, tmp
            self.assertEqual(cu.unused('preload("res://assets/deux_d/lieux/vu.webp")'),
                             [os.path.join("lieux", "perdu.webp")])

    def test_orphan_import_is_found(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            open(os.path.join(tmp, "seul.webp.import"), "w").close()
            cu.ASSETS, cu.ROOT = tmp, tmp
            self.assertEqual(cu.orphan_imports(), ["seul.webp.import"])


if __name__ == "__main__":
    unittest.main()
