"""Recolle sur la texture de peau la repeinture HD des trois vues de la tête (visage_vues.py).

blender -b --factory-startup -noaudio <kame_enfant_texture.blend> --python tools/assets/mpfb/visage_recolle.py -- <dir> <repeint.png> [taille]
Pour chaque texel de la tête : projeté dans chaque vue (caméras de visage_cameras.json), visible
(rayon libre vers la caméra), pondéré par cos³ face à la vue et par la part de l'os de la tête
(fondu vers le cou). La couleur reprend le RAPPORT repeinture / rendu d'origine (lumière et
occlusion s'annulent), appliqué à l'albédo d'origine. Recalage de chaque vue par corrélation de
phase. Sauve kame_enfant_texture.blend (texture « peau » à [taille] px, 4 096 par défaut).
"""
import json, os, sys
import bpy
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
import importlib.util

ICI = os.path.dirname(os.path.abspath(__file__))
argv = sys.argv[sys.argv.index("--") + 1:]
OUT, REPEINT = argv[0], argv[1]
T = int(argv[2]) if len(argv) > 2 else 4096
_s = importlib.util.spec_from_file_location("cuisson_uv", os.path.join(ICI, "cuisson_uv.py"))
C = importlib.util.module_from_spec(_s); _s.loader.exec_module(C)
cams = json.load(open(os.path.join(OUT, "visage_cameras.json")))
corps = bpy.data.objects["KameEnfant"]


def lire(chemin):
    im = bpy.data.images.load(chemin)
    w, h = im.size
    a = np.array(im.pixels[:], np.float32).reshape(h, w, 4)[::-1, :, :3]   # ligne 0 en haut
    bpy.data.images.remove(im)
    return a


def lin(x):
    return np.where(x <= 0.04045, x / 12.92, ((x + 0.055) / 1.055) ** 2.4)


def srgb(x):
    x = np.clip(x, 0, 1)
    return np.where(x <= 0.0031308, x * 12.92, 1.055 * x ** (1 / 2.4) - 0.055)


def redim(a, w, h):
    im = bpy.data.images.new("_r", a.shape[1], a.shape[0], float_buffer=True)
    im.pixels.foreach_set(np.concatenate([a[::-1], np.ones(a.shape[:2] + (1,), np.float32)], 2).ravel())
    im.scale(w, h)
    b = np.array(im.pixels[:], np.float32).reshape(h, w, 4)[::-1, :, :3]
    bpy.data.images.remove(im)
    return b


def decalage(a, b):
    """Translation (dy, dx) qui amène b sur a (corrélation de phase sur la luminance)."""
    fa, fb = np.fft.fft2(a.mean(2)), np.fft.fft2(b.mean(2))
    r = fa * np.conj(fb); r /= np.abs(r) + 1e-9
    c = np.abs(np.fft.ifft2(r))
    dy, dx = np.unravel_index(np.argmax(c), c.shape)
    h, w = c.shape
    return (dy - h if dy > h // 2 else dy), (dx - w if dx > w // 2 else dx)


rendu = lire(os.path.join(OUT, "visage_vues.png"))
H, W3 = rendu.shape[:2]
rep = redim(lire(REPEINT), W3, H)
# part de la tête par sommet, en couleur de sommet pour la cuisson
tete = {g.index for g in corps.vertex_groups if g.name in ("mixamorig:Head",)}
mix = {g.index for g in corps.vertex_groups if g.name.startswith("mixamorig")}
attr = corps.data.color_attributes.new("_tete", 'FLOAT_COLOR', 'POINT')
for v in corps.data.vertices:
    tot = sum(e.weight for e in v.groups if e.group in mix) or 1.0
    k = sum(e.weight for e in v.groups if e.group in tete) / tot
    attr.data[v.index].color = (k, k, k, 1)
P = C.cuire(corps, T, "position"); N = C.cuire(corps, T, "normale")
K = C.cuire(corps, T, "attribut", "_tete")[..., 0]
corps.data.color_attributes.remove(corps.data.color_attributes["_tete"])
mat = next(s.material for s in corps.material_slots if s.material and s.material.name.startswith("peau"))
noeud = next(n for n in mat.node_tree.nodes if n.type == 'TEX_IMAGE')
src = noeud.image
sw, sh = src.size
alb = np.array(src.pixels[:], np.float32).reshape(sh, sw, 4)[..., :3]
if sw != T:
    im = bpy.data.images.new("_a", sw, sh); im.pixels.foreach_set(np.concatenate([alb, np.ones((sh, sw, 1), np.float32)], 2).ravel())
    im.scale(T, T); alb = np.array(im.pixels[:], np.float32).reshape(T, T, 4)[..., :3]; bpy.data.images.remove(im)
alb_l = lin(alb)
# scène pour la visibilité : tout maillage visible
bms = []
import bmesh
for o in bpy.data.objects:
    if o.type == 'MESH' and not o.hide_render:
        bm = bmesh.new(); bm.from_object(o, bpy.context.evaluated_depsgraph_get()); bm.transform(o.matrix_world)
        bms.append(bm)
tout = bmesh.new()
for bm in bms:
    me = bpy.data.meshes.new("_t"); bm.to_mesh(me); tout.from_mesh(me); bpy.data.meshes.remove(me); bm.free()
arbre = BVHTree.FromBMesh(tout)
idx = np.argwhere((K > 0.02) & ~np.isnan(P[..., 0]))
somme = np.zeros((len(idx), 3), np.float32); poids = np.zeros(len(idx), np.float32)
for i, v in enumerate(cams["vues"]):
    o, dr, ht, ar = (np.array(v[k]) for k in ("origine", "droite", "haut", "arriere"))
    W, Hh = v["px"]; ech = Hh / v["ortho"]; x0 = v["decalage_x"]
    pan_r, pan_p = rendu[:, x0:x0 + W], rep[:, x0:x0 + W]
    dy, dx = decalage(pan_r, pan_p)
    pan_p = np.roll(pan_p, (dy, dx), (0, 1))
    print("RECALAGE vue", i, dy, dx)
    ratio = np.clip(lin(pan_p) / np.maximum(lin(pan_r), 1e-3), 0.25, 4.0)
    for j, (y, x) in enumerate(idx):
        p, n = P[y, x], N[y, x]
        c = float(np.dot(n, ar))
        if c <= 0.05:
            continue
        d = p - o
        px = W / 2 + np.dot(d, dr) * ech; py = Hh / 2 - np.dot(d, ht) * ech
        if not (0 <= px < W - 1 and 0 <= py < Hh - 1):
            continue
        hit = arbre.ray_cast(Vector(p + n * 0.0015), Vector(ar), 3.0)
        if hit[0] is not None:
            continue
        w = c ** 3 * K[y, x]
        somme[j] += w * ratio[int(py), int(px)]
        poids[j] += w
ok = poids > 1e-4
r = somme[ok] / poids[ok, None]
k = np.clip(poids[ok], 0, 1)[:, None]
yy, xx = idx[ok, 0], idx[ok, 1]
alb_l[yy, xx] = alb_l[yy, xx] * (r * k + (1 - k))
nouv = srgb(alb_l)
img = C.image("kame_enfant_peau_hd", nouv)
noeud.image = img
img.filepath_raw = os.path.join(OUT, "peau_hd.png"); img.save()
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "kame_enfant_texture.blend"))
print("RECOLLE", int(ok.sum()), "texels")
