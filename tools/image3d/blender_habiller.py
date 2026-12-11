"""Blender (sans fenêtre) : allège la forme Hunyuan3D, la colore par projection de l'image
préparée (RGB rempli, alpha = masque ; voir preparer.py) et exporte un GLB pour Godot.

Usage : blender -b -P blender_habiller.py -- forme.glb image_preparee.png sortie.glb TRIANGLES TEXTURE_PX [inverser]
"""
import os
import sys

import bmesh
import bpy
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import projection  # noqa: E402

a = sys.argv[sys.argv.index("--") + 1:]
forme, image, sortie, triangles, texture_px = a[0], a[1], a[2], int(a[3]), int(a[4])
inverser = len(a) > 5 and a[5] == "inverser"

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=forme)
obj = [o for o in bpy.context.scene.objects if o.type == "MESH"][0]
bpy.context.view_layer.objects.active = obj
dec = obj.modifiers.new("allegement", "DECIMATE")
dec.ratio = min(1.0, triangles / max(1, len(obj.data.polygons)))
bpy.ops.object.modifier_apply(modifier=dec.name)
obj.data.transform(obj.matrix_world)
obj.matrix_world.identity()
# Posé au sol (z = 0), centré : prêt à placer dans un lieu.
co = np.array([v.co[:] for v in obj.data.vertices])
centre = ((co[:, 0].min() + co[:, 0].max()) / 2, (co[:, 1].min() + co[:, 1].max()) / 2, co[:, 2].min())
for v in obj.data.vertices:
	v.co.x -= centre[0]; v.co.y -= centre[1]; v.co.z -= centre[2]

img = bpy.data.images.load(image)
w, h = img.size
px = np.array(img.pixels[:], dtype=np.float32).reshape(h, w, 4)
pas = max(1, h // 512)
masque = (px[::pas, ::pas, 3] > 0.5).tolist()
bords = projection.bords_par_ligne(masque)
hauteur = len(masque)
z0, z1, ext = projection.largeurs_par_tranche([(v.co.x, v.co.z) for v in obj.data.vertices])

bm = bmesh.new()
bm.from_mesh(obj.data)
couche = bm.loops.layers.uv.new("UV")
for f in bm.faces:
	for l in f.loops:
		l[couche].uv = projection.uv(l.vert.co.x, l.vert.co.z, z0, z1, ext, bords, hauteur, inverser)
bm.to_mesh(obj.data)
bm.free()

mat = bpy.data.materials.new("peint")
mat.use_nodes = True
bsdf = mat.node_tree.nodes["Principled BSDF"]
tex = mat.node_tree.nodes.new("ShaderNodeTexImage")
tex.image = img
mat.node_tree.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
bsdf.inputs["Roughness"].default_value = 0.85
obj.data.materials.clear()
obj.data.materials.append(mat)
for p in obj.data.polygons:
	p.use_smooth = True
if max(img.size) > texture_px:
	img.scale(texture_px, texture_px)
# L'alpha ne sert qu'au calage : le JPEG l'écarte, l'objet reste opaque.
bpy.ops.export_scene.gltf(filepath=sortie, export_format="GLB", export_image_format="JPEG",
	export_jpeg_quality=85, export_yup=True)
print(f"GLB écrit : {sortie} ({len(obj.data.polygons)} triangles, texture {texture_px} px)")
