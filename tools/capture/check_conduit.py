"""Le cycle capturé doit correspondre aux vraies décisions et aux contacts peints."""
import json
from pathlib import Path
import subprocess


def check(data, folder):
    rows = data['actions']
    assert [r['technique'] for r in rows] == ['conduit_pointe', 'conduit_charge',
        'conduit_frappe', 'conduit_purge', 'conduit_pointe', 'conduit_charge', 'conduit_purge']
    assert rows[2]['cibles'] == ['kame']
    assert rows[1]['phase_apres'] == rows[5]['phase_apres'] == 'charge'
    assert rows[2]['phase_apres'] == 'purge'
    assert rows[3]['phase_apres'] == 'pointe'
    assert data['interruption']
    for row in rows:
        assert all(e['type'] != 'refus' for e in row['evenements'])
        assert row['contacts']
        if row['technique'] in ['conduit_pointe', 'conduit_frappe']:
            expected = 'pointe_seche' if row['technique'] == 'conduit_pointe' else 'pression_frappe'
            assert all(c['pose'] == expected and c['derive_m'] < .001 and c['portee'] and c['hauteur_valide'] for c in row['contacts'])
        if row['technique'] in ['conduit_charge', 'conduit_purge']:
            assert not any(e['type'] == 'degats' for e in row['evenements'])
    assert len(set(data['images'])) == len(data['images'])
    if data['rendu']:
        from check_lance_originale import check_image
        for name in data['images']:
            check_image(folder/(name+'.png'))
        probe = json.loads(subprocess.check_output(['ffprobe', '-v', 'error', '-show_streams',
            '-of', 'json', str(folder/'conduit.mp4')]))
        assert [s['codec_type'] for s in probe['streams']] == ['video']


if __name__ == '__main__':
    folder = Path('build/captures/conduit')
    check(json.loads((folder/'conduit.json').read_text()), folder)
    print('Cycle et contacts du Porte-conduit vérifiés')
