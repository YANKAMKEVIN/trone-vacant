class_name EkondoWoodland
extends RefCounted
## Plan boisé hors des limites jouables : vrais volumes, partagé en deux lots.
## Les petites branches et ombres distantes sont omises pour garder le coût mobile borné.


static func build(spec: Dictionary, root: Node3D, material: Material, bark: Material) -> void:
	var grove := Node3D.new()
	grove.name = "BoisementLointain"
	root.add_child(grove)
	var kit := EkondoMesh.new(grove, {"Branches": bark, "Canopes": material})
	var transforms: Array[Transform3D] = []
	for index in (spec.arbres as Array).size():
		var p: Array = spec.arbres[index]
		var foot := Vector3(p[0], p[1], p[2])
		var height := float(spec.hauteurs[index])
		var fork := foot + Vector3(0.3, height * 0.55, 0.15)
		kit.put(EkondoForms.tube(PackedVector3Array([foot,
			foot.lerp(fork, 0.5) + Vector3(-0.15, 0, 0), fork]), 0.22, 0.07, 6),
			"Branches", Vector3.ZERO)
		var crowns: Array[Vector3] = []
		for side: int in [-1, 0, 1]:
			var crown := foot + Vector3(side * float(spec.rayon) * 0.45,
				height * (0.9 if side == 0 else 0.77), side * 0.5)
			crowns.append(crown)
			kit.put(EkondoForms.tube(PackedVector3Array([fork,
				fork.lerp(crown, 0.6) + Vector3.UP * 0.3, crown]), 0.075, 0.02, 5),
				"Branches", Vector3.ZERO)
		var layout := {"feuilles_par_houppier": spec.feuilles, "taille_feuille": spec.taille_feuille}
		transforms.append_array(EkondoVegetation.leaf_transforms(crowns, float(spec.rayon),
			layout, int(spec.graine) + index))
	EkondoBackdrop.details(spec, kit)
	kit.finish()
	# Le plan boisé sert au fond : ses branches ne doivent pas ombrer le duel.
	for mesh: MeshInstance3D in grove.find_children("*", "MeshInstance3D", true, false):
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	EkondoBackdrop.build(spec.reliefs, spec.surface_reliefs, grove)
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = EkondoVegetation.leaf_mesh()
	multi.instance_count = transforms.size()
	for index in transforms.size():
		multi.set_instance_transform(index, transforms[index])
		var color := Color(str(spec.couleur)) * (0.85 + float(index % 13) / 26.0)
		color.a = 1.0
		multi.set_instance_color(index, color)
	var leaves := MultiMeshInstance3D.new()
	leaves.name = "Feuillage"
	leaves.multimesh = multi
	leaves.material_override = material
	leaves.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	grove.add_child(leaves)
