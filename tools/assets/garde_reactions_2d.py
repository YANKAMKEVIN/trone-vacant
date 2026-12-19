#!/usr/bin/env python3
"""Calibre les réactions du garde, sans remplacer ses six poses approuvées."""
import json
from pathlib import Path
from PIL import Image,ImageOps,ImageDraw
from garde_lance_2d import prepare,point

ROOT=Path(__file__).resolve().parents[2]
ART=ROOT/'art/deux_d/garde_lance/reactions'
SHEET='res://assets/deux_d/figures/garde_lance_reactions.webp'


def assemble(spec):
    w,h=spec['cellule']
    atlas=Image.new('RGBA',(w*3,h*2))
    supports={}
    for i,pose in enumerate(spec['poses']):
        source=Image.open(ART/'sources'/(pose['pose']+'.png'))
        frame,transform=prepare(source,pose['scale'],(w,h),spec['sol'],spec['seuil_bruit_alpha'])
        atlas.paste(ImageOps.mirror(frame),(i*w,0))
        atlas.paste(frame,(i*w,h))
        supports[pose['pose']]=point(pose['appui_gauche'],transform,w)
    return atlas,supports


def main():
    spec=json.loads((ART/'calibrage.json').read_text())
    atlas,supports=assemble(spec)
    atlas.save(ROOT/SHEET.removeprefix('res://'),lossless=True,exact=True)
    path=ROOT/'data/deux_d/figures.json'
    text=path.read_text()
    entry=json.loads(text)['figures']['garde_essomba']['combat']['*']
    entry['poses_complementaires']=dict(planche=SHEET,colonnes=3,lignes=1,
        gestes={p['pose']:i for i,p in enumerate(spec['poses'])})
    start=text.index('"planche": "res://assets/deux_d/figures/garde_lance.webp"')
    end=text.index('"part_corps"',start)
    prefix=''.join(json.dumps(k)+': '+json.dumps(v,ensure_ascii=False)+',\n          '
                   for k,v in entry.items() if k!='part_corps')
    path.write_text(text[:start]+prefix+text[end:])
    path=ROOT/'data/deux_d/lance_reference.json'
    ref=json.loads(path.read_text())
    ref['porteurs']['garde_essomba']['appuis'].update(supports)
    for p in spec['poses']:
        ref.setdefault('reactions_garde',{}).setdefault(p['technique'],{}).update(
            pose=p['pose'],tenue_s=p['tenue_s'],reprise_s=p['reprise_s'])
    path.write_text(json.dumps(ref,ensure_ascii=False,indent=2)+'\n')
    board=Image.new('RGB',(1020,290),'#29313a');draw=ImageDraw.Draw(board)
    for i,pose in enumerate(spec['poses']):
        frame=atlas.crop((i*680,512,(i+1)*680,1024));frame.thumbnail((340,256))
        board.paste(frame,(i*340,0),frame);draw.text((i*340+10,266),pose['pose'],fill='white')
    board.save(ART/'planche.jpg',quality=92)
    print('Réactions :',atlas.size,'appuis',supports)


if __name__=='__main__':
    main()
