#!/usr/bin/env python3
"""Réception de Kamé : trois dessins calibrés, sans remplacer ses peintures approuvées."""
import json
from pathlib import Path
from PIL import Image,ImageOps,ImageDraw
from garde_lance_2d import prepare

ROOT=Path(__file__).resolve().parents[2]
ART=ROOT/'art/deux_d/kame_lance_duel/reception'
SHEET='res://assets/deux_d/figures/kame_lance_reception.webp'


def assemble(spec):
    w,h=spec['cellule'];atlas=Image.new('RGBA',(w*3,h*2));points={}
    for i,p in enumerate(spec['poses']):
        frame,(x,y,sx,sy)=prepare(Image.open(ART/'sources'/(p['pose']+'.png')),
            p['scale'],(w,h),spec['sol'],spec['seuil_bruit_alpha'])
        atlas.paste(frame,(i*w,0));atlas.paste(ImageOps.mirror(frame),(i*w,h))
        points[p['pose']]={k:[round(x+v[0]*sx,3),round(y+v[1]*sy,3)]
                          for k,v in p.items() if k in ['arriere','avant']}
    return atlas,points


def main():
    spec=json.loads((ART/'calibrage.json').read_text());atlas,points=assemble(spec)
    atlas.save(ROOT/SHEET.removeprefix('res://'),lossless=True,exact=True)
    path=ROOT/'data/deux_d/figures.json';text=path.read_text()
    entry=json.loads(text)['figures']['kame']['combat']['lance']
    extras=[d for d in entry.get('poses_intermediaires',[]) if d['planche']!=SHEET]
    extras.append(dict(planche=SHEET,colonnes=3,lignes=1,
        gestes={p['pose']:i for i,p in enumerate(spec['poses'])}))
    entry['poses_intermediaires']=extras
    start=text.index('"planche": "res://assets/deux_d/figures/kame_lance.webp"');end=text.index('"part_corps"',start)
    prefix=''.join(json.dumps(k)+': '+json.dumps(v,ensure_ascii=False)+',\n          '
                   for k,v in entry.items() if k!='part_corps')
    path.write_text(text[:start]+prefix+text[end:])
    path=ROOT/'data/deux_d/lance_reference.json';ref=json.loads(path.read_text())
    for pose,feet in points.items():ref['porteurs']['kame']['appuis'][pose]=feet['arriere']
    ref['reception_kame']=dict(spec['sequence'],pieds=points)
    path.write_text(json.dumps(ref,ensure_ascii=False,indent=2)+'\n')
    board=Image.new('RGB',(1156,880),'#252c35');draw=ImageDraw.Draw(board)
    neutral=Image.open(ROOT/'assets/deux_d/figures/kame_lance.webp').convert('RGBA').crop((0,0,578,420))
    neutral.putalpha(neutral.getchannel('A').point(lambda a:0 if a<30 else a))
    for i,pose in enumerate(['garde']+[p['pose'] for p in spec['poses']]):
        frame=neutral if i==0 else atlas.crop(((i-1)*578,0,i*578,420))
        x=i%2*578;y=i//2*440;board.paste(frame,(x,y),frame);draw.text((x+10,y+422),pose,fill='white')
    board.save(ART/'planche.jpg',quality=92)
    print('Réception Kamé :',atlas.size,'pieds',points)


if __name__=='__main__':main()
