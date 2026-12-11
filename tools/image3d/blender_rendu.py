"""Blender (sans fenêtre) : planche de contrôle d'un GLB sous trois angles (face, trois quarts, dos).
Usage : blender -b -P blender_rendu.py -- modele.glb planche.png"""
import bpy, sys, math, os
from mathutils import Vector
args = sys.argv[sys.argv.index("--") + 1:]

src, out = os.path.abspath(args[0]), os.path.abspath(args[1])
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=src)
meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
pts = [o.matrix_world @ Vector(c) for o in meshes for c in o.bound_box]
mn = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
mx = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
centre, taille = (mn + mx) / 2, max(mx - mn)
sc = bpy.context.scene
sc.render.engine = "BLENDER_EEVEE_NEXT" if "BLENDER_EEVEE_NEXT" in [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items] else "BLENDER_EEVEE"
sc.render.resolution_x, sc.render.resolution_y = 512, 512
sc.world = bpy.data.worlds.new("w"); sc.world.use_nodes = True
sc.world.node_tree.nodes["Background"].inputs[0].default_value = (0.8, 0.8, 0.82, 1)
sc.world.node_tree.nodes["Background"].inputs[1].default_value = 0.9
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sun.data.energy = 3
sun.rotation_euler = (math.radians(50), 0, math.radians(30)); sc.collection.objects.link(sun)
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"; cam.data.ortho_scale = taille * 1.25

tmp = []
for i, ang in enumerate((0, 45, 180)):
    a = math.radians(ang - 90)
    d = taille * 3
    cam.location = centre + Vector((math.cos(a) * d, math.sin(a) * d, d * 0.45))
    cam.rotation_euler = (centre - cam.location).to_track_quat("-Z", "Y").to_euler()
    p = f"{out}.{i}.png"; sc.render.filepath = p; bpy.ops.render.render(write_still=True); tmp.append(p)
imgs = [bpy.data.images.load(p) for p in tmp]
W = 512 * 3
res = bpy.data.images.new("res", W, 512)
px = [0.0] * (W * 512 * 4)
for k, im in enumerate(imgs):
    s = list(im.pixels)
    for y in range(512):
        row = s[y * 512 * 4:(y + 1) * 512 * 4]
        o = (y * W + k * 512) * 4
        px[o:o + 512 * 4] = row
res.pixels = px; res.filepath_raw = out; res.file_format = "PNG"; res.save()
for p in tmp: os.remove(p)
