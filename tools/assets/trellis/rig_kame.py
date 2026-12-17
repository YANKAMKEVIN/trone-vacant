"""Squelette Mixamo (52 os) pour le Kamé généré (compose_kame.py) : le corps MPFB riggé de
tools/assets/mpfb/ est recalé sur la sculpture par les articulations, puis lui prête ses poids.

1. articulations de la sculpture pointées à l'œil sur sa vue de face orthographique (pixels.json) ;
   la profondeur est le milieu du membre (entrée et sortie d'un rayon de face) ;
2. le corps MPFB et son squelette sont déformés par spline (r, partie affine) pour que chaque
   articulation tombe sur celle de la sculpture : repos du squelette = pose de la sculpture ;
3. poids de peau copiés du corps recalé vers la sculpture (surface la plus proche, interpolée), puis
   lissés ; le corps MPFB et ses yeux sont retirés.

blender -b --factory-startup -noaudio <corps_mpfb.blend> --python tools/assets/trellis/rig_kame.py -- <kame_trellis.blend> <pixels.json> <cams.json> <sortie.blend>
pixels.json : {os Mixamo sans préfixe: [x, y]} sur la vue « face » de cams.json.
Sortie : « Armature » + « KameEnfant » (nom attendu par tools/assets/mpfb/reprendre_clips.py).
"""
import json, sys
import bpy
import numpy as np
from mathutils import Vector

argv = sys.argv[sys.argv.index("--") + 1:]
SCULPT, PIXELS, CAMS, SORTIE = argv
rig = bpy.data.objects["Armature"]
corps = bpy.data.objects["KameEnfant"]
with bpy.data.libraries.load(SCULPT) as (src, dst):
    dst.objects = ["Kame"]
kame = dst.objects[0]
bpy.context.scene.collection.objects.link(kame)
cam = {k: Vector(v) for k, v in json.load(open(CAMS))["face"].items() if isinstance(v, list)}
cam_info = json.load(open(CAMS))["face"]
e = cam_info["ortho"] / cam_info["px"]


def milieu(x, y):
    """Centre du membre sous le pixel (x, y) : milieu entre l'entrée et la sortie du rayon."""
    o = cam["origine"] + cam["droite"] * ((x - cam_info["px"] / 2) * e) + cam["haut"] * ((cam_info["px"] / 2 - y) * e)
    d = -cam["arriere"]
    inv = kame.matrix_world.inverted()
    ok, p1, _, _ = kame.ray_cast(inv @ o, inv.to_3x3() @ d)
    if not ok:
        raise SystemExit(f"rayon vide en {x}, {y}")
    ok, p2, _, _ = kame.ray_cast(inv @ (o + d * 10), -(inv.to_3x3() @ d))
    return kame.matrix_world @ ((p1 + p2) / 2)


pixels = json.load(open(PIXELS))
src, dst_pts = [], []
for os_, (x, y) in pixels.items():
    b = rig.data.bones["mixamorig:" + os_]
    src.append(tuple(rig.matrix_world @ b.head_local))
    dst_pts.append(tuple(milieu(x, y)))
src, dst_pts = np.array(src), np.array(dst_pts)


def rbf(points):
    n = len(src)
    a = np.linalg.norm(src[:, None] - src[None], axis=2)
    p = np.hstack([np.ones((n, 1)), src])
    m = np.zeros((n + 4, n + 4)); m[:n, :n] = a; m[:n, n:] = p; m[n:, :n] = p.T
    b = np.zeros((n + 4, 3)); b[:n] = dst_pts - src
    c = np.linalg.solve(m, b)
    r = np.linalg.norm(points[:, None] - src[None], axis=2)
    return points + r @ c[:n] + np.hstack([np.ones((len(points), 1)), points]) @ c[n:]


