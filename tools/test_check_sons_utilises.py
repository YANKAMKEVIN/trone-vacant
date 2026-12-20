"""Tests de tools/check_sons_utilises.py : tout son du catalogue est déclenché ou justifié."""
from __future__ import annotations

import os
import sys
import unittest
from unittest import mock

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import check_sons_utilises as c  # noqa: E402


class SonsUtilisesTest(unittest.TestCase):
    def test_le_catalogue_est_en_regle(self) -> None:
        self.assertEqual(c.check(), [])
        self.assertGreater(len(c.catalogue()), 100)

    def test_un_son_sans_declencheur_est_refuse(self) -> None:
        ids = dict(c.catalogue(), son_fantome="data/audio/audio.json:sons")
        with mock.patch.object(c, "catalogue", return_value=ids):
            errors = c.check()
        self.assertEqual(len(errors), 1)
        self.assertIn("son_fantome", errors[0])

    def test_une_exception_devenue_inutile_est_refusee(self) -> None:
        fake = {"plafond": 1, "sons": [{"id": "ui_valider", "raison": "x"}]}
        real = c.load
        with mock.patch.object(c, "load", side_effect=lambda r: fake if r.endswith("sons_non_declenches.json") else real(r)):
            errors = c.check()
        self.assertTrue(any("inutile" in e for e in errors))

    def test_la_liste_ne_peut_que_raccourcir(self) -> None:
        fake = {"plafond": 0, "sons": [{"id": "son_fantome", "raison": "x"}]}
        ids = dict(c.catalogue(), son_fantome="data/audio/audio.json:sons")
        real = c.load
        with mock.patch.object(c, "catalogue", return_value=ids), \
                mock.patch.object(c, "load", side_effect=lambda r: fake if r.endswith("sons_non_declenches.json") else real(r)):
            errors = c.check()
        self.assertTrue(any("plafond" in e for e in errors))


if __name__ == "__main__":
    unittest.main()
