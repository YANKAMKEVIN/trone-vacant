"""Blender (sans fenêtre) : retouche le trône aux lions. Lueur turquoise (glyphes, yeux, fêlure),
or plus poli, velours plus profond, et détails modélisés d'après DA_TRONE_ROYAL : frange d'or,
soleil du coussin, pierre taillée du socle.

L'entrée est le trône **non retouché** (sortie d'objets_salle.sh, ou `git show 44cd1915:<chemin>`) :
repasser le script sur sa propre sortie doublerait les détails.

Usage : blender -b -P tools/assets/trone_blender.py -- entree.glb sortie.glb"""
import bpy, bmesh, math, os, sys, tempfile
import numpy as np
from mathutils import Vector
src, dst = sys.argv[-2], sys.argv[-1]
tmp = tempfile.mkdtemp()
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=src)
throne = next(o for o in bpy.context.scene.objects if o.type == 'MESH')
bpy.context.view_layer.update()
mat = throne.data.materials[0]
nt = mat.node_tree
bsdf = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED')

def source_image(sock):
    seen, todo = set(), [l.from_node for l in sock.links]
    while todo:
        n = todo.pop()
        if n in seen: continue
        seen.add(n)
        if n.type == 'TEX_IMAGE': return n.image
        todo += [l.from_node for i in n.inputs for l in i.links]

base = source_image(bsdf.inputs['Base Color'])
w, h = base.size
px = np.array(base.pixels[:], np.float32).reshape(h, w, 4)
r, g, b = px[..., 0], px[..., 1], px[..., 2]
mx, mn = px[..., :3].max(-1), px[..., :3].min(-1)
sat = (mx - mn) / np.maximum(mx, 1e-5)
smooth = lambda x, a, c: np.clip((x - a) / (c - a), 0, 1)
teal = smooth(np.minimum(g, b) - r, 0.06, 0.18) * smooth(mx, 0.25, 0.45)
gold = smooth(r - b, 0.12, 0.28) * smooth(g - b, 0.05, 0.14) * smooth(mx, 0.30, 0.55) * smooth(sat, 0.35, 0.55)
velvet = smooth(b - g, 0.04, 0.12) * smooth(r - g, 0.02, 0.08)

def new_image(name, rgb, noncolor=False, size=None):
    img = bpy.data.images.new(name, w, h, alpha=False)
    if noncolor: img.colorspace_settings.name = 'Non-Color'
    buf = np.ones((h, w, 4), np.float32); buf[..., :3] = rgb
    img.pixels.foreach_set(buf.ravel())
    if size: img.scale(size, size)
    # enregistré puis rechargé : l'export garde alors le JPEG (un PNG pèserait dix fois plus)
    path = os.path.join(tmp, name + '.jpg')
    img.filepath_raw, img.file_format = path, 'JPEG'; img.save(quality=92)
    bpy.data.images.remove(img)
    out = bpy.data.images.load(path); out.name = name
    if noncolor: out.colorspace_settings.name = 'Non-Color'
    return out

# Couleur : or un peu plus chaud, velours plus profond
col = px[..., :3].copy()
col = col * (1 - gold[..., None]) + np.clip(col * np.array([1.00, 1.03, 1.00]), 0, 1) * gold[..., None]
col = col * (1 - velvet[..., None]) + np.clip(col * np.array([0.82, 0.72, 1.12]), 0, 1) * velvet[..., None]
# Métal (B) et rugosité (G), repris de la carte d'origine puis corrigés par matière
mrimg = source_image(bsdf.inputs['Roughness'])
if mrimg:
    m = mrimg.copy(); m.scale(w, h)
    mr = np.array(m.pixels[:], np.float32).reshape(h, w, 4)[..., :3].copy()
else:
    mr = np.zeros((h, w, 3), np.float32); mr[..., 1] = bsdf.inputs['Roughness'].default_value
mr[..., 2] = np.maximum(mr[..., 2], 0.75 * gold)  # le halo de la salle sature vite un or tout métal
mr[..., 1] = mr[..., 1] * (1 - 0.6 * gold) + 0.36 * 0.6 * gold
mr[..., 2] *= (1 - velvet); mr[..., 1] = mr[..., 1] * (1 - velvet) + 0.92 * velvet
emis = teal[..., None] * np.array([0.03, 0.80, 0.66], np.float32) * mx[..., None]
color_name, orm_name = base.name, mrimg.name
base.name, mrimg.name = 'origine_couleur', 'origine_orm'

def tex(img):
    n = nt.nodes.new('ShaderNodeTexImage'); n.image = img; return n
tc = tex(new_image(color_name, col))
tm = tex(new_image(orm_name, mr, True, 1024))
te = tex(new_image('Lueur', emis, False, 512))
sep = nt.nodes.new('ShaderNodeSeparateColor')
for s in ('Base Color', 'Metallic', 'Roughness'):
    for l in list(bsdf.inputs[s].links): nt.links.remove(l)
nt.links.new(tc.outputs[0], bsdf.inputs['Base Color'])
nt.links.new(tm.outputs[0], sep.inputs[0])
nt.links.new(sep.outputs[2], bsdf.inputs['Metallic'])
nt.links.new(sep.outputs[1], bsdf.inputs['Roughness'])
nt.links.new(te.outputs[0], bsdf.inputs['Emission Color'])
bsdf.inputs['Emission Strength'].default_value = 0.7  # au-delà, le halo du jeu blanchit le turquoise

