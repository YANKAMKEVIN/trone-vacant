"""Blender (sans fenêtre) : allège un GLB déjà texturé (TRELLIS, Hunyuan sur Kaggle) pour le mobile :
triangles ramenés au budget, textures au côté maximal, objet centré et posé au sol.

Usage : blender -b -P blender_alleger.py -- entree.glb sortie.glb TRIANGLES TEXTURE_PX
"""
import sys

import bpy
from mathutils import Vector

a = sys.argv[sys.argv.index("--") + 1:]
entree, sortie, triangles, texture_px = a[0], a[1], int(a[2]), int(a[3])
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=entree)
objets = [o for o in bpy.context.scene.objects if o.type == "MESH"]
total = sum(len(o.data.polygons) for o in objets)
for o in objets:
	bpy.context.view_layer.objects.active = o
	o.select_set(True)
	if total > triangles:
		d = o.modifiers.new("allegement", "DECIMATE")
		d.ratio = triangles / total
		bpy.ops.object.modifier_apply(modifier=d.name)
	o.data.transform(o.matrix_world)
	o.matrix_world.identity()
pts = [v.co for o in objets for v in o.data.vertices]
mn = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
mx = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
decal = Vector(((mn.x + mx.x) / 2, (mn.y + mx.y) / 2, mn.z))
for o in objets:
	for v in o.data.vertices:
		v.co -= decal
for img in bpy.data.images:
	if img.size[0] and max(img.size) > texture_px:
		img.scale(texture_px, texture_px)
bpy.ops.export_scene.gltf(filepath=sortie, export_format="GLB", export_image_format="JPEG",
	export_jpeg_quality=85, export_yup=True)
print(f"GLB écrit : {sortie} ({sum(len(o.data.polygons) for o in objets)} triangles)")
