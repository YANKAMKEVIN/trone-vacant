"""Contrat du duel enrichi : récupérations, attaques défendables et portée réelle."""
import json
from pathlib import Path
import subprocess

IDS=['frapper_lance','percee','balayage']
REACTIONS=dict(frapper_lance='impact_frapper',percee='impact_percee',balayage='impact_balayage')


def check(data,folder):
    rows=data['actions'];assert len(rows)==20
    assert len(data['cadres'])==4
    assert all(c['fond']==c['viewport_logique'] for c in data['cadres'])
    assert data['issues']['apres']=='victoire'
    expected_shots=set()
    for case in ['avant','apres','rapide','nuit']:
        own=[r for r in rows if r['cas']==case and r['acteur']=='kame']
        assert [r['technique'] for r in own]==IDS
        assert len({r['corps_id'] for r in own})==1
        enemy=[r for r in rows if r['cas']==case and r['acteur']!='kame']
        assert [r['technique'] for r in enemy]==['frapper_garde','taillade']
        assert all(r['parade']==(case in ['rapide','nuit']) for r in enemy)
        assert len({r['corps_id'] for r in enemy})==1
        expected_shots.add(case+'_menu')
    for row in rows:
        case=row['cas'];tech=row['technique'];hero=row['acteur']=='kame'
        expected_contacts=2 if tech=='taillade' else 1
        assert len(row['contacts'])==expected_contacts,row
        assert row['fin_s']>row['debut_s']
        assert row['vitesse']==(2 if case=='rapide' else 1)
        assert 'refus' not in row['consequences'],row
        assert 'parade' in row['consequences'] if row['parade'] else 'degats' in row['consequences'] and sum(row['degats'])>0
        # Kamé revient à la garde (0 ou 6) ; un garde peut finir lance levée (5 ou 11, champ « repos »).
        assert row['case_finale'] in ([0,6] if row['acteur']=='kame' else [0,6,5,11])
        assert row['pose_rearme']=='parade'
        name=f"{case}_{tech}"+('_parade' if row['parade'] else '')
        for phase in ['elan','contact','rearme','garde']:expected_shots.add(name+'_'+phase)
        for contact in row['contacts']:
            assert contact['pose_visible']==contact['pose']
            assert row['debut_s']<contact['t']<row['fin_s']
            if case!='avant' or hero:
                assert contact['derive_m']<.001 and contact['portee'],row
            else:
                # Ancienne annonce : recul de 35 cm, conservé uniquement dans le témoin.
                assert contact['derive_m']<=.351
        if hero:
            assert row['reaction']['pose']==REACTIONS[tech]
            fatal=case=='apres' and tech=='balayage'
            assert row['reaction_fin']==(REACTIONS[tech] if fatal else 'garde')
            recovery='reprise_'+('frapper' if tech=='frapper_lance' else tech)
            seen=[p['pose'] for p in row['receptions']]
            assert (recovery in seen)==(case!='avant' and not fatal),row
            if case!='avant' and not fatal:expected_shots.add(name+'_reception_retour')
            if fatal:assert row['pv_cible']==0 and 'tombe' in row['consequences']
            for phase in ['extension','retrait']:expected_shots.add(name+'_'+phase)
        else:
            seen=[p['pose'] for p in row['poses']]
            expected='taille_frappe' if case!='avant' and tech=='taillade' else 'frappe'
            if data.get('contacts_compacts') and (case!='avant' or data.get('reception_kame')):
                expected='taille_compacte' if tech=='taillade' else 'estoc_compact'
            assert all(c['pose']==expected for c in row['contacts'])
            assert ('taille_elan' in seen)==(case!='avant' and tech=='taillade')
            assert ('taille_descente' in seen)==(case!='avant' and tech=='taillade')
            if case!='avant' and tech=='taillade':expected_shots.add(name+'_extension')
            if expected_contacts==2:expected_shots.add(name+'_contact_2')
    expected_shots.add('apres_victoire')
    if data['rendu']:
        assert set(data['images'])==expected_shots,(expected_shots-set(data['images']),set(data['images'])-expected_shots)
        assert len(data['images'])==len(expected_shots),'captures dupliquées'
        from check_lance_originale import check_image
        for name in expected_shots:check_image(Path(folder)/(name+'.png'))
        probe=json.loads(subprocess.check_output(['ffprobe','-v','error','-show_streams',
            '-show_format','-of','json',str(Path(folder)/'duel.mp4')]))
        from check_duel_vivant import check_video
        check_video(probe,data['duree_s'])
