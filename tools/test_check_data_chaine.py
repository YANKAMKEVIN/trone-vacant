import os
import tempfile
import unittest

from check_data_chaine import check_chain


def _loader(files):
    def load(rel, errors):
        return files.get(rel, {})
    return load


class ChainTest(unittest.TestCase):
    def _run(self, starts, ends=None):
        ends = ends if ends is not None else [{"fin": f"chapitre{i}.fini"} for i in range(1, 15)]
        with tempfile.TemporaryDirectory() as data:
            os.makedirs(os.path.join(data, "debug_start"))
            files = {"recit/chapitres.json": {"chapitres": ends}}
            for name, flags in starts.items():
                open(os.path.join(data, "debug_start", name + ".json"), "w").close()
                files[f"debug_start/{name}.json"] = {"flags": flags}
            errors = []
            check_chain(errors, _loader(files), data)
            return errors

    def test_full_chain_passes(self):
        flags = {"prologue.fini": True, **{f"chapitre{k}.fini": True for k in range(1, 8)}}
        self.assertEqual(self._run({"chapitre8": flags}), [])

    def test_broken_chain_is_reported(self):
        flags = {"prologue.fini": True, **{f"chapitre{k}.fini": True for k in range(1, 8)}}
        del flags["chapitre4.fini"]
        self.assertTrue(any("chapitre4.fini" in e for e in self._run({"chapitre8": flags})))

    def test_start_must_not_finish_its_own_chapter(self):
        flags = {"prologue.fini": True, "chapitre3.fini": True}
        self.assertTrue(any("son" in e or "fait jouer" in e for e in self._run({"chapitre3": flags})))

    def test_missing_chapter_end_is_reported(self):
        self.assertTrue(self._run({}, ends=[{"fin": "chapitre1.fini"}]))


if __name__ == "__main__":
    unittest.main()
