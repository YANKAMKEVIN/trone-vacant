import unittest

import check_core_tests as c


class CoreTestsGate(unittest.TestCase):
    def test_untested_new_class_fails(self) -> None:
        errors = c.problems({"Neuf": "core/x/neuf.gd"}, set(), set())
        self.assertEqual(len(errors), 1)
        self.assertIn("Neuf", errors[0])

    def test_listed_class_that_gets_tested_must_leave_the_list(self) -> None:
        errors = c.problems({"Ancien": "core/a.gd"}, {"Ancien"}, {"Ancien"})
        self.assertEqual(len(errors), 1)
        self.assertIn("retirer", errors[0])

    def test_listed_class_that_vanished_must_leave_the_list(self) -> None:
        self.assertEqual(len(c.problems({}, set(), {"Fantome"})), 1)

    def test_the_real_tree_passes(self) -> None:
        self.assertEqual(c.problems(c.core_classes(), c.tested_words(), c.exceptions()), [])


if __name__ == "__main__":
    unittest.main()