def simple(name, color, metal, rough, emit=0.0):
    m = bpy.data.materials.new(name); m.use_nodes = True
    s = m.node_tree.nodes['Principled BSDF']
    s.inputs['Base Color'].default_value = (*color, 1); s.inputs['Metallic'].default_value = metal
    s.inputs['Roughness'].default_value = rough
    if emit:
        s.inputs['Emission Color'].default_value = (*color, 1); s.inputs['Emission Strength'].default_value = emit
    return m
or_m = simple('or_poli', (0.83, 0.57, 0.19), 1.0, 0.34)
cristal = simple('cristal_turquoise', (0.01, 0.42, 0.36), 0.0, 0.08, 0.25)

def front(y, z):
    hit, loc, nor, _ = throne.ray_cast(Vector((2, y, z)), Vector((-1, 0, 0)))
    return (loc.x, nor) if hit else (None, None)

added = []
def make(name, verts, faces, m, flat=True):
    me = bpy.data.meshes.new(name); me.from_pydata(verts, [], faces); me.materials.append(m)
    bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o); added.append(o)
    for p in me.polygons: p.use_smooth = not flat
    return o

def diamond_gem(y, z, ry, rz, x):
    # pierre taillée en losange dans une monture d'or
    ring = lambda k, d: [(x + d, y + ry * k, z), (x + d, y, z + rz * k), (x + d, y - ry * k, z), (x + d, y, z - rz * k)]
    v = ring(1.28, 0.0) + ring(1.28, 0.009) + ring(1.0, 0.009)
    f = [(i, (i + 1) % 4, 4 + (i + 1) % 4, 4 + i) for i in range(4)] + [(4 + i, 4 + (i + 1) % 4, 8 + (i + 1) % 4, 8 + i) for i in range(4)]
    make('monture', v, f, or_m)
    v = ring(1.0, 0.009) + ring(0.55, 0.026) + [(x + 0.030, y, z)]
    f = [(i, (i + 1) % 4, 4 + (i + 1) % 4, 4 + i) for i in range(4)] + [(4 + i, 4 + (i + 1) % 4, 8) for i in range(4)]
    make('gemme', v, f, cristal)

x, _ = front(0.0, -0.362)
diamond_gem(0.0, -0.362, 0.027, 0.029, x - 0.002)

def cone(p0, p1, r0, r1, seg, m, name):
    d = (p1 - p0).normalized(); a = d.orthogonal().normalized(); c = d.cross(a)
    v = [p + (a * math.cos(t) + c * math.sin(t)) * rr for p, rr in ((p0, r0), (p1, r1)) for t in [2 * math.pi * i / seg for i in range(seg)]]
    f = [(i, (i + 1) % seg, seg + (i + 1) % seg, seg + i) for i in range(seg)] + [tuple(range(seg))[::-1], tuple(range(seg, 2 * seg))]
    make(name, v, f, m, False)

# Frange d'or en volume sous le coussin
for i in range(34):
    y = -0.160 + 0.320 * i / 33
    x = None
    for z in (-0.280, -0.286, -0.292, -0.274):
        x, _ = front(y, z)
        if x is not None: break
    if x is None: continue
    top = Vector((x + 0.006, y, -0.282))
    cone(top, top + Vector((0.002, 0, -0.012)), 0.0036, 0.0045, 6, or_m, 'noeud')
    cone(top + Vector((0.002, 0, -0.012)), top + Vector((0.004, 0, -0.040)), 0.0022, 0.0044, 6, or_m, 'brin')

# Soleil brodé en relief sur la face avant du coussin, posé sur sa surface
def on_cushion(y, z, lift):
    x, n = front(y, z)
    return None if x is None else Vector((x + lift, y, z))
centre_z = -0.252
for k in range(11):
    a = math.radians(12 + 156 * k / 10)
    long = 0.062 if k % 2 == 0 else 0.042
    pts = []
    for s in range(7):
        t = s / 6
        rad = 0.019 + (long - 0.019) * t
        p = on_cushion(math.cos(a) * rad * 1.55, centre_z + math.sin(a) * rad * 0.72, 0.004)
        if p: pts.append(p)
    for s in range(len(pts) - 1):
        cone(pts[s], pts[s + 1], 0.0052 * (1 - s / len(pts)) + 0.0006, 0.0052 * (1 - (s + 1) / len(pts)) + 0.0006, 6, or_m, 'rayon')
half = [on_cushion(math.cos(math.radians(a)) * 0.0243, centre_z + math.sin(math.radians(a)) * 0.0125, 0.0045) for a in range(0, 181, 20)]
half = [p for p in half if p]
for s in range(len(half) - 1): cone(half[s], half[s + 1], 0.0050, 0.0050, 6, or_m, 'arc')

extra = 0
for o in added:
    o.data.calc_loop_triangles(); extra += len(o.data.loop_triangles)
throne.data.calc_loop_triangles()
# Un seul maillage de détails : peu d'appels de dessin en jeu
bpy.ops.object.select_all(action='DESELECT')
for o in added: o.select_set(True)
bpy.context.view_layer.objects.active = added[0]
bpy.ops.object.join(); added[0].name = 'details_trone'
bpy.ops.export_scene.gltf(filepath=dst, export_format='GLB', export_image_format='AUTO',
    export_jpeg_quality=92, export_image_quality=92)
print("BILAN tris_origine", len(throne.data.loop_triangles), "tris_ajoutes", extra)
