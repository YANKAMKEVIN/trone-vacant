#!/usr/bin/env python3
"""Planches du pilote, poses et appuis relevés ; aucun repeint procédural."""
import json
from pathlib import Path
from PIL import Image, ImageOps
from garde_lance_2d import prepare, point

ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / 'art/deux_d/porte_conduit'


def assemble(spec):
    atlases, landmarks = {}, {}
    for sheet in spec['planches']:
        w, h = sheet['cellule']
        cols, lines = sheet['colonnes'], sheet['lignes']
        atlas = Image.new('RGBA', (w*cols, h*lines*2))
        for i, pose in enumerate(sheet['poses']):
            image = Image.open(ART/'sources'/(pose['source']+'.png'))
            frame, transform = prepare(image, pose['scale'], (w, h), 500, 30)
            x, y = (i % cols)*w, (i // cols)*h
            atlas.paste(ImageOps.mirror(frame), (x, y))
            atlas.paste(frame, (x, y+h*lines))
            landmarks[pose['pose']] = {k: point(v, transform, w) for k, v in pose.items()
                if k in ['appui', 'main', 'pointe']}
        atlases[sheet['id']] = atlas
    return atlases, landmarks


def main():
    spec = json.loads((ART/'calibrage.json').read_text())
    sheets, points = assemble(spec)
    declarations = []
    for sheet in spec['planches']:
        path = 'res://assets/deux_d/figures/porte_conduit_'+sheet['id']+'.webp'
        sheets[sheet['id']].save(ROOT/path.removeprefix('res://'), lossless=True, exact=True)
        declarations.append(dict(planche=path, colonnes=sheet['colonnes'], lignes=sheet['lignes'],
            gestes={p['pose']: i for i, p in enumerate(sheet['poses'])}))
    base, extra = declarations
    base['part_corps'] = spec['corps_px']/512
    base['poses_intermediaires'] = [extra]
    path = ROOT/'data/deux_d/figures.json'
    text = path.read_text()
    entry = dict(planche=base['planche'], hauteur_m=1.75, colonnes=3, combat={'*': base})
    marker = '  "figures": {'
    if '"porte_conduit":' in text:
        import re
        text = re.sub(r'^    "porte_conduit": .*\n', '', text, flags=re.M)
    text = text.replace(marker, marker+'\n    "porte_conduit": '+json.dumps(entry, ensure_ascii=False)+',', 1)
    path.write_text(text)
    path = ROOT/'data/deux_d/lance_reference.json'
    data = json.loads(path.read_text())
    data['porteurs']['porte_conduit'] = dict(planche=base['planche'],
        appuis={p:v['appui'] for p,v in points.items()},
        main=points['pointe_seche']['main'], pointe=points['pointe_seche']['pointe'],
        cible=spec['cible'], bloc=spec['bloc'],
        reperes={p:{k:v for k,v in values.items() if k!='appui'} for p,values in points.items()})
    data['porteurs']['porte_conduit']['appuis']['frappe'] = points['pointe_seche']['appui']
    data['attaques_conduit'] = spec['attaques']
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2)+'\n')


if __name__ == '__main__':
    main()
