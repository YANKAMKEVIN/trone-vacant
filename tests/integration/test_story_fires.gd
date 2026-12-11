extends GutTest
## Feux d'histoire ([StoryFires]) : la Forge du sommet reste froide jusqu'à ce que Ngando la
## rallume (chapitre 2, étape 5), prend sous les yeux du joueur quand le récit pose le drapeau,
## et reste allumée aux visites suivantes (anciennes parties : `deblocage.feu` suffit).


func _place(flags: Dictionary) -> Place:
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/chapitre2.json"))
	state.place = "forge_sommet"
	state.position = Vector3.ZERO
	state.flags.erase("forge.allumee")
	state.flags.erase("deblocage.feu")
	state.flags.merge(flags, true)
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	return place


func _fires(place: Place) -> StoryFires:
	return place.get_node_or_null("FeuxRecit") as StoryFires


func test_forge_is_cold_before_ngando() -> void:
	var place := await _place({})
	assert_not_null(_fires(place), "la Forge a ses feux d'histoire")
	assert_eq(_fires(place).lit_ids(), [], "fourneau froid avant le rallumage")


func test_forge_lights_up_when_the_story_sets_the_flag() -> void:
	var place := await _place({})
	place.state.flags["forge.allumee"] = true
	await wait_seconds(StoryFires.POLL * 2.0)
	assert_eq(_fires(place).lit_ids(), ["fourneau"], "le feu prend pendant la scène")
	var light := _fires(place).find_child("Lumiere", true, false) as OmniLight3D
	assert_lt(light.light_energy, 4.0, "la lumière monte au lieu d'apparaître d'un coup")


func test_forge_stays_lit_for_an_older_save() -> void:
	var place := await _place({"deblocage.feu": true})
	assert_eq(_fires(place).lit_ids(), ["fourneau"], "partie d'avant le drapeau : forge allumée")


func test_the_scene_sets_the_flag_before_the_first_line_after_the_fire() -> void:
	var scene: Dictionary = DataFile.load_dict("res://data/recit/scenes/ch2_05_feu.json")
	var poses := []
	for step: Dictionary in scene.etapes:
		if step.has("pose"):
			poses.append_array(step.pose.keys())
	assert_has(poses, "forge.allumee")
	assert_eq(poses.find("forge.allumee"), 0, "le feu prend avant l'imprégnation")


func test_a_place_without_story_fires_has_none() -> void:
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/chapitre2.json"))
	state.place = "cretes"
	state.position = Vector3.ZERO
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(2)
	assert_null(place.get_node_or_null("FeuxRecit"))
