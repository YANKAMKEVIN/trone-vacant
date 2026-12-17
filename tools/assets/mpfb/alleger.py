"""Version allégée de Kamé enfant pour le S21 (budget « heros » : 22 000 triangles, docs/tech/budget-s21.md).

blender -b --factory-startup -noaudio <kame_enfant_texture.blend> --python tools/assets/mpfb/alleger.py -- <sortie.blend> [budget]
1. retire les faces du corps cachées sous la tenue (rayon le long de la normale qui touche un
   vêtement à moins de 4 cm) ; 2. réduit les touffes de cheveux (une sur deux, plus grosses) ;
3. décime le reste, corps hors visage et mains d'abord, jusqu'au budget.
"""
import json, os, random, sys
import bmesh
import bpy
from mathutils.bvhtree import BVHTree

argv = sys.argv[sys.argv.index("--") + 1:]
SORTIE = argv[0]
BUDGET = int(argv[1]) if len(argv) > 1 else 21500
corps = bpy.data.objects["KameEnfant"]
dg = bpy.context.evaluated_depsgraph_get()


def tris(o):
    return sum(len(p.vertices) - 2 for p in o.data.polygons)


def total():
    return sum(tris(o) for o in bpy.data.objects if o.type == 'MESH')


habits = [o for o in bpy.data.objects if o.type == 'MESH' and o.name not in ("KameEnfant", "Boucles", "Calotte")
          and not o.name.startswith("Oeil")]
arbres = []
for o in habits:
    bm = bmesh.new(); bm.from_mesh(o.data); bm.transform(o.matrix_world)
    arbres.append(BVHTree.FromBMesh(bm)); bm.free()

# 1. faces du corps cachées
mw = corps.matrix_world
cache = set()
for v in corps.data.vertices:
    p = mw @ v.co; n = (mw.to_3x3() @ v.normal).normalized()
    if any(t.ray_cast(p + n * 0.001, n, 0.04)[0] is not None for t in arbres):
        cache.add(v.index)
bm = bmesh.new(); bm.from_mesh(corps.data)
bm.verts.ensure_lookup_table()
jeter = [f for f in bm.faces if all(v.index in cache for v in f.verts)]
bmesh.ops.delete(bm, geom=jeter, context='FACES')
bm.to_mesh(corps.data); bm.free()
print("ALLEGER caché retiré", len(jeter), "faces")

# 2. cheveux : une touffe sur deux (les touffes sont des îlots de 6×4 segments)
bouc = bpy.data.objects.get("Boucles")
if bouc:
    bm = bmesh.new(); bm.from_mesh(bouc.data)
    vus, ilots = set(), []
    for v in bm.verts:
        if v in vus:
            continue
        pile, ilot = [v], []
        while pile:
            x = pile.pop()
            if x in vus:
                continue
            vus.add(x); ilot.append(x)
            pile.extend(e.other_vert(x) for e in x.link_edges)
        ilots.append(ilot)
    rnd = random.Random(7)
    jeter = []
    for i, ilot in enumerate(ilots):
        if i % 2:
            jeter += ilot
        else:
            c = sum((x.co for x in ilot), ilot[0].co * 0) / len(ilot)
            for x in ilot:
                x.co = c + (x.co - c) * 1.3
    bmesh.ops.delete(bm, geom=jeter, context='VERTS')
    bm.to_mesh(bouc.data); bm.free()


# 3. décimation : corps (hors tête et mains), puis tenue et cheveux
def decimer(o, ratio, garder=None):
    if ratio >= 0.999:
        return
    bpy.context.view_layer.objects.active = o
    m = o.modifiers.new("dec", 'DECIMATE'); m.ratio = ratio
    if garder:
        vg = o.vertex_groups.get("_reduire") or o.vertex_groups.new(name="_reduire")
        for v in o.data.vertices:
            w = {o.vertex_groups[e.group].name: e.weight for e in v.groups}
            fige = sum(x for k, x in w.items() if any(g in k for g in garder))
            vg.add([v.index], 0.0 if fige > 0.3 else 1.0, 'REPLACE')
        m.vertex_group = "_reduire"; m.vertex_group_factor = 1.0
    # le modificateur d'armature doit rester le dernier
    bpy.ops.object.modifier_move_to_index(modifier="dec", index=0)
    bpy.ops.object.modifier_apply(modifier="dec")


for _ in range(6):
    t = total()
    if t <= BUDGET:
        break
    r = BUDGET / t * 0.98
    decimer(corps, max(0.35, r), garder=("Head", "Hand", "Neck"))
    for o in bpy.data.objects:
        if o.type == 'MESH' and o is not corps and not o.name.startswith("Oeil") and tris(o) > 400:
            decimer(o, max(0.4, r))
for o in bpy.data.objects:
    if o.type == 'MESH' and o.name.startswith("Oeil"):
        decimer(o, 0.35)
# textures du S21 : 2 048 px au plus (budget « heros »)
for im in bpy.data.images:
    if im.size[0] > 2048:
        im.scale(2048, 2048 * im.size[1] // im.size[0])
        im.pack()
print("ALLEGER", total(), "triangles")
bpy.ops.wm.save_as_mainfile(filepath=SORTIE)
