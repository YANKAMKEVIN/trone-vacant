import json
from pathlib import Path
import unittest
from check_conduit import check


class ConduitContractTest(unittest.TestCase):
    def setUp(self):
        path = Path(__file__).resolve().parents[2]/'tests/fixtures/capture/conduit.json'
        self.data = json.loads(path.read_text())

    def test_real_headless_cycle_passes(self):
        check(self.data, Path('/unused'))

    def test_silent_retarget_is_rejected(self):
        self.data['actions'][2]['cibles'] = ['alma']
        with self.assertRaises(AssertionError):
            check(self.data, Path('/unused'))

    def test_missing_purge_is_rejected(self):
        self.data['actions'].pop(3)
        with self.assertRaises(AssertionError):
            check(self.data, Path('/unused'))

    def test_drifting_contact_is_rejected(self):
        self.data['actions'][2]['contacts'][0]['derive_m'] = .2
        with self.assertRaises(AssertionError):
            check(self.data, Path('/unused'))

    def test_contact_above_the_head_is_rejected(self):
        self.data['actions'][0]['contacts'][0]['hauteur_valide'] = False
        with self.assertRaises(AssertionError):
            check(self.data, Path('/unused'))

    def test_damage_on_purge_is_rejected(self):
        self.data['actions'][3]['evenements'].append({'type': 'degats'})
        with self.assertRaises(AssertionError):
            check(self.data, Path('/unused'))


if __name__ == '__main__':
    unittest.main()
