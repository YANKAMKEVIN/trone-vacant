#!/usr/bin/env python3
"""Assemble les poses intermédiaires par technique, sans toucher aux dessins validés."""
import json
from pathlib import Path
from PIL import Image, ImageOps, ImageDraw
from garde_lance_2d import prepare

ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / 'art/deux_d/kame_lance_duel/intermediaires'


def assemble(spec):
    w, h = spec['cellule']
    sheets, landmarks = {}, {}
    for technique in spec['techniques']:
        poses = technique['poses']
        atlas = Image.new('RGBA', (w * len(poses), h * 2))
        for i, pose in enumerate(poses):
            source = Image.open(ART / 'sources' / (pose['pose'] + '.png'))
            frame, (x, y, sx, sy) = prepare(source, pose['scale'], (w,h), spec['sol'],
                                          spec['seuil_bruit_alpha'])
            atlas.paste(frame, (i*w,0))
            atlas.paste(ImageOps.mirror(frame), (i*w,h))
            landmarks[pose['pose']] = {k: [round(x+v[0]*sx,3), round(y+v[1]*sy,3)]
                                      for k,v in pose.items() if k in ['appui','main','pointe']}
        sheets[technique['id']] = atlas
    return sheets, landmarks


def main():
    spec = json.loads((ART / 'calibrage.json').read_text())
    sheets, landmarks = assemble(spec)
    declarations = []
    for technique in spec['techniques']:
        name = technique['id']
        path = 'res://assets/deux_d/figures/kame_lance_' + name + '_intermediaires.webp'
        sheets[name].save(ROOT / path.removeprefix('res://'), lossless=True, exact=True)
        declarations.append(dict(planche=path,colonnes=len(technique['poses']),lignes=1,
                                 gestes={p['pose']:i for i,p in enumerate(technique['poses'])}))
    figures_path = ROOT / 'data/deux_d/figures.json'
    text = figures_path.read_text()
    entry = json.loads(text)['figures']['kame']['combat']['lance']
    owned = {d['planche'] for d in declarations}
    entry['poses_intermediaires'] = declarations + [d for d in entry.get('poses_intermediaires', [])
                                                  if d['planche'] not in owned]
    start = text.index('"planche": "res://assets/deux_d/figures/kame_lance.webp"')
    end = text.index('"part_corps"',start)
    prefix = ''.join(json.dumps(k)+': '+json.dumps(v,ensure_ascii=False)+',\n          '
                     for k,v in entry.items() if k != 'part_corps')
    figures_path.write_text(text[:start] + prefix + text[end:])
    path = ROOT / 'data/deux_d/lance_reference.json'
    ref = json.loads(path.read_text())
    for pose, points in landmarks.items():
        ref['porteurs']['kame']['appuis'][pose] = points['appui']
        ref['porteurs']['kame']['reperes'][pose] = {k:v for k,v in points.items() if k != 'appui'}
    path.write_text(json.dumps(ref,ensure_ascii=False,indent=2)+'\n')
    board = Image.new('RGB',(1156,3*460),'#252c35')
    draw = ImageDraw.Draw(board)
    for row, technique in enumerate(spec['techniques']):
        image = sheets[technique['id']].crop((0,0,1156,420))
        board.paste(image,(0,row*460),image)
        for i,pose in enumerate(technique['poses']):
            draw.text((i*578+10,row*460+428),pose['pose'],fill='white')
    board.save(ART/'planche.jpg',quality=92)
    print('Planches intermédiaires :',len(sheets),'poses :',len(landmarks))


if __name__ == '__main__':
    main()
