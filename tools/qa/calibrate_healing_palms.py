#!/usr/bin/env python3
"""Proposer les repères de soin depuis la peau au repos du corps jouable de Sika.

Sortie seulement : aucun GLB ou réglage du jeu n'est modifié. Les contacts sur le vêtement,
la portée, le pouce animé et les captures doivent ensuite être contrôlés dans Godot.
"""
import argparse
import json
from pathlib import Path

from calibrate_ndeye_support import calibrate, unit


def proposal(source):
    measure = source['mesure']
    palms = {}
    for side in ('Left', 'Right'):
        local = dict(measure)
        local['whole_hand'] = {'Left': [
            {'bone': row['bone'].replace('Right', 'Left'), 'point': row['point']}
            for row in measure['whole_hand'][side]]}
        local['palm_frames'] = {'Left': measure['palm_frames'][side]}
        palms[side] = calibrate(local)['paume']
        palms[side]['contacts_surface_seulement'] = True
    thumb = source['pouce_repos']['Right']
    lever = [b - a for a, b in zip(thumb['1'], thumb['3'])]
    normal = palms['Right']['normale']
    axis = unit([lever[1]*normal[2]-lever[2]*normal[1],
                 lever[2]*normal[0]-lever[0]*normal[2],
                 lever[0]*normal[1]-lever[1]*normal[0]])
    palms['Right'].update({'axe_pouce_m': [round(x, 6) for x in axis],
                           'pouce_releve_deg': 35, 'pouce_au_repos': True})
    return {'modele': source['modele'], 'paumes': palms,
            'validation': 'vraies peaux, pouce inclus ; portée, autres prises et revue native'}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('source', type=Path)
    args = parser.parse_args()
    print(json.dumps(proposal(json.loads(args.source.read_text())), ensure_ascii=False,
                     indent=2))


if __name__ == '__main__':
    main()
