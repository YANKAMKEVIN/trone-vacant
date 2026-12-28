"""Tableau des triangles par lieu : tri, sommes et écart au budget."""
import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import tableau_lieux as t  # noqa: E402


def row(place: str, decor: int, story: int, **more) -> dict:
    out = {"lieu": place, "chapitre": 0, "eclairage": "", "moment": "", "decor": decor, "recit": story}
    out.update({k: 0 for k in t.PEOPLE if k not in out})
    out.update(more)
    out["total"] = decor + sum(out[k] for k in t.PEOPLE)
    return out


class Tableau(unittest.TestCase):
    def test_heaviest_first_with_gap_to_budget(self):
        lines = t.table([row("petit", 1000, 0), row("grand", 200000, 60000, heros=5000)], 250000)
        self.assertEqual([line.split(" | ")[0] for line in lines[2:]], ["| grand", "| petit"])
        self.assertIn("| 65 000 | 265 000 | +15 000 |", lines[2])
        self.assertTrue(lines[3].endswith("| -249 000 |"))

    def test_before_column(self):
        lines = t.table([row("a", 10, 0), row("neuf", 5, 0)], 100, {"a": 40})
        self.assertIn("| 10 | 40 | -90 |", lines[2])
        self.assertIn("| — |", lines[3])

    def test_moment_reads_chapter_and_lighting(self):
        self.assertEqual(t.moment(row("a", 0, 0, eclairage="fete")), "prologue [fete]")
        self.assertEqual(t.moment(row("a", 0, 0, chapitre=5, moment="conseil")), "ch. 5, conseil")


if __name__ == "__main__":
    unittest.main()
