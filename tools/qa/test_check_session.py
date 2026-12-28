"""Une étape intermédiaire ou une suite inachevée ne valide jamais le film de campagne."""
import json
from pathlib import Path
import tempfile
import unittest

import check_session


class SessionCheckTest(unittest.TestCase):
    def check(self, log="", **changes):
        report = {'bot': {'ok': True, 'cinematiques': []}, 'vitesse': 1, 'vitesse_combat': 1,
                  'pause_photo': False, 'essai_humain': False, 'controle_headless': False,
                  'reperes': [{}] * 21, 'terminee': True, 'suite_restante': []}
        report.update(changes)
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder)
            (path / 'session.json').write_text(json.dumps(report))
            (path / 'film.log').write_text(log)
            check_session.check(path)

    def test_intermediate_success_does_not_validate_whole_campaign(self):
        with self.assertRaisesRegex(AssertionError, 'intermédiaire'):
            self.check(terminee=False)

    def test_remaining_chapter_or_failed_previous_phase_is_rejected(self):
        with self.assertRaisesRegex(AssertionError, 'encore'):
            self.check(suite_restante=['chapitre3_region'])
        with self.assertRaisesRegex(AssertionError, 'antérieure'):
            self.check(phases_precedentes=[{'bot': {'ok': False}}])

    def test_a_missing_story_fight_rejects_a_completed_session(self):
        with self.assertRaises(AssertionError):
            self.check(log='WARNING: Combat « kouassi » introuvable dans ce lieu : la scène reprend.')

    def test_headless_control_cannot_validate_native_film(self):
        with self.assertRaisesRegex(AssertionError, 'sans rendu'):
            self.check(controle_headless=True)


if __name__ == '__main__':
    unittest.main()
