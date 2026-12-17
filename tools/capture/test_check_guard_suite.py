import copy
import json
import unittest
from pathlib import Path
from check_guard_suite import check


class GuardSuiteContractTest(unittest.TestCase):
    def setUp(self):
        self.data=json.loads((Path(__file__).resolve().parents[2]/'tests/fixtures/capture/duel_garde_suite.json').read_text())

    def test_complete_real_control_manifest_passes(self):
        check(self.data,Path('/unused'))

    def test_refused_attack_is_rejected(self):
        self.data['actions'][1]['consequences']=['refus']
        with self.assertRaises(AssertionError):check(self.data,Path('/unused'))

    def test_missing_second_heavy_contact_is_rejected(self):
        row=next(r for r in self.data['actions'] if r['cas']=='apres' and r['technique']=='taillade')
        row['contacts'].pop()
        with self.assertRaises(AssertionError):check(self.data,Path('/unused'))

    def test_missing_descent_is_rejected(self):
        row=next(r for r in self.data['actions'] if r['cas']=='apres' and r['technique']=='taillade')
        row['poses']=[p for p in row['poses'] if p['pose']!='taille_descente']
        with self.assertRaises(AssertionError):check(self.data,Path('/unused'))

    def test_missing_drawn_recovery_is_rejected(self):
        row=next(r for r in self.data['actions'] if r['cas']=='rapide' and r['technique']=='percee')
        row['receptions']=[p for p in row['receptions'] if not p['pose'].startswith('reprise_')]
        with self.assertRaises(AssertionError):check(self.data,Path('/unused'))

    def test_sliding_foot_or_reused_thrust_is_rejected(self):
        row=next(r for r in self.data['actions'] if r['cas']=='nuit' and r['technique']=='taillade')
        original=copy.deepcopy(self.data)
        row['contacts'][0]['derive_m']=.35
        with self.assertRaises(AssertionError):check(self.data,Path('/unused'))
        self.data=original
        row=next(r for r in self.data['actions'] if r['cas']=='nuit' and r['technique']=='taillade')
        row['contacts'][0]['pose']=row['contacts'][0]['pose_visible']='frappe'
        with self.assertRaises(AssertionError):check(self.data,Path('/unused'))


if __name__=='__main__':unittest.main()
