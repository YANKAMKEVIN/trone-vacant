#!/usr/bin/env python3
"""Calibrer l'appui gauche de Ndèye depuis les sommets dans le repère Hand.

Usage : python3 tools/qa/calibrate_ndeye_support.py source-surface.json --pouce-deg 25
Sortie proposée uniquement : ne modifie ni le GLB ni les données du jeu. Les quatre doigts
étendus définissent le plan ; le pouce animé est contrôlé séparément par le test de peau.
"""
import argparse
import json
import math
from pathlib import Path


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def unit(a):
    length = math.sqrt(dot(a, a))
    return [x / length for x in a]


def calibrate(measure, thumb_degrees=0):
    if measure['rest_error_max'] >= .001 or measure['missing_bindings']:
        raise ValueError('Le repère de skinning doit être vérifié avant calibration')
    if not 0 <= thumb_degrees <= 45:
        raise ValueError('Ouverture du pouce attendue entre 0 et 45 degrés')
    vertices = [row for row in measure['whole_hand']['Left'] if 'Thumb' not in row['bone']]
    points = [row['point'] for row in vertices]
    names = [row['bone'] for row in vertices]
    palm = [i for i, name in enumerate(names) if name.endswith('LeftHand')]
    patches = [palm] + [[i for i, name in enumerate(names)
                        if name.endswith('LeftHand' + finger + '3')]
                       for finger in ('Index', 'Middle', 'Ring', 'Pinky')]
    if any(not patch for patch in patches):
        raise ValueError('Paume et extrémités des quatre doigts requises')
    best = None
    # Le plan des jointures de ce GLB est proche de XY ; recherche limitée à ±11 degrés.
    for ix in range(-10, 11):
        for iy in range(-10, 11):
            x, y = ix * .02, iy * .02
            normal = unit([x, y, -1.])
            projections = [dot(point, normal) for point in points]
            bottom = min(projections)
            gaps = [min(projections[i] for i in patch) - bottom for patch in patches]
            score = max(gaps) + .25 * gaps[0] + .002 * (x * x + y * y)
            if best is None or score < best[0]:
                best = (score, normal, gaps, projections, bottom)
    score, normal, gaps, projections, bottom = best
    patch = sorted(palm, key=projections.__getitem__)[:max(3, int(len(palm) * .1))]
    center = [sum(points[i][j] for i in patch) / len(patch) for j in range(3)]
    height = (dot(center, normal) - bottom + .004) * measure['world_scale']
    knuckles = measure['palm_frames']['Left']['knuckles']
    forward = [sum(point[i] for point in knuckles) / len(knuckles) for i in range(3)]
    forward = unit([forward[i] - normal[i] * dot(forward, normal) for i in range(3)])
    entry = {key: [round(x, 6) for x in vector] for key, vector in
             {'centre_m': center, 'normale': normal, 'doigts': forward}.items()}
    entry['pouce_releve_deg'] = thumb_degrees
    return {'paume': entry, 'hauteur_appui_m': round(height, 6),
            'ecarts_patches_m': gaps, 'score': score, 'sommets_ajustement': len(vertices),
            'validation': 'test de toute la peau, pouce inclus ; captures et relevé obligatoires'}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('source', type=Path)
    parser.add_argument('--pouce-deg', type=float, default=0)
    args = parser.parse_args()
    source = json.loads(args.source.read_text())
    print(json.dumps(calibrate(source['mesure'], args.pouce_deg), ensure_ascii=False, indent=2))


if __name__ == '__main__':
    main()
