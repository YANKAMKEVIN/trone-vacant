"""Preuve du duel 2D : silhouette propre, vraie portée, dégâts et film sans audio."""
import json
from pathlib import Path
import subprocess
import sys

OUT = Path('build/captures/duel_peint')
IDS = ['frapper_lance', 'percee', 'balayage']
POSES = ['frappe', 'percee', 'balayage_frappe']


def check(data, folder=OUT):
    rows = data['actions']
    assert len(rows) == 14
    for case in ['avant', 'apres', 'rapide', 'nuit']:
        own = [r for r in rows if r['cas'] == case and r['acteur'] == 'kame']
        assert [r['technique'] for r in own] == IDS
        assert len({r['corps_id'] for r in own}) == 1, 'les trois techniques doivent partager un corps'
        assert [r['contacts'][0]['pose'] for r in own] == (['frappe'] * 3 if case == 'avant' else POSES)
        if case != 'avant':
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
        contact = row['contacts'][0]
        assert contact['derive_m'] < .001 and contact['portee'], row
        assert row['debut_s'] < contact['t'] < row['fin_s']
        assert row['case_finale'] in [0, 6], 'retour avant le tour suivant'
        if data['rendu']:
            name = f"{row['cas']}_{row['technique']}" + ('_parade' if row['parade'] else '')
            for phase in ['elan', 'contact', 'rearme', 'garde']:
                assert (folder / f'{name}_{phase}.png').is_file(), (name, phase)
    if data['rendu']:
        from check_lance_originale import check_image
        assert len(data['images']) == 60
        for shot in data['images']:
            check_image(folder / (shot + '.png'))
        probe = json.loads(subprocess.check_output(['ffprobe', '-v', 'error', '-show_streams',
                           '-show_format', '-of', 'json', str(folder / 'duel.mp4')]))
        from check_duel_vivant import check_video
        check_video(probe, data['duree_s'])


if __name__ == '__main__':
    check(json.loads((OUT / 'duel.json').read_text()))
    print('Duel peint : 14 actions complètes vérifiées')
