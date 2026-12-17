import json,unittest
from pathlib import Path
from check_kame_reception import check


class KameReceptionContractTest(unittest.TestCase):
    def setUp(self):
        self.data=json.loads((Path(__file__).resolve().parents[2]/'tests/fixtures/capture/kame_reception.json').read_text())

    def _attack(self,case='apres'):
        return next(r for r in self.data['actions'] if r['cas']==case and r['technique']=='taillade')

    def test_real_control_manifest_passes(self):
        check(self.data,Path('/unused'))

    def test_old_airborne_pose_after_the_change_is_rejected(self):
        self._attack()['contacts_reception'][0]['pose']='touche'
        with self.assertRaises(AssertionError):check(self.data,Path('/unused'))

    def test_missing_settling_phase_of_the_second_hit_is_rejected(self):
        row=self._attack('rapide')
        i=max(i for i,p in enumerate(row['receptions']) if p['pose']=='reception_rassemble')
        row['receptions'].pop(i)
        with self.assertRaises(AssertionError):check(self.data,Path('/unused'))

    def test_a_sliding_root_is_rejected(self):
        self._attack()['contacts_reception'][0]['racine'][0]+=.08
        with self.assertRaises(AssertionError):check(self.data,Path('/unused'))

    def test_parry_must_not_show_a_hurt_pose(self):
        self._attack('parade')['contacts_reception'][0]['pose']='reception_absorbe'
        with self.assertRaises(AssertionError):check(self.data,Path('/unused'))

    def test_witness_must_keep_the_same_guard_attack(self):
        self._attack('avant')['contacts'][0]['pose']='frappe'
        with self.assertRaises(AssertionError):check(self.data,Path('/unused'))


if __name__=='__main__':unittest.main()
