class_name CharacterOutfit
extends RefCounted
## Habille autrement un corps partagé ([CharacterModel], champs `tenue` et `accessoires` de
## `modeles.json`) : une texture d'étoffes (tools/assets/tenue.py) et des pièces modelées dans Blender
## (tools/blender/coiffes.py) posées sur un os. Aucun corps en double dans l'application.

## Matière des pièces modelées ([KitWind]), chargée à l'usage : les outils lancés seuls (planche des peaux)
## compilent ce fichier avant que les autoloads n'existent.
const KIT: String = "res://game/world/kit_wind.gd"
const PIECES: String = "res://assets/personnages/variantes/acc_%s.glb"
const BONE: String = "mixamorig_%s"
## Le corps porte ces étoffes ; un visage ou une coiffure en pièce à part garde les siennes.
const APART: PackedStringArray = ["Visage", "Coiffure", "Buste"]


## Remplace la texture du corps de [param model], avant que la charte des peaux ne la lise.
static func dress(model: Node3D, cloth: Texture2D, head_ratio: float = 0.0) -> void:
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if String(mesh.name) in APART or mesh.mesh == null:
			continue
		for surface in mesh.mesh.get_surface_count():
			var source := mesh.get_active_material(surface) as BaseMaterial3D
			if source == null:
				continue
			var own := source.duplicate() as BaseMaterial3D
			own.albedo_texture = cloth
			if head_ratio > 0.0 and source.albedo_texture != null:
				var bounds := mesh.get_aabb()
				own.set_meta("tenue_origine", source.albedo_texture)
				own.set_meta("tete_origine_y", bounds.position.y + bounds.size.y * head_ratio)
			mesh.set_surface_override_material(surface, own)


## Pose chaque pièce sur son os. L'origine d'une pièce est cet os, en mètres et debout, quelle que
## soit la pose de liaison du squelette.
static func wear(body: CharacterModel, pieces: Array) -> void:
	if body.skeleton == null:
		return
	for spec: Dictionary in pieces:
		var bone := body.skeleton.find_bone(BONE % str(spec.os))
		if bone < 0:
			push_error("Os inconnu pour %s : %s" % [spec.piece, spec.os])
			continue
		var holder := BoneAttachment3D.new()
		holder.name = "Accessoire_" + str(spec.piece)
		body.skeleton.add_child(holder)
		holder.bone_idx = bone
		var piece := (load(PIECES % str(spec.piece)) as PackedScene).instantiate() as Node3D
		holder.add_child(piece)
		var frame := _relative(body.skeleton, body) * body.skeleton.get_bone_global_rest(bone)
		var shift: Array = spec.get("decalage", [0, 0, 0])
		# Un nombre, ou trois (largeur, hauteur, avant-arrière) pour épouser un crâne (ajuste_coiffes.py).
		var size: Variant = spec.get("taille", 1.0)
		var turn := Basis(Vector3.UP, PI).scaled(Vector3(size[0], size[1], size[2]) if size is Array
			else Vector3.ONE * float(size))
		piece.transform = frame.affine_inverse() \
			* Transform3D(turn, frame.origin + Vector3(shift[0], shift[1], shift[2]))
		for mesh: MeshInstance3D in piece.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = (load(KIT) as GDScript).call("material")
			mesh.set_layer_mask_value(CharacterModel.CHARACTER_LAYER, true)


## Transformation de [param node] dans le repère de son ancêtre [param root], hors de l'arbre aussi.
static func _relative(node: Node3D, root: Node3D) -> Transform3D:
	var out := Transform3D.IDENTITY
	var step := node
	while step != null and step != root:
		out = step.transform * out
		step = step.get_parent() as Node3D
	return out
