extends GutTest
## Coiffures HD en mèches modélisées (lot B3 suite, `tools/assets/coiffure/coiffure_hd.py`,
## docs/tech/coiffure.md) : chaque héros réglé dans `data/personnages/coiffures.json` a sa
## coiffure HD (nœud `Coiffure`, dessous ras et mèches), habillée de la matière des cheveux avec
## contour et velours ramenés (`meches`) ; le corps et le visage gardent la charte normale.

const DATA: String = "res://data/personnages/coiffures.json"


func _heroes() -> Array[String]:
	var out: Array[String] = []
	for key: String in DataFile.load_dict(DATA):
		if not key.begins_with("_"):
			out.append(key)
	return out


func test_four_heroes_have_hd_hair() -> void:
	var heroes := _heroes()
	for id in ["kame_adulte", "alma_adulte", "sekou", "tidiane"]:
		assert_has(heroes, id, id + " : coiffure HD réglée")


func test_hd_hair_wears_strand_material() -> void:
	for id in _heroes():
		var body := CharacterModel.create(id)
		add_child_autofree(body)
		var found := false
		for mesh: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
			var is_hair := String(mesh.name) == SkinLook.HAIR_NODE
			found = found or is_hair
			if is_hair:
				assert_not_null(mesh.skin, id + " : la coiffure suit le squelette")
				assert_eq(mesh.mesh.get_surface_count(), 2, id + " : dessous ras et mèches")
			for surface in mesh.mesh.get_surface_count():
				var material := mesh.get_surface_override_material(surface) as ShaderMaterial
				assert_not_null(material, "%s : charte posée sur %s" % [id, mesh.name])
				if material == null:
					continue
				var value: Variant = material.get_shader_parameter("meches")
				var strands := 0.0 if value == null else float(value)
				assert_eq(strands, 1.0 if is_hair else 0.0, "%s : meches sur %s" % [id, mesh.name])
				if is_hair:
					assert_eq(material.get_shader_parameter("masque_peau"), SkinLook.hair_mask(),
						id + " : tout cheveux")
		assert_true(found, id + " : nœud Coiffure")


func test_hd_hair_material_is_recognised_by_name() -> void:
	var material := StandardMaterial3D.new()
	material.resource_name = "coiffure_ras"
	assert_true(SkinLook.is_hd_hair(material))
	material.resource_name = "peaumat"
	assert_false(SkinLook.is_hd_hair(material))
	assert_false(SkinLook.is_hd_hair(null))


func test_hair_budget_is_counted_apart() -> void:
	var classes: Dictionary = DataFile.load_dict("res://data/personnages/budget.json").classes
	for name in ["heros", "principal"]:
		assert_true(classes[name].has("coiffure"), name + " : budget de la coiffure")
		assert_gt(int(classes[name].coiffure.triangles), 0)
