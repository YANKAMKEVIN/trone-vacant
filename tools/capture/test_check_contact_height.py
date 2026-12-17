import json
from pathlib import Path
import unittest
from check_kame_reception import check


class ContactHeightContractTest(unittest.TestCase):
    def setUp(self):
        path = Path(__file__).resolve().parents[2]/'tests/fixtures/capture/duel_contacts_bas.json'
        self.data = json.loads(path.read_text())

    def test_real_control_has_all_contacts_at_body_height(self):
        self.assertTrue(self.data['contacts_bas'])
        check(self.data, Path('/unused'))

    def test_an_above_head_guard_contact_is_rejected(self):
        row = next(r for r in self.data['actions'] if r['acteur'] != 'kame')
        row['contacts'][0]['hauteur_valide'] = False
        with self.assertRaises(AssertionError):
            check(self.data, Path('/unused'))


if __name__ == '__main__':
    unittest.main()
