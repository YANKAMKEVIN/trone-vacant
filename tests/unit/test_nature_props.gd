extends GutTest
## Objets libres de assets/decor/nature/ (Quaternius, CC0 ; tools/assets/nature_quaternius.py) :
## chaque modèle se pose comme un objet peint, reste léger pour le mobile et partage ses textures.

const DIR := "res://assets/decor/nature/"
## Budget [D] d'un arbre de décor répété plusieurs fois dans un lieu.
const MAX_TRIANGLES := 8000


func _models() -> PackedStringArray:
	var found := PackedStringArray()
	for name in DirAccess.get_files_at(DIR):
		if name.ends_with(".gltf"):
			found.append(DIR + name)
	return found


func test_models_are_present() -> void:
	assert_gte(_models().size(), 12, "trois arbres morts (lot 1), herbe sèche, buisson, fougère, plante large (lot 2), champignon (lot 3), buisson fleuri, deux touffes de fleurs, herbe verte (lot 4)")


func test_each_model_places_at_its_height_and_stays_light() -> void:
	for path in _models():
		var body := PropPlacer.place({"id": "essai", "model": path, "position": [2.0, 0.0, -3.0],
			"height": 7.0, "collider": "cylinder", "collider_scale": 0.2, "tint": "6a605a"})
		assert_not_null(body, path)
		if body == null:
			continue
		var size: Vector3 = body.get_meta("size")
		assert_almost_eq(size.y, 7.0, 0.01, "%s : hauteur demandée" % path)
		var triangles := 0
		var textured := false
		for mesh: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
			for surface in mesh.mesh.get_surface_count():
				var arrays := mesh.mesh.surface_get_arrays(surface)
				var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
				triangles += indices.size() / 3
				var material := mesh.get_active_material(surface) as BaseMaterial3D
				if material != null and material.albedo_texture != null:
					textured = true
		assert_lte(triangles, MAX_TRIANGLES, "%s : %d triangles" % [path, triangles])
		assert_true(textured, "%s : texture peinte" % path)
		body.free()


func test_textures_are_shared_not_duplicated() -> void:
	var images := 0
	for name in DirAccess.get_files_at(DIR + "textures/"):
		if name.ends_with(".jpg") or name.ends_with(".png"):
			images += 1
	assert_eq(images, 9, "écorce et sa normale, herbe sèche, feuillage sec, feuillage de sous-bois, champignons, fleurs, feuillage du buisson fleuri, herbe verte : partagés par tous les modèles")
	for name in DirAccess.get_files_at(DIR):
		assert_false(name.ends_with(".jpg") or name.ends_with(".png"),
			"aucune texture extraite à côté d'un modèle : %s" % name)
