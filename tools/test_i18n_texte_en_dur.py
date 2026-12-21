"""Contrôle des textes en dur de tools/i18n.py (libellés d'écran qui resteraient en français en anglais)."""
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import i18n  # noqa: E402


def trouver(code: str) -> list[str]:
    with tempfile.TemporaryDirectory() as d:
        chemin = os.path.join(d, "ecran.gd")
        with open(chemin, "w", encoding="utf-8") as f:
            f.write(code)
        i18n.ROOT, ancien = d, i18n.ROOT
        try:
            return i18n.hardcoded([chemin])
        finally:
            i18n.ROOT = ancien


class TexteEnDur(unittest.TestCase):
    def test_bouton_en_dur_refuse(self):
        self.assertTrue(trouver('var b := UiStyle.button("Historique")\n'))

    def test_etiquette_en_dur_refusee(self):
        self.assertTrue(trouver('x = UiStyle.label("Sous-titres", "texte")\n'))

    def test_texte_assigne_en_dur_refuse(self):
        self.assertTrue(trouver('label.text = "Passer"\n'))

    def test_i18n_litteral_accepte(self):
        self.assertEqual(trouver('var b := UiStyle.button(I18n.t("Historique"))\nlabel.text = I18n.t("Passer")\n'), [])

    def test_bouton_vide_ou_technique_accepte(self):
        self.assertEqual(trouver('var l := UiStyle.label("", "titre")\nx.text = "%s" % y\n'), [])

    def test_i18n_dynamique_refuse(self):
        self.assertTrue(trouver('var b := UiStyle.button(I18n.t(text))\n'))

    def test_i18n_dynamique_de_donnee_accepte(self):
        self.assertEqual(trouver('x = I18n.t(PauseRules.text("titre"))\n'), [])

    def test_le_jeu_est_propre(self):
        self.assertEqual(i18n.hardcoded(), [])


if __name__ == "__main__":
    unittest.main()
