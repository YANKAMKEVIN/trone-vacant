"""Fiche de référence 3 vues (face, profil, dos) d'un personnage GLB, pose de repos, sans GPU.

Usage : python3 tools/blender/fiche_3_vues.py -- <perso.glb> <sortie.png>
Prérequis : `pip install bpy pillow` (Cycles CPU). Fond gris uni, lumière fixe, même échelle
pour les trois vues (hauteur du corps + 8 %). Sert de référence au fil 2D (peinture des figures).
"""
import bpy, sys, math, os
from mathutils import Vector
try:
    from PIL import Image
except ImportError:  # Blender du Mac sans Pillow : les trois vues restent à part (<sortie>.face.png…)
    Image = None

glb, out = sys.argv[sys.argv.index('--') + 1:][:2]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=glb)
s = bpy.context.scene
for a in bpy.data.actions:
    if a.name.startswith('repos'):
        for o in s.objects:
            if o.type == 'ARMATURE':
                o.animation_data_create(); o.animation_data.action = a
        break
s.frame_set(1); bpy.context.view_layer.update()
dg = bpy.context.evaluated_depsgraph_get()
mn = Vector((1e9,) * 3); mx = Vector((-1e9,) * 3)
for o in s.objects:
    if o.type != 'MESH' or len(o.material_slots) == 0:
        continue
    ev = o.evaluated_get(dg); me = ev.to_mesh()
    for v in me.vertices:
        w = o.matrix_world @ v.co
        mn = Vector(map(min, mn, w)); mx = Vector(map(max, mx, w))
    ev.to_mesh_clear()
ctr = (mn + mx) / 2; h = mx.z - mn.z
cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); s.collection.objects.link(cam)
cam.data.type = 'ORTHO'; cam.data.ortho_scale = h * 1.08
s.camera = cam
s.render.engine = 'CYCLES'; s.cycles.device = 'CPU'; s.cycles.samples = 32; s.cycles.use_denoising = False
s.render.resolution_x = 700; s.render.resolution_y = 1400
for i, yaw in enumerate((0, 90, 180)):
    # une lumière qui tourne avec la caméra : même éclairage sur les trois vues
    pass
w = bpy.data.worlds.new('w'); w.use_nodes = True
w.node_tree.nodes['Background'].inputs[0].default_value = (0.55, 0.55, 0.55, 1)
w.node_tree.nodes['Background'].inputs[1].default_value = 0.9
s.world = w
sun = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); sun.data.energy = 2.6
s.collection.objects.link(sun)
tmp = []
for name, yaw in (('face', 0), ('profil', 90), ('dos', 180)):
    a = math.radians(yaw)
    cam.location = ctr + Vector((math.sin(a) * 8, -math.cos(a) * 8, 0))
    cam.rotation_euler = (math.pi / 2, 0, a)
    sun.rotation_euler = (math.radians(55), 0, a + math.radians(-25))
    p = out + f'.{name}.png'
    s.render.filepath = p; bpy.ops.render.render(write_still=True); tmp.append(p)
if Image is None:
    sys.exit(0)
ims = [Image.open(p).convert('RGB') for p in tmp]
W = Image.new('RGB', (sum(i.width for i in ims), ims[0].height))
x = 0
for im in ims:
    W.paste(im, (x, 0)); x += im.width
W.save(out)
for p in tmp:
    os.remove(p)
