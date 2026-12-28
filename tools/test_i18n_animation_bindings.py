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


if __name__ == "__main__":
    unittest.main()
