"""Comparatif isolé de la réception de Kamé : phases réelles, appuis et interruptions."""
import json,subprocess
from pathlib import Path

CASES=['avant','apres','rapide','nuit','parade']
TECHNIQUES=['frapper_lance','percee','balayage']
PHASES=['reception_absorbe','reception_reprise','reception_rassemble']


def check(data,folder):
    rows=data['actions'];assert len(rows)==25
    assert len(data['cadres'])==5
    assert all(c['fond']==c['viewport_logique'] for c in data['cadres'])
    assert data['issues']['apres']=='victoire'
    expected_shots={c+'_menu' for c in CASES}|{'apres_victoire'}
    for case in CASES:
        own=[r for r in rows if r['cas']==case and r['acteur']=='kame']
        enemy=[r for r in rows if r['cas']==case and r['acteur']!='kame']
        assert [r['technique'] for r in own]==TECHNIQUES
        assert [r['technique'] for r in enemy]==['frapper_garde','taillade']
        assert len({r['corps_id'] for r in own})==len({r['corps_id'] for r in enemy})==1
        assert [r['contacts'][0]['pose'] for r in own]==['frappe','percee','balayage_frappe']
        assert own[1]['contacts'][0]['hauteur_m']>own[2]['contacts'][0]['hauteur_m']+.5
    for row in rows:
        case=row['cas'];hero=row['acteur']=='kame';tech=row['technique']
        beats=2 if tech=='taillade' else 1
        assert len(row['contacts'])==beats
        assert row['fin_s']>row['debut_s']
        assert row['vitesse']==(2 if case in ['rapide','parade'] else 1)
        assert row['parade']==(case=='parade' and not hero)
        assert 'refus' not in row['consequences'],row
        assert ('parade' in row['consequences']) if row['parade'] else ('degats' in row['consequences'] and sum(row['degats'])>0)
        # Kamé revient à la garde (0 ou 6) ; un garde peut finir lance levée (5 ou 11, champ « repos »).
        assert row['case_finale'] in ([0,6] if hero else [0,6,5,11]) and row['pose_rearme']=='parade'
        name=f"{case}_{tech}"+('_parade' if row['parade'] else '')
        expected_shots.update(name+'_'+p for p in ['elan','contact','rearme','garde'])
        for hit in row['contacts']:
            assert hit['derive_m']<.001 and hit['portee'],row
            assert hit['pose_visible']==hit['pose']
            assert row['debut_s']<hit['t']<row['fin_s']
        if hero:
            fatal=case=='apres' and tech=='balayage'
            reaction=dict(frapper_lance='impact_frapper',percee='impact_percee',balayage='impact_balayage')[tech]
            assert row['reaction']['pose']==reaction
            assert row['reaction_fin']==(reaction if fatal else 'garde')
            if fatal:assert row['pv_cible']==0 and 'tombe' in row['consequences']
            for phase in ['extension','retrait']:expected_shots.add(name+'_'+phase)
            if not fatal:expected_shots.add(name+'_reception_retour')
        else:
            seen=[p['pose'] for p in row['poses']]
            if data.get('contacts_bas'):
                assert all(c['hauteur_valide'] for c in row['contacts'])
            pose='taille_frappe' if tech=='taillade' else 'frappe'
            if data.get('contacts_compacts') and (case!='avant' or data.get('reception_kame')):
                pose='taille_compacte' if tech=='taillade' else 'estoc_compact'
            assert all(hit['pose']==pose for hit in row['contacts'])
            if tech=='taillade':
                assert 'taille_elan' in seen and 'taille_descente' in seen
                expected_shots.update([name+'_extension',name+'_contact_2'])
            contact_pose='parade' if row['parade'] else 'touche' if case=='avant' else 'reception_absorbe'
            assert len(row['contacts_reception'])==beats
            assert all(p['pose']==contact_pose for p in row['contacts_reception']),row
            received=[p['pose'] for p in row['receptions'] if p['pose'] in PHASES]
            wanted=PHASES*beats if case!='avant' and not row['parade'] else []
            assert received==wanted,row
            photos={name+'_'+phase+'_'+str(k+1) for k in range(beats) for phase in PHASES} if wanted else set()
            assert set(row['photos_reception'])==photos
            expected_shots.update(photos)
            home=row['receptions'][0]['racine']
            for p in row['receptions']+row['contacts_reception']:
                assert max(abs(a-b) for a,b in zip(p['racine'],home))<.001,'Kamé glisse pendant sa réception'
            assert row['reaction_fin'] in (['garde','parade'] if row['parade'] else ['garde'])
    if data['rendu']:
        assert len(data['images'])==len(expected_shots) and set(data['images'])==expected_shots
        from check_lance_originale import check_image
        for name in expected_shots:check_image(Path(folder)/(name+'.png'))
        probe=json.loads(subprocess.check_output(['ffprobe','-v','error','-show_streams','-show_format','-of','json',str(Path(folder)/'duel.mp4')]))
        from check_duel_vivant import check_video
        check_video(probe,data['duree_s'])
