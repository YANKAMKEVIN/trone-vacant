"""Blender (sans fenêtre) : allège un GLB déjà texturé (TRELLIS, Hunyuan sur Kaggle) pour le mobile :
triangles ramenés au budget, textures au côté maximal, objet centré et posé au sol.

Une réduction forte (Hunyuan sort ~1 million de triangles sur un atlas très morcelé) détruit les
coutures d'UV : la texture se constelle de taches blanches. Au-delà de RATIO_CUISSON, on recalcule
donc des UV sur le modèle allégé et on y recuit la couleur du modèle d'origine (Cycles).

Usage : blender -b -P blender_alleger.py -- entree.glb sortie.glb TRIANGLES TEXTURE_PX
"""
import sys

import bpy
from mathutils import Vector

RATIO_CUISSON = 0.25  # sous ce ratio de triangles gardés, recuisson de la couleur


def materiau_cuit(texture_px: int):
	img = bpy.data.images.new("couleur_cuite", texture_px, texture_px)
	mat = bpy.data.materials.new("couleur_cuite")
	mat.use_nodes = True
	bsdf = mat.node_tree.nodes["Principled BSDF"]
	bsdf.inputs["Roughness"].default_value = 0.85
	tex = mat.node_tree.nodes.new("ShaderNodeTexImage")
	tex.image = img
	mat.node_tree.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
	mat.node_tree.nodes.active = tex  # cible de la cuisson
	return mat


def sans_metal(o) -> None:
	"""Une surface métallique cuit en noir dans la passe « diffuse » : métal à zéro sur l'original."""
	for m in o.data.materials:
		if m and m.use_nodes:
			for n in m.node_tree.nodes:
				if n.type == "BSDF_PRINCIPLED":
					for lien in list(n.inputs["Metallic"].links):
						m.node_tree.links.remove(lien)
					n.inputs["Metallic"].default_value = 0.0


def triangles_vises(o, ratio: float) -> float:
	"""Ratio à appliquer au maillage soudé pour garder le même nombre de faces qu'avant soudure."""
	return ratio * o["faces_avant"] / max(1, len(o.data.polygons))


def recuire(o, ratio: float, texture_px: int) -> None:
	o["faces_avant"] = len(o.data.polygons)
	haut = o.copy()
	haut.data = o.data.copy()
	bpy.context.scene.collection.objects.link(haut)
	sans_metal(haut)
	bpy.ops.object.select_all(action="DESELECT")
	o.select_set(True)
	bpy.context.view_layer.objects.active = o
	# Sommets dédoublés à chaque couture de l'atlas : on les soude, sinon la réduction bloque.
	bpy.ops.object.mode_set(mode="EDIT")
	bpy.ops.mesh.select_all(action="SELECT")
	bpy.ops.mesh.remove_doubles(threshold=1e-5 * max(o.dimensions))
	bpy.ops.object.mode_set(mode="OBJECT")
	d = o.modifiers.new("allegement", "DECIMATE")
	d.ratio = min(1.0, triangles_vises(o, ratio))
	bpy.ops.object.modifier_apply(modifier=d.name)
	bpy.ops.object.mode_set(mode="EDIT")
	bpy.ops.mesh.select_all(action="SELECT")
	bpy.ops.uv.smart_project(angle_limit=1.15, island_margin=0.004)
	bpy.ops.object.mode_set(mode="OBJECT")
	o.data.materials.clear()
	o.data.materials.append(materiau_cuit(texture_px))
	scene = bpy.context.scene
	scene.render.engine = "CYCLES"
	scene.cycles.samples = 1
	scene.cycles.device = "CPU"
	taille = max(o.dimensions)
	haut.select_set(True)
	bpy.ops.object.bake(type="DIFFUSE", pass_filter={"COLOR"}, use_selected_to_active=True,
		cage_extrusion=0.01 * taille, max_ray_distance=0.05 * taille, margin=8)
	bpy.data.objects.remove(haut, do_unlink=True)

a = sys.argv[sys.argv.index("--") + 1:]
entree, sortie, triangles, texture_px = a[0], a[1], int(a[2]), int(a[3])
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=entree)
objets = [o for o in bpy.context.scene.objects if o.type == "MESH"]
total = sum(len(o.data.polygons) for o in objets)
ratio = triangles / total
for o in objets:
	bpy.context.view_layer.objects.active = o
	o.select_set(True)
	if ratio < RATIO_CUISSON:
		recuire(o, ratio, texture_px)
	elif ratio < 1:
		d = o.modifiers.new("allegement", "DECIMATE")
		d.ratio = ratio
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