# 2. corps et squelette recalés
co = np.array([tuple(corps.matrix_world @ v.co) for v in corps.data.vertices])
nouv = rbf(co)
inv = corps.matrix_world.inverted()
for v, p in zip(corps.data.vertices, nouv):
    v.co = inv @ Vector(tuple(p))
bpy.context.view_layer.objects.active = rig
bpy.ops.object.mode_set(mode='EDIT')
eb = rig.data.edit_bones
tetes = np.array([tuple(rig.matrix_world @ b.head) for b in eb])
queues = np.array([tuple(rig.matrix_world @ b.tail) for b in eb])
th, tq = rbf(tetes), rbf(queues)
irw = rig.matrix_world.inverted()
# extrémités non pointées (mains, doigts, pieds, orteils, tête) : direction d'origine, à l'échelle
# locale ; la spline seule les tord (pied retourné à la marche)
RIGIDES = ("Hand", "Thumb", "Index", "Middle", "Ring", "Pinky", "Foot", "Toe", "Head")
for b, h0, q0, h, q in zip(eb, tetes, queues, th, tq):
    if any(r in b.name for r in RIGIDES):
        l0 = np.linalg.norm(q0 - h0)
        ech = np.linalg.norm(rbf(np.array([h0 + (q0 - h0) * 0.5]))[0] - h) / (l0 * 0.5) if l0 > 0 else 1.0
        q = h + (q0 - h0) * ech
    b.head, b.tail = irw @ Vector(tuple(h)), irw @ Vector(tuple(q))
bpy.ops.object.mode_set(mode='OBJECT')

# 3. poids : transfert depuis le corps recalé. TRELLIS fend ses sommets aux coutures des UV : on les
# soude d'abord, sinon deux sommets jumeaux reçoivent des poids voisins et la peau se fissure en marchant
import bmesh
bm = bmesh.new(); bm.from_mesh(kame.data)
avant_soudure = len(bm.verts)
bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
soudes = avant_soudure - len(bm.verts)
bm.to_mesh(kame.data); bm.free()
# poids : transfert depuis le corps recalé
for g in corps.vertex_groups:
    if g.name.startswith("mixamorig") and g.name not in kame.vertex_groups:
        kame.vertex_groups.new(name=g.name)
mod = kame.modifiers.new("poids", 'DATA_TRANSFER')
mod.object = corps
mod.use_vert_data = True
mod.data_types_verts = {'VGROUP_WEIGHTS'}
mod.vert_mapping = 'POLYINTERP_NEAREST'
mod.layers_vgroup_select_src = 'ALL'
mod.layers_vgroup_select_dst = 'NAME'
bpy.context.view_layer.objects.active = kame
bpy.ops.object.modifier_apply(modifier=mod.name)
for g in list(kame.vertex_groups):
    if not g.name.startswith("mixamorig"):
        kame.vertex_groups.remove(g)
bpy.ops.object.mode_set(mode='WEIGHT_PAINT')
bpy.ops.object.vertex_group_smooth(group_select_mode='ALL', factor=0.5, repeat=3)
bpy.ops.object.vertex_group_limit_total(group_select_mode='ALL', limit=4)
bpy.ops.object.vertex_group_normalize_all(lock_active=False)
bpy.ops.object.mode_set(mode='OBJECT')
for o in list(bpy.data.objects):
    if o.type == 'MESH' and o is not kame and o.users_collection:
        bpy.data.objects.remove(o, do_unlink=True)
corps_nom = "KameEnfant"
kame.name = corps_nom
mw = kame.matrix_world.copy()
kame.parent = rig
kame.matrix_world = mw
arm = kame.modifiers.new("Armature", 'ARMATURE'); arm.object = rig
bpy.ops.wm.save_as_mainfile(filepath=SORTIE)
ecarts = np.linalg.norm(rbf(src) - dst_pts, axis=1)
print("RIG", {"articulations": len(src), "ecart_max_mm": round(float(ecarts.max()) * 1000, 2),
              "sommets": len(kame.data.vertices), "soudes": soudes})
