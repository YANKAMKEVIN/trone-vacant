#!/usr/bin/env python3
"""Ajoute trois poses, sans rééchantillonner les six peintures historiques (Pillow)."""
import json
from pathlib import Path
from PIL import Image, ImageOps
from garde_lance_2d import prepare

ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / 'art/deux_d/kame_lance_duel'
SHEET = 'res://assets/deux_d/figures/kame_lance_duel.webp'


def assemble():
    spec = json.loads((ART / 'calibrage.json').read_text())
    w, h = spec['cellule']
    old = Image.open(ROOT / 'assets/deux_d/figures/kame_lance.webp').convert('RGBA')
    assert old.size == (w * 3, h * 4)
    atlas = Image.new('RGBA', (w * 3, h * 6))
    atlas.paste(old.crop((0, 0, w * 3, h * 2)), (0, 0))
    atlas.paste(old.crop((0, h * 2, w * 3, h * 4)), (0, h * 3))
    landmarks = {}
    for i, pose in enumerate(spec['poses']):
        frame, (x, y, sx, sy) = prepare(Image.open(ART / 'sources' / (pose['pose'] + '.png')),
                                      pose['scale'], (w, h), spec['sol'], spec['seuil_bruit_alpha'])
        atlas.paste(frame, (i * w, h * 2))
        atlas.paste(ImageOps.mirror(frame), (i * w, h * 5))
        landmarks[pose['pose']] = {k: [round(x + v[0] * sx, 3), round(y + v[1] * sy, 3)]
                                   for k, v in pose.items() if k in ['appui', 'main', 'pointe']}
    return atlas, landmarks


def main():
    atlas, landmarks = assemble()
    extra = Image.new('RGBA', (1734, 840))
    extra.paste(atlas.crop((0,840,1734,1260)),(0,0))
    extra.paste(atlas.crop((0,2100,1734,2520)),(0,420))
    extra.save(ROOT / SHEET.removeprefix('res://'), lossless=True, exact=True)
    p = ROOT / 'data/deux_d/figures.json'
    text = p.read_text()
    start = text.index('"planche": "res://assets/deux_d/figures/kame_lance')
    end = text.index('"part_corps"', start)
    original = {'planche': 'res://assets/deux_d/figures/kame_lance.webp',
                'colonnes': 3, 'lignes': 2,
                'gestes': dict(zip(['garde','elan','frappe','parade','touche','victoire'],range(6))),
                'poses_complementaires': {'planche': SHEET, 'colonnes': 3, 'lignes': 1,
                    'gestes': {'percee': 0, 'balayage_elan': 1, 'balayage_frappe': 2}}}
    current = json.loads(text)['figures']['kame']['combat']['lance']
    original.update({k:v for k,v in current.items() if k not in original and k != 'part_corps'})
    section = ''.join(json.dumps(k) + ': ' + json.dumps(v,ensure_ascii=False) + ',\n          '
                      for k,v in original.items())
    p.write_text(text[:start] + section + text[end:])
    p = ROOT / 'data/deux_d/lance_reference.json'
    ref = json.loads(p.read_text())
    kame = ref['porteurs']['kame']
    kame['planche'] = 'res://assets/deux_d/figures/kame_lance.webp'
    kame.setdefault('reperes', {})
    for pose, points in landmarks.items():
        kame['appuis'][pose] = points.pop('appui')
        kame['reperes'][pose] = points
    p.write_text(json.dumps(ref, ensure_ascii=False, indent=2) + '\n')
    atlas.resize((867,1260)).save(ART / 'planche.png')
    print('Planche', atlas.size, 'repères', landmarks)


if __name__ == '__main__':
    main()
