"""Planche avant/après : blender -b --python planche.py -- <glb> <sortie.png>  (3 vues, Workbench)."""
import sys, bpy, math
from mathutils import Vector
glb, out = sys.argv[sys.argv.index("--") + 1:][:2]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=glb)
meshes = [o for o in bpy.context.scene.objects if o.type == 'MESH']
pts = [o.matrix_world @ Vector(c) for o in meshes for c in o.bound_box]
lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
H = hi.z - lo.z; cx = (lo.x + hi.x) / 2; cy = (lo.y + hi.y) / 2
sc = bpy.context.scene
sc.render.engine = 'BLENDER_WORKBENCH'
sh = sc.display.shading; sh.light = 'STUDIO'; sh.color_type = 'TEXTURE'; sh.show_cavity = True
sc.world = bpy.data.worlds.new("w"); sc.world.color = (0.13, 0.12, 0.16)
sc.render.resolution_x, sc.render.resolution_y = 700, 900
cam = bpy.data.objects.new("c", bpy.data.cameras.new("c")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = 'ORTHO'
views = [("face", 0, H * 0.58, H * 1.0, 0), ("trois_quarts", 35, H * 0.5, H * 1.15, 0),
         ("visage", 15, H * 0.9, H * 0.22, 0)]
import os
base = out[:-4]
for name, az, zc, size, _ in views:
    a = math.radians(az)
    # le héros regarde vers -Y (glTF → Blender : -Y avant)
    d = Vector((math.sin(a), -math.cos(a), 0))
    cam.location = Vector((cx, cy, lo.z + zc)) + d * 6
    cam.rotation_euler = (math.radians(90), 0, math.radians(az))
    cam.data.ortho_scale = size
    sc.render.filepath = f"{base}_{name}.png"
    bpy.ops.render.render(write_still=True)
