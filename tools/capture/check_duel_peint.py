"""Preuve du duel 2D : silhouette propre, vraie portée, dégâts et film sans audio."""
import json
from pathlib import Path
import subprocess
import sys

OUT = Path('build/captures/duel_peint')
IDS = ['frapper_lance', 'percee', 'balayage']
POSES = ['frappe', 'percee', 'balayage_frappe']


def check(data, folder=OUT):
    if data.get("reception_kame", False):
        from check_kame_reception import check as check_reception
        return check_reception(data, folder)
    if data.get("suite_garde", False):
        from check_guard_suite import check as check_suite
        return check_suite(data, folder)
    rows = data['actions']
    intermediate = data.get("comparaison_intermediaires", False)
    reactions = data.get("comparaison_reactions", False)
    assert len(rows) == 14
    assert len(data['cadres']) == 4
    assert all(c['fond'] == c['viewport_logique'] for c in data['cadres']), 'le fond doit remplir le viewport logique'
    assert data['issues']['apres'] == 'victoire'
    final = [r for r in rows if r['cas'] == 'apres' and r['technique'] == 'balayage'][0]
    assert 'tombe' in final['consequences'] and final['pv_cible'] == 0
    for case in ['avant', 'apres', 'rapide', 'nuit']:
        own = [r for r in rows if r['cas'] == case and r['acteur'] == 'kame']
        assert [r['technique'] for r in own] == IDS
        assert len({r['corps_id'] for r in own}) == 1, 'les trois techniques doivent partager un corps'
        assert [r['contacts'][0]['pose'] for r in own] == (['frappe'] * 3 if case == 'avant' and not intermediate else POSES)
        if case != 'avant' or intermediate:
            assert own[1]['contacts'][0]['hauteur_m'] > own[2]['contacts'][0]['hauteur_m'] + .5
        for row in own:
            assert row['vitesse'] == (2 if case == 'rapide' else 1)
    for row in rows:
        assert row['fin_s'] > row['debut_s']
        assert len(row['contacts']) == 1
        assert 'refus' not in row['consequences'], row
        if row['parade']:
            assert 'parade' in row['consequences']
        else:
            assert 'degats' in row['consequences'] and sum(row['degats']) > 0
        if intermediate and row['acteur'] == 'kame':
            prefix = 'frapper' if row['technique'] == 'frapper_lance' else row['technique']
            seen = [p['pose'] for p in row['poses']]
            for phase in ['extension','retour']:
                assert (prefix+'_'+phase in seen) == (row['cas'] != 'avant' or reactions), row
            if (row['cas'] != 'avant' or reactions) and data['rendu']:
                for phase in ['extension','retrait']:
                    assert (folder / f"{row['cas']}_{row['technique']}_{phase}.png").is_file()
        if reactions and row['acteur'] == 'kame':
            expected = 'touche' if row['cas'] == 'avant' else dict(
                frapper_lance='impact_frapper',percee='impact_percee',balayage='impact_balayage')[row['technique']]
            assert row['reaction']['pose'] == expected, row
            fatal = row['cas'] == 'apres' and row['technique'] == 'balayage'
            assert row['reaction_fin'] == (expected if fatal else 'garde'), row
        contact = row['contacts'][0]
        assert contact['derive_m'] < .001 and contact['portee'], row
        assert contact['pose_visible'] == contact['pose'], 'la pose réelle au contact doit correspondre à la technique'
        assert row['debut_s'] < contact['t'] < row['fin_s']
        # Kamé revient à la garde (0 ou 6) ; un garde peut finir lance levée (5 ou 11, champ « repos »).
        repos = [0, 6] if row['acteur'] == 'kame' else [0, 6, 5, 11]
        assert row['case_finale'] in repos, 'retour avant le tour suivant'
        expected = "parade"
        assert row['pose_rearme'] == expected, 'la capture doit montrer le vrai réarmement'
        if data['rendu']:
            name = f"{row['cas']}_{row['technique']}" + ('_parade' if row['parade'] else '')
            for phase in ['elan', 'contact', 'rearme', 'garde']:
                assert (folder / f'{name}_{phase}.png').is_file(), (name, phase)
    if data['rendu']:
        from check_lance_originale import check_image
        assert len(data['images']) == (85 if reactions else 79 if intermediate else 61)
        assert (folder / 'apres_victoire.png').is_file()
        for shot in data['images']:
            check_image(folder / (shot + '.png'))
        probe = json.loads(subprocess.check_output(['ffprobe', '-v', 'error', '-show_streams',
                           '-show_format', '-of', 'json', str(folder / 'duel.mp4')]))
        from check_duel_vivant import check_video
        check_video(probe, data['duree_s'])


if __name__ == '__main__':
    data = json.loads((OUT / 'duel.json').read_text())
    check(data)
    print(f"Duel peint : {len(data['actions'])} actions complètes vérifiées")
