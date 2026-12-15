#!/usr/bin/env python3
"""Pose sur la carte 2D les déclencheurs/acteurs du récit sans position propre (y compris les parts .chN.json) et écarte les arrivées des portes (miroir de test_cartes_2d.gd). Usage : pose_histoire.py <lieu>... (depuis la racine)"""
import json,glob,os,sys,math
from collections import deque
from PIL import Image, ImageDraw, ImageFilter
REACH=1.5
def run(lieu):
    p=f'data/deux_d/lieux/{lieu}.json'
    d=json.load(open(p)); W,H=d["taille"]; R=26; S=10
    m=Image.new("L",(W,H),0); dr=ImageDraw.Draw(m)
    for w in d["murs"]: dr.polygon([tuple(q) for q in w],fill=255)
    dr.rectangle([0,0,W,2],fill=255); dr.rectangle([0,H-3,W,H],fill=255); dr.rectangle([0,0,2,H],fill=255); dr.rectangle([W-3,0,W,H],fill=255)
    raw=m.load(); bl=m.filter(ImageFilter.MaxFilter(2*R+1)).load()
    free=lambda x,y:0<=x<W and 0<=y<H and bl[x,y]==0
    sx,sy=d["depart"]["position"]; start=None
    for dx in range(-40,41,S):
        for dy in range(-40,41,S):
            c=((sx+dx)//S*S,(sy+dy)//S*S)
            if free(*c): start=c;break
        if start:break
    seen={start}; q=deque([start])
    while q:
        x,y=q.popleft()
        for n in((x+S,y),(x-S,y),(x,y+S),(x,y-S)):
            if n not in seen and free(*n): seen.add(n); q.append(n)
    ox,oy=d["plan"]["origine"]; ex,ey=d["plan"]["echelle"]
    tom=lambda px,py:((px-ox)/ex,(py-oy)/ey)
    topx=lambda x,z:(ox+x*ex,oy+z*ey)
    def nearest(px,py,ok=lambda c:True):
        best=None
        for c in seen:
            if not ok(c): continue
            dd=(c[0]-px)**2+(c[1]-py)**2
            if best is None or dd<best[0]: best=(dd,c)
        return best[1]
    ovd=d.setdefault("declencheurs",{}); ova=d.setdefault("acteurs",{})
    for f in sorted(glob.glob(f'data/recit/declencheurs/{lieu}*.json')):
        s=json.load(open(f))
        for kind,ov in(("declencheurs",ovd),("acteurs",ova)):
            for t in s.get(kind,[]):
                if t['id'] in ov or t.get('arrivee'): continue
                px,py=topx(*t['position'])
                c=nearest(px,py)
                # acteurs aussi : pas sur la même case qu'un autre
                if math.hypot(c[0]-px,c[1]-py)>25 or True:
                    ov[t['id']]={"position":[c[0]+S//2,c[1]+S//2]}
                    print(lieu,kind,t['id'],(round(px),round(py)),'->',ov[t['id']]['position'])
    # arrivées loin des portes
    doors=[]
    for f in sorted(glob.glob(f'data/recit/declencheurs/{lieu}*.json')):
        for t in json.load(open(f)).get('declencheurs',[]):
            if t.get('verbe')=='OUVRIR':
                pos=ovd.get(t['id'],{}).get('position') or list(topx(*t['position']))
                doors.append((tom(*pos),t.get('rayon',0)))
    for k,v in d.get("arrivees",{}).items():
        okf=lambda c:all(math.hypot(tom(c[0],c[1])[0]-dm[0],tom(c[0],c[1])[1]-dm[1])>REACH+r+0.5 for dm,r in doors)
        cur=(v[0]//S*S,v[1]//S*S)
        if cur in seen and okf(cur): continue
        c=nearest(v[0],v[1],okf)
        print(lieu,'arrivée',k,v,'->',c); d["arrivees"][k]=[c[0]+S//2,c[1]+S//2]
    json.dump(d,open(p,'w'),ensure_ascii=False,indent=1)
for l in sys.argv[1:]: run(l)
