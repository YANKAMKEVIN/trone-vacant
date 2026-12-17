"""Kamé généré (rig_kame.py) en une pièce, une texture, au budget : décime le maillage, déplie une
carte UV neuve et y cuit la couleur des deux textures TRELLIS (corps, buste). Une seule texture :
le masque de peau se calcule comme pour les autres héros (tools/assets/masque_peau.py).

blender -b --factory-startup -noaudio <kame_rig.blend> --python tools/assets/trellis/atlas_kame.py -- <sortie.blend> <triangles> <texture_px> <nom_image>
S21 : 21500 triangles, 2048 px ; version haute : 58000 triangles, 4096 px (docs/tech/budget-s21.md).
"""
import math, sys
import bpy

argv = sys.argv[sys.argv.index("--") + 1:]
SORTIE, TRIS, PX, NOM = argv[0], int(argv[1]), int(argv[2]), argv[3]
kame = bpy.data.objects["KameEnfant"]
for o in list(bpy.data.objects):
    if o.type == 'MESH' and o is not kame:
        bpy.data.objects.remove(o, do_unlink=True)
bpy.context.view_layer.objects.active = kame
kame.select_set(True)


def tris():
    return sum(len(p.vertices) - 2 for p in kame.data.polygons)


# 1. décimation (les groupes de sommets suivent)
if tris() > TRIS:
    d = kame.modifiers.new("decime", 'DECIMATE')
    d.ratio = TRIS / tris() * 0.995
    d.use_collapse_triangulate = True
    kame.modifiers.move(kame.modifiers.find("decime"), 0)
    bpy.ops.object.modifier_apply(modifier="decime")

for p in kame.data.polygons:
    p.use_smooth = True

TETE_Z = 0.79       # part de la hauteur au-dessus de laquelle une île est de la tête (cou à 0,81)
TETE_ECHELLE = 2.5  # la tête, vue de près, reçoit 2,5 fois plus de texels en largeur [D]


def agrandir_tete():
    """Agrandit dans la carte « atlas » les îles de la tête avant le rangement : plus de texels au visage."""
    import bmesh
    bm = bmesh.new(); bm.from_mesh(kame.data)
    uv = bm.loops.layers.uv["atlas"]
    bm.faces.ensure_lookup_table()
    parent = list(range(len(bm.faces)))

    def racine(i):
        while parent[i] != i:
            parent[i] = parent[parent[i]]; i = parent[i]
        return i
    for e in bm.edges:
        if len(e.link_faces) != 2:
            continue
        f1, f2 = e.link_faces
        coins = [[l[uv].uv.copy() for l in f.loops if l.vert in e.verts] for f in (f1, f2)]
        if all(any((a - b).length < 1e-6 for b in coins[1]) for a in coins[0]):
            parent[racine(f1.index)] = racine(f2.index)
    iles = {}
    for f in bm.faces:
        iles.setdefault(racine(f.index), []).append(f)
    zs = [v.co.z for v in bm.verts]
    seuil = min(zs) + (max(zs) - min(zs)) * TETE_Z
    n = 0
    for faces in iles.values():
        if sum(f.calc_center_median().z for f in faces) / len(faces) < seuil:
            continue
        coins = [l[uv] for f in faces for l in f.loops]
        c = sum((x.uv for x in coins), coins[0].uv * 0) / len(coins)
        for x in coins:
            x.uv = c + (x.uv - c) * TETE_ECHELLE
        n += 1
    bm.to_mesh(kame.data); bm.free()
    print("TETE", n, "îles agrandies")


# 2. carte UV neuve ; les textures d'origine lisent l'ancienne
ancienne = kame.data.uv_layers[0].name
neuve = kame.data.uv_layers.new(name="atlas")
kame.data.uv_layers.active = neuve
bpy.ops.object.mode_set(mode='EDIT')
bpy.ops.mesh.select_all(action='SELECT')
bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0.002, area_weight=1.0)
bpy.ops.object.mode_set(mode='OBJECT')
agrandir_tete()
bpy.ops.object.mode_set(mode='EDIT')
bpy.ops.mesh.select_all(action='SELECT')
bpy.ops.uv.pack_islands(margin=0.002, rotate=True)
bpy.ops.object.mode_set(mode='OBJECT')

image = bpy.data.images.new(NOM, PX, PX, alpha=False)
for m in kame.data.materials:
    nt = m.node_tree
    carte = nt.nodes.new("ShaderNodeUVMap"); carte.uv_map = ancienne
    bsdf_src = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED')
    for n in nt.nodes:
        if n.type == 'TEX_IMAGE':
            nt.links.new(carte.outputs["UV"], n.inputs["Vector"])
            # cuisson par l'émission : TRELLIS exporte metallic = 1 (défaut glTF), sa couleur
            # diffuse serait noire
            nt.links.new(n.outputs["Color"], bsdf_src.inputs["Emission Color"])
    bsdf_src.inputs["Emission Strength"].default_value = 1.0
    cible = nt.nodes.new("ShaderNodeTexImage"); cible.image = image
    nt.nodes.active = cible
neuve.active_render = True

sc = bpy.context.scene
sc.render.engine = 'CYCLES'
sc.cycles.device = 'CPU'
sc.cycles.samples = 1
sc.render.bake.margin = 8
bpy.ops.object.bake(type='EMIT', uv_layer="atlas")
import os
image.filepath_raw = os.path.join(os.path.dirname(os.path.abspath(SORTIE)), NOM + ".png")
image.file_format = 'PNG'
image.save()      # sauver avant d'empaqueter : sinon l'image est relue d'un fichier absent (noire)
image.pack()

# 3. une seule matière sur la carte neuve
mat = bpy.data.materials.new("kame")
mat.use_nodes = True
bsdf = mat.node_tree.nodes["Principled BSDF"]
bsdf.inputs["Roughness"].default_value = 0.75
tex = mat.node_tree.nodes.new("ShaderNodeTexImage"); tex.image = image
mat.node_tree.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
kame.data.materials.clear()
kame.data.materials.append(mat)
kame.data.uv_layers.remove(kame.data.uv_layers[ancienne])
kame.data.uv_layers[0].name = "UVMap"
kame.data.uv_layers[0].active_render = True      # sinon le rendu ne lit aucune carte (noir)
bpy.ops.wm.save_as_mainfile(filepath=SORTIE)
print("ATLAS", {"triangles": tris(), "texture": PX})
