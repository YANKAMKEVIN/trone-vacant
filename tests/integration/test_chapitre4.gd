extends GutTest
## Le chapitre 4 (dossier 02, Sika à 19 ans) : ses lieux neufs (Kossa, le marais de la digue, la
## Chambre d'Aya) se chargent sous le climat de la Source, sont habillés, ne posent rien de
## solide sur un point de passage ni sur une place de combat, et tiennent le budget de chaque
## niveau graphique.

const PLACES: Array[String] = ["kossa", "digue_kossa", "chambre_aya"]
const BOT_PATH: String = "res://data/bot/chapitre4.json"


func after_each() -> void:
	Graphics.apply(Graphics.tiers.pick(OS.get_model_name(), false))


func _place(place_id: String, flags: Dictionary = {}) -> Place:
	var state := GameState.new()
	state.place = place_id
	state.position = RoomLayout.load_place(place_id).spawn
	state.flags = flags
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	return place


func test_places_are_in_the_source_climate() -> void:
	for id in PLACES:
		var place := await _place(id)
		assert_eq(str(place.climate.get("region", "")), "source", id)
		place.free()


## Kossa est un marais tant que la digue n'est pas réparée (Climats et milieux, milieu « kossa »).
func test_kossa_is_a_marsh_until_the_dike_is_mended() -> void:
	var place := await _place("kossa")
	assert_eq(str(place.climate.get("etat", "")), "marais")
	place.free()
	place = await _place("kossa", {"kossa.digue_reparee": true})
	assert_ne(str(place.climate.get("etat", "")), "marais")
	place.free()


func test_every_place_is_dressed() -> void:
	for id in PLACES:
		var place := await _place(id)
		var data := place.layout.data
		assert_eq(place.get_node("Salle/Objets").get_child_count(), data.get("props", []).size(),
			"%s : un objet par ligne" % id)
		assert_eq(place.get_node("Salle/Batisses").get_child_count(), data.get("batisses", []).size(),
			"%s : une bâtisse par ligne" % id)
		var floor_mesh := place.get_node("Salle/Sol").get_child(0) as MeshInstance3D
		var texture: Texture2D = floor_mesh.material_override.get("albedo_texture") \
			if floor_mesh.material_override is StandardMaterial3D \
			else (floor_mesh.material_override as ShaderMaterial).get_shader_parameter("flat_texture")
		assert_not_null(texture, "%s : le sol est peint" % id)
		place.free()


func test_the_marsh_is_a_traced_route() -> void:
	var layout := RoomLayout.load_place("digue_kossa")
	assert_not_null(layout.trail)
	assert_eq(layout.validate(), [] as Array[String])
	assert_eq(Finds.validate(layout.data), [] as Array[String])
	var roles := []
	for v in layout.trail.voies:
		roles.append(v.role)
	for role in ["principale", "raccourci", "cul_de_sac", "belvedere"]:
		assert_has(roles, role, "la digue a une voie %s" % role)


func test_nothing_solid_on_a_passage_point() -> void:
	for id in PLACES:
		var place := await _place(id)
		for shape in PlaceChecks.solid_shapes(place):
			for point in PlaceChecks.passage_points(id, BOT_PATH):
				assert_false(PlaceChecks.overlaps(shape, point, PlaceChecks.CLEARANCE),
					"%s : %s sur le point %s" % [id, shape.get_parent().name, point])
		place.free()


func test_battle_slots_are_clear() -> void:
	var checked := 0
	for id in PLACES:
		var slots := PlaceChecks.battle_slots(id)
		if slots.is_empty():
			continue
		var place := await _place(id)
		for shape in PlaceChecks.solid_shapes(place):
			for slot in slots:
				assert_false(PlaceChecks.overlaps(shape, slot.point, PlaceChecks.FIGHTER_RADIUS),
					"%s, %s : %s sur la place %s" % [id, slot.rencontre, shape.get_parent().name, slot.point])
		checked += slots.size()
		place.free()
	if checked == 0:
		pass_test("aucun terrain de combat posé pour l'instant")


func test_places_fit_every_tier_budget() -> void:
	var budget := PerfBudget.load_default()
	for id in PLACES:
		var state := GameState.new()
		state.place = id
		var place := Place.create(state)
		add_child_autofree(place)
		for tier in Graphics.tiers.order:
			Graphics.apply(tier)
			Graphics.apply_to_scene(place)
			var stats := SceneStats.collect(place)
			assert_eq(budget.overruns(tier, stats), [] as Array[String], "%s, %s : %s" % [id, tier, stats])
		place.free()
