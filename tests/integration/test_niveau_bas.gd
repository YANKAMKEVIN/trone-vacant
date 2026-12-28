extends GutTest
## Niveau bas : corps allégés au chargement ([BodyLighter]), objets `<objet>_bas.glb` des lieux choisis, et la grande cour
## sous le budget avec tous les personnages que le récit y place.

var _tier: String


func before_each() -> void:
	_tier = Graphics.tier


func after_each() -> void:
	if _tier.is_empty():
		Graphics.tier = ""
	else:
		Graphics.apply(_tier)


func _body(id: String, tier: String) -> CharacterModel:
	Graphics.tier = tier
	var body := CharacterModel.create(id)
	add_child_autofree(body)
	return body


func _meshes(body: Node) -> Dictionary:
	var out := {}
	for node: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		out[str(node.name)] = node
	return out


func _triangles(node: Node) -> int:
	return int(SceneStats.collect(node).triangles)


func test_low_tier_shortens_bodies_and_keeps_everything_else() -> void:
	for id: String in ["kame", "alma_adulte", "seydou", "tidiane_adulte"]:
		var full := _body(id, "moyen")
		var light := _body(id, "bas")
		assert_lt(_triangles(light), _triangles(full) * 7 / 10, id)
		var before := _meshes(full)
		var after := _meshes(light)
		assert_eq(after.keys(), before.keys(), id)
		for part: String in before:
			var a: ArrayMesh = before[part].mesh
			var b: ArrayMesh = after[part].mesh
			assert_eq(b.get_surface_count(), a.get_surface_count(), part)
			for i in a.get_surface_count():
				assert_eq(b.surface_get_array_len(i), a.surface_get_array_len(i), "mêmes sommets : %s" % part)
				assert_eq(b.surface_get_format(i), a.surface_get_format(i), "mêmes UV, os et poids : %s" % part)
				assert_eq(b.surface_get_material(i), a.surface_get_material(i), part)
			assert_not_null(after[part].skin, part)
		assert_not_null(FaceLife.of(light) if FaceLife.of(full) != null else light, "le visage vit toujours : %s" % id)


func test_medium_and_high_tiers_keep_whole_bodies() -> void:
	for tier: String in ["moyen", "haut"]:
		var body := _body("seydou", tier)
		var raw: Node = (load(body.model_path) as PackedScene).instantiate()
		autofree(raw)
		assert_eq(_triangles(body), _triangles(raw), tier)


func test_griot_body_is_left_alone() -> void:
	assert_eq(_triangles(_body("sekou", "bas")), _triangles(_body("sekou", "moyen")))


func test_same_light_mesh_is_shared() -> void:
	var a := _meshes(_body("seydou", "bas"))
	var b := _meshes(_body("seydou", "bas"))
	for part: String in a:
		assert_same(a[part].mesh, b[part].mesh, part)


func test_choice_respects_gap_and_floor() -> void:
	var lods: Array = [0.01, _indices(6000), 0.02, _indices(3000), 0.5, _indices(300)]
	assert_eq(BodyLighter.choose(lods, 2, {"ecart_m": 0.03, "plancher": 1000}), 1)
	assert_eq(BodyLighter.choose(lods, 2, {"ecart_m": 0.03, "plancher": 4000}), 0)
	assert_eq(BodyLighter.choose(lods, 2, {"ecart_m": 0.001, "plancher": 0}), -1)
	assert_eq(BodyLighter.choose([], 2, {"ecart_m": 1.0}), -1)


func _indices(triangles: int) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(triangles * 6)
	return out


func test_low_objects_match_their_originals() -> void:
	for path: String in DataFile.load_dict("res://tools/assets/objets_bas.json").objets:
		var prop := {"id": "objet", "model": "res://" + path, "collider": "none"}
		Graphics.tier = "bas"
		var full := PropPlacer.place(prop)
		var light := PropPlacer.place(prop, true)
		autofree(full)
		autofree(light)
		assert_lt(_triangles(light), _triangles(full) / 2, path)
		var gap: Vector3 = (full.get_meta("size") - light.get_meta("size")).abs()
		assert_lt(gap.length(), (full.get_meta("size") as Vector3).length() * 0.05, "même taille : %s" % path)


func test_low_objects_only_where_listed_and_only_at_low_tier() -> void:
	Graphics.tier = "bas"
	assert_true(PropPlacer.lightened("grande_cour"))
	assert_false(PropPlacer.lightened("salle_du_trone"))
	assert_false(PropPlacer.lightened(""))
	for tier: String in ["moyen", "haut"]:
		Graphics.tier = tier
		assert_false(PropPlacer.lightened("grande_cour"), tier)


## Fête du prologue et couronnement : les deux moments les plus peuplés de la cour.
func test_court_with_its_people_fits_the_low_budget() -> void:
	var budget := int(DataFile.load_dict("res://data/perf/budget.json").tiers.bas.triangles)
	for moment: Array in [["fete", "prologue", 9], ["couronnement", "chapitre14", 3]]:
		Graphics.apply("bas")
		var start := DataFile.load_dict("res://data/debug_start/%s.json" % moment[1])
		start.place = "grande_cour"
		start.flags["eclairage"] = moment[0]
		if moment[0] == "couronnement":
			start.flags.merge({"ch14.palais": "epilogue", "fin.issue": "couronnement"}, true)
		var place := Place.create(GameState.from_dict(start))
		add_child_autofree(place)
		Graphics.apply_to_scene(place)
		await wait_physics_frames(4)
		var shown: Array = place.story.cast.members.filter(func(m: Dictionary) -> bool: return (m.body as Node3D).visible)
		assert_gte(shown.size(), int(moment[2]), "personne ne manque : %s" % moment[0])
		assert_lt(_triangles(place), budget, moment[0])
