"""Recherche du canal du poing fermé de chaque main (où loger la hampe) : droite la plus dégagée
des sommets de la main, entourée de sommets sur 360° près de la paume. Résultat : prises.json.

blender -b --factory-startup -noaudio -P tools/animation/kame_estoc/canal.py
"""
import sys, bpy, math
from mathutils import Vector, Matrix
sys.path.insert(0, str(__import__("pathlib").Path(__file__).resolve().parents[1] / "kame_lance"))
import modele
bpy.ops.wm.read_factory_settings(use_empty=True)
arm, corps, objs = modele.importer()
me=corps.data
for cote in ("Right","Left"):
    hb=arm.data.bones["mixamorig:"+cote+"Hand"]
    inv=(arm.matrix_world@hb.matrix_local).inverted()
    noms={"mixamorig:"+cote+"Hand"}|{"mixamorig:"+cote+"Hand"+f+str(i) for f in ("Thumb","Index") for i in (1,2,3,4)}
    idx={g.index for g in corps.vertex_groups if g.name in noms}
    pts=[]
    for v in me.vertices:
        w=sum(g.weight for g in v.groups if g.group in idx)
        if w>0.5: pts.append(inv@(corps.matrix_world@v.co))
    print(cote,"N",len(pts),"bbox",[ (round(min(p[i] for p in pts),3),round(max(p[i] for p in pts),3)) for i in range(3)])
    best=None
    for ax in range(-24,7,6):
      for az in ((range(18,55,6)) if cote=="Right" else range(-54,-17,6)):
        d=(Matrix.Rotation(math.radians(ax),3,'X')@Matrix.Rotation(math.radians(az),3,'Y')@Vector((0,0,1))).normalized()
        u=d.orthogonal().normalized(); w=d.cross(u)
        for i in range(-12,13):
          for j in range(-12,13):
           for k in range(0,4):
            o=Vector((i*0.004, 0.045+k*0.015, j*0.004))
            # contraintes : o près du centre de la main
            mn=9; secteurs=set()
            for p in pts:
                r=p-o; t=r.dot(d); q=r-d*t
                dist=q.length
                if dist<mn: mn=dist
                if dist<0.045 and abs(t)<0.025:
                    secteurs.add(int((math.degrees(math.atan2(q.dot(w),q.dot(u)))+180)//30))
            if len(secteurs)>=11 and (best is None or mn>best[0]):
                best=(round(mn,4),ax,az,tuple(round(c,4) for c in o),tuple(round(c,3) for c in d),len(secteurs))
    print(cote,"MEILLEUR",best)
