import copy
import unittest
from check_duel_peint import check, IDS, POSES


def fixture():
    rows = []
    for case in ['avant', 'apres', 'rapide', 'nuit']:
        for i, tech in enumerate(IDS):
            rows.append(dict(cas=case, acteur='kame', technique=tech, corps_id=1,
                debut_s=0, fin_s=1, vitesse=2 if case == 'rapide' else 1,
                contacts=[dict(pose='frappe' if case == 'avant' else POSES[i],
                               derive_m=0, portee=True, hauteur_m=[.8,1,.1][i], t=.6)],
                consequences=['degats'], degats=[10], parade=False, case_finale=0))
    for parry in [False, True]:
        rows.append(dict(cas='apres', acteur='garde_essomba#1', technique='frapper_garde',
            corps_id=2, debut_s=0, fin_s=1, vitesse=1, contacts=[dict(pose='frappe',
            derive_m=0, portee=True, hauteur_m=.8,t=.6)], consequences=['parade'] if parry
            else ['degats'], degats=[] if parry else [10], parade=parry, case_finale=6))
    for row in rows:
        row['contacts'][0]['pose_visible'] = row['contacts'][0]['pose']
        row['pose_rearme'] = 'parade'
    rows[5]['consequences'].append('tombe')
    rows[5]['pv_cible'] = 0
    return dict(actions=rows, rendu=False, issues={'apres':'victoire'}, cadres=[dict(fond=[1920,1080],viewport_logique=[1920,1080])] * 4)


class ProofTest(unittest.TestCase):
    def test_complete_real_actions_and_block_are_accepted(self):
        check(fixture())

    def test_rejects_repeated_silhouette_short_reach_refusal_and_early_return(self):
        data = fixture()
        for key, value in [('contacts', [dict(pose='frappe',derive_m=0,portee=True,hauteur_m=1,t=.6)]),
                           ('contacts', [dict(pose='percee',derive_m=0,portee=False,hauteur_m=1,t=.6)]),
                           ('corps_id', 3), ('consequences', ['refus']), ('case_finale', 6+2)]:
            changed = copy.deepcopy(data)
            changed['actions'][4][key] = value
            with self.assertRaises(AssertionError):
                check(changed)

    def test_rejects_a_background_sized_in_physical_instead_of_logical_pixels(self):
        data = fixture()
        data['cadres'] = [dict(fond=[1280,720],viewport_logique=[1920,1080])] * 4
        with self.assertRaises(AssertionError):
            check(data)

    def test_rejects_a_sweep_already_rearming_at_the_real_contact(self):
        data = fixture()
        data['actions'][11]['contacts'][0]['pose_visible'] = 'balayage_elan'
        with self.assertRaises(AssertionError):
            check(data)

    def test_intermediate_comparison_preserves_attack_identity_in_the_control(self):
        data = fixture()
        data['comparaison_intermediaires'] = True
        for row in data['actions']:
            if row['acteur'] != 'kame':
                continue
            prefix = 'frapper' if row['technique'] == 'frapper_lance' else row['technique']
            index = IDS.index(row['technique'])
            row['contacts'][0].update(pose=POSES[index],pose_visible=POSES[index])
            row['poses'] = [{'pose': POSES[index]}]
            if row['cas'] != 'avant':
                row['poses'] = [{'pose':prefix+'_extension'}, {'pose':POSES[index]},
                                {'pose':prefix+'_retour'}]
            if prefix == 'balayage':
                row['pose_rearme'] = 'parade'
        check(data)
        data['actions'][4]['poses'] = [{'pose':'percee'}]
        with self.assertRaises(AssertionError):
            check(data)

    def test_guard_reaction_comparison_rejects_repeated_or_unfinished_reactions(self):
        data = fixture()
        data.update(comparaison_intermediaires=True,comparaison_reactions=True)
        mapping=dict(frapper_lance='impact_frapper',percee='impact_percee',balayage='impact_balayage')
        for row in data['actions']:
            if row['acteur'] != 'kame':
                continue
            prefix='frapper' if row['technique']=='frapper_lance' else row['technique']
            pose=POSES[IDS.index(row['technique'])]
            row['contacts'][0].update(pose=pose,pose_visible=pose)
            row['poses']=[dict(pose=prefix+'_extension'),dict(pose=pose),dict(pose=prefix+'_retour')]
            row['reaction']=dict(pose='touche' if row['cas']=='avant' else mapping[row['technique']])
            row['reaction_fin']='impact_balayage' if row['cas']=='apres' and row['technique']=='balayage' else 'garde'
        check(data)
        changed=copy.deepcopy(data)
        changed['actions'][4]['reaction']['pose']='impact_frapper'
        with self.assertRaises(AssertionError):
            check(changed)
        changed=copy.deepcopy(data)
        changed['actions'][5]['reaction_fin']='garde'
        with self.assertRaises(AssertionError):
            check(changed)


if __name__ == '__main__':
    unittest.main()
