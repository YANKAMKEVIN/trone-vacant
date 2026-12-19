#!/usr/bin/env python3
"""Deux contacts compacts, sans écraser les autres planches du garde."""
import json
from pathlib import Path
from PIL import Image, ImageOps
from garde_lance_2d import prepare, point

ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / 'art/deux_d/garde_lance/contacts'
SHEET = 'res://assets/deux_d/figures/garde_lance_contacts.webp'


def assemble(spec):
    w, h = spec['cellule']
    atlas = Image.new('RGBA', (w * len(spec['poses']), h * 2))
    landmarks = {}
    for i, pose in enumerate(spec['poses']):
        image = Image.open(ART / 'sources' / (pose.get('source', pose['pose']) + '.png'))
        frame, transform = prepare(image, pose['scale'], (w, h),
                                   spec['sol'], spec['seuil_bruit_alpha'])
        atlas.paste(ImageOps.mirror(frame), (i*w, 0))
        atlas.paste(frame, (i*w, h))
        landmarks[pose['pose']] = {key: point(pose[key], transform, w)
            for key in ['appui', 'main', 'pointe', 'pied_avant']}
    return atlas, landmarks


def main():
    spec = json.loads((ART / 'calibrage.json').read_text())
    atlas, landmarks = assemble(spec)
    atlas.save(ROOT / SHEET.removeprefix('res://'), lossless=True, exact=True)
    path = ROOT / 'data/deux_d/figures.json'
    text = path.read_text()
    entry = json.loads(text)['figures']['garde_essomba']['combat']['*']
    sheets = [s for s in entry['poses_intermediaires'] if s['planche'] != SHEET]
    sheets.append(dict(planche=SHEET, colonnes=len(spec['poses']), lignes=1,
                       gestes={p['pose']: i for i, p in enumerate(spec['poses'])}))
    old = json.dumps(entry['poses_intermediaires'], ensure_ascii=False)
    # La déclaration précédente est sur une ligne ; ne pas reformater tout le catalogue.
    if old not in text:
        raise ValueError('Déclaration attendue absente')
    path.write_text(text.replace(old, json.dumps(sheets, ensure_ascii=False), 1))
    path = ROOT / 'data/deux_d/lance_reference.json'
    ref = json.loads(path.read_text())
    guard = ref['porteurs']['garde_essomba']
    for pose, points in landmarks.items():
        guard['appuis'][pose] = points['appui']
        guard['reperes'][pose] = {k: v for k, v in points.items() if k != 'appui'}
    ref['attaques_garde']['frapper_garde']['frappe'] = 'estoc_compact'
    ref['attaques_garde']['taillade']['frappe'] = 'taille_compacte'
    path.write_text(json.dumps(ref, ensure_ascii=False, indent=2)+'\n')


if __name__ == '__main__':
    main()
