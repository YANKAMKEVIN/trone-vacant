"""Tests de tools/audit_son_2d.py : le son de chaque lieu 2D est complet (musique, pas, ambiance,
eaux), la liste des sons à générer est cohérente et les fondus restent homogènes."""
from __future__ import annotations

import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import audit_son_2d as a  # noqa: E402


class AuditSon2DTest(unittest.TestCase):
    def test_les_lieux_2d_sont_complets(self) -> None:
        errors, rows = a.audit()
        self.assertEqual(errors, [])
        self.assertGreater(len(rows), 80)

    def test_chapitres_12_a_14_sont_reconnus(self) -> None:
        _errors, rows = a.audit()
        found = {r["lieu"] for r in rows if 12 <= r["chapitre"] <= 14}
        for place in ("camp_aube", "chambre_scellee", "plaine_siege", "breche_sud", "porte_fleuve"):
            self.assertIn(place, found)

    def test_porte_du_fleuve_a_son_eau(self) -> None:
        errors, _rows = a.audit(["porte_fleuve"])
        self.assertEqual(errors, [])

    def test_liste_a_generer_et_transitions(self) -> None:
        self.assertEqual(a.check_pending(), [])
        self.assertEqual(a.check_transitions(), [])


if __name__ == "__main__":
    unittest.main()
