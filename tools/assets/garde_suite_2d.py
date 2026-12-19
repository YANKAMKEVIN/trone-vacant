#!/usr/bin/env python3
"""Deux petites planches complémentaires : récupérations et taille haute du garde."""
import json
from pathlib import Path
from PIL import Image,ImageOps,ImageDraw
from garde_lance_2d import prepare,point

ROOT=Path(__file__).resolve().parents[2]
ART=ROOT/'art/deux_d/garde_lance/suite'


def assemble(spec):
    w,h=spec['cellule']
    sheets,landmarks={},{}
    for sheet in spec['planches']:
        poses=sheet['poses'];atlas=Image.new('RGBA',(w*len(poses),h*2))
        for i,p in enumerate(poses):
            source=Image.open(ART/'sources'/(p['pose']+'.png'))
            frame,transform=prepare(source,p['scale'],(w,h),spec['sol'],spec['seuil_bruit_alpha'])
            atlas.paste(ImageOps.mirror(frame),(i*w,0));atlas.paste(frame,(i*w,h))
            landmarks[p['pose']]={k:point(v,transform,w) for k,v in p.items()
                if k in ['appui','main','pointe']}
        sheets[sheet['id']]=atlas
    return sheets,landmarks


def main():
    spec=json.loads((ART/'calibrage.json').read_text())
    sheets,landmarks=assemble(spec)
    declarations=[]
    for sheet in spec['planches']:
        path='res://assets/deux_d/figures/garde_lance_'+sheet['id']+'.webp'
        sheets[sheet['id']].save(ROOT/path.removeprefix('res://'),lossless=True,exact=True)
        declarations.append(dict(planche=path,colonnes=len(sheet['poses']),lignes=1,
            gestes={p['pose']:i for i,p in enumerate(sheet['poses'])}))
    path=ROOT/'data/deux_d/figures.json';text=path.read_text()
    entry=json.loads(text)['figures']['garde_essomba']['combat']['*']
    entry['poses_intermediaires']=[s for s in entry.get('poses_intermediaires', [])
        if s['planche'] not in {d['planche'] for d in declarations}]+declarations
    start=text.index('"planche": "res://assets/deux_d/figures/garde_lance.webp"')
    end=text.index('"part_corps"',start)
    prefix=''.join(json.dumps(k)+': '+json.dumps(v,ensure_ascii=False)+',\n          '
                   for k,v in entry.items() if k!='part_corps')
    path.write_text(text[:start]+prefix+text[end:])
    path=ROOT/'data/deux_d/lance_reference.json';ref=json.loads(path.read_text())
    guard=ref['porteurs']['garde_essomba']
    for pose,points in landmarks.items():
        guard['appuis'][pose]=points['appui']
        if len(points)>1:guard.setdefault('reperes',{})[pose]={k:v for k,v in points.items() if k!='appui'}
    for technique,reaction in ref['reactions_garde'].items():
        reaction['retour']='reprise_'+('frapper' if technique=='frapper_lance' else technique)
    for id, recipe in spec['attaques'].items():
        previous=ref.setdefault('attaques_garde', {}).get(id, {})
        ref['attaques_garde'][id]=recipe.copy()
        if previous.get('frappe') in ['estoc_compact','taille_compacte']:
            ref['attaques_garde'][id]['frappe']=previous['frappe']
    path.write_text(json.dumps(ref,ensure_ascii=False,indent=2)+'\n')
    board=Image.new('RGB',(1020,680),'#29313a');draw=ImageDraw.Draw(board)
    for row,sheet in enumerate(spec['planches']):
        for i,p in enumerate(sheet['poses']):
            im=sheets[sheet['id']].crop((i*680,640,(i+1)*680,1280));im.thumbnail((340,320))
            board.paste(im,(i*340,row*340),im);draw.text((i*340+10,row*340+320),p['pose'],fill='white')
    board.save(ART/'planche.jpg',quality=92)
    print('Garde :',len(landmarks),'dessins,',len(sheets),'planches')


if __name__=='__main__':main()
