"""Les noms d’os restent des identifiants dans un lien, mais pas dans un texte affiché."""
import json
from pathlib import Path
import unittest
import i18n


class AnimationBindingTranslations(unittest.TestCase):
    def setUp(self):
        self.rules = i18n.Rules(i18n.rules())

    def test_real_twins_hand_bindings_are_not_translation_entries(self):
        source = Path(i18n.DATA) / "recit/interpretation_3d.json"
        bond = json.loads(source.read_text())["scenes"]["porte_lumiere"]["objets"]["lien"]
        texts = []
        i18n.walk(bond, "", self.rules, texts, [])
        self.assertNotIn("LeftHand", texts)
        self.assertNotIn("RightHand", texts)

    def test_exclusion_depends_on_the_binding_field_not_the_word(self):
        texts = []
        i18n.walk({"main_premier": "LeftHand", "main_second": "RightHand", "texte": "LeftHand"},
                  "", self.rules, texts, [])
        self.assertEqual(texts, ["LeftHand"])

    def test_cloth_markers_are_technical_but_visible_text_is_translated(self):
        texts = []
        i18n.walk({"repere_tissu": "PriseReception", "repere_objet": "Prise",
                   "texte": "PriseReception"}, "", self.rules, texts, [])
        self.assertEqual(texts, ["PriseReception"])

    def test_cloth_shape_identifiers_are_excluded_only_in_the_technical_file(self):
        self.assertTrue(self.rules.file_excluded("personnages/tissu_soin_sika.json"))
        self.assertTrue(self.rules.file_excluded("personnages/tissu_chale_ngono.json"))
        self.assertFalse(self.rules.file_excluded("recit/scenes/ch10_03_tamo.json"))
        texts = []
        i18n.walk({"texte": "RobeTamo_"}, "", self.rules, texts, [])
        self.assertEqual(texts, ["RobeTamo_"])


if __name__ == "__main__":
    unittest.main()
