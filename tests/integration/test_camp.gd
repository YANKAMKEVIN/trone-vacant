extends GutTest
## Le foyer, la forge et la récolte dans un lieu (banc d'essai `banc_foyer`) : PRENDRE au bouton
## contextuel, l'écran du foyer (repos, fabrication, attendre), l'écran de la forge, la scène qui
## reprend à la fermeture ; et le foyer du Refuge des Maîtres au chapitre 1.


func _state(place_id: String, at: Vector3) -> GameState:
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/banc_foyer.json"))
	state.place = place_id
	state.position = at
	return state


func _place(state: GameState) -> Place:
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	return place


func _face(place: Place, spot: Vector2) -> void:
	var at := Vector2(place.player.global_position.x, place.player.global_position.z)
	place.player.set_facing(PlayerMotor.facing_yaw(spot - at))
	await wait_physics_frames(2)


func test_every_point_is_offered_and_taken_once() -> void:
	var place: Place = await _place(_state("banc_foyer", Vector3(6.5, 0, 4.9)))
	await _face(place, Vector2(6.5, 4.0))
	assert_eq(place.story.offered_id(), "recolte.resine_1")
	assert_eq(place.story.button.verb, "PRENDRE")
	var before := place.state.party.count("resine_pin")
	assert_true(place.story.act())
	assert_eq(place.state.party.count("resine_pin"), before + 1)
	assert_false((place.camp.harvest.glints["resine_1"] as Node3D).visible, "le point s'éteint")
	assert_true(Harvest.is_taken(place.state, "banc_foyer", "resine_1"))
	await wait_physics_frames(2)
	assert_ne(place.story.offered_id(), "recolte.resine_1", "il n'est plus offert")


func test_taken_points_stay_dark_after_a_reload() -> void:
	var state := _state("banc_foyer", Vector3(0, 0, 6))
	state.harvested = {"banc_foyer": ["herbes_1"]}
	var place: Place = await _place(state)
	assert_false((place.camp.harvest.glints["herbes_1"] as Node3D).visible)
	assert_true((place.camp.harvest.glints["herbes_2"] as Node3D).visible)


func _open(place: Place, trigger: String, spot: Vector2) -> Control:
	await _face(place, spot)
	assert_eq(place.story.offered_id(), trigger)
	assert_true(place.story.act())
	await wait_process_frames(2)
	assert_true(place.camp.is_open(), "l'écran s'ouvre")
	assert_true(place.story.is_playing(), "la scène attend l'écran")
	return place.camp.screen


func test_the_hearth_rests_crafts_and_resumes_the_scene() -> void:
	var state := _state("banc_foyer", Vector3(-3, 0, 1.4))
	state.harvested = {"banc_foyer": ["herbes_1"]}
	state.party.add_item("herbes_altitude", 2)
	var place: Place = await _place(state)
	var screen: FoyerScreen = await _open(place, "foyer", Vector2(-3, 0))
	assert_not_null(screen.wait_button, "ATTENDRE en plein air")
	assert_false(screen.recipe_buttons["baume"].disabled)
	assert_true(screen.recipe_buttons["torche_resine"].disabled, "une résine ne suffit pas")
	screen.recipe_buttons["baume"].pressed.emit()
	assert_eq(place.state.party.count("baume"), 2)
	assert_eq(place.state.party.count("herbes_altitude"), 1)
	assert_true(screen.recipe_buttons["baume"].disabled, "la liste suit le sac")
	assert_eq(place.state.party.member_value("kame", "pv"), 80)
	screen.rest_button.pressed.emit()
	assert_null(place.state.party.member_value("kame", "pv"), "PV pleins")
	assert_eq(place.state.harvested, {}, "la récolte revient")
	screen.leave_button.pressed.emit()
	await wait_process_frames(3)
	assert_false(place.camp.is_open())
	assert_false(place.story.is_playing(), "la scène reprend et finit")


func test_waiting_rebuilds_the_place_at_the_next_moment() -> void:
	var place: Place = await _place(_state("banc_foyer", Vector3(-3, 0, 1.4)))
	var travels: Array = []
	place.travel_requested.connect(func(step: Dictionary) -> void: travels.append(step))
	var screen: FoyerScreen = await _open(place, "foyer", Vector2(-3, 0))
	screen.wait_button.pressed.emit()
	assert_eq(place.state.moment, "nuit", "le soir passe à la nuit")
	await wait_seconds(1.2)
	assert_eq(travels.size(), 1)
	assert_eq(travels[0].lieu, "banc_foyer")
	assert_eq(travels[0].moment, "nuit")
	assert_false(place.camp.is_open())


func test_the_forge_raises_a_weapon_rank() -> void:
	var state := _state("banc_foyer", Vector3(4.6, 0, -0.6))
	state.party.add_item("minerai_fer", 2)
	var place: Place = await _place(state)
	var screen: ForgeScreen = await _open(place, "forge", Vector2(4.6, -2.0))
	assert_has(screen.forge_buttons, "kame:lance")
	assert_has(screen.forge_buttons, "kame:sabre", "le sabre est ouvert sur le banc")
	assert_does_not_have(screen.forge_buttons, "kame:masse", "la masse attend Ngando")
	assert_false(screen.forge_buttons["kame:lance"].disabled)
	screen.forge_buttons["kame:lance"].pressed.emit()
	assert_eq(place.state.party.ranks("kame"), {"lance": 1})
	assert_eq(place.state.party.cauris, 140)
	assert_eq(place.state.party.count("minerai_fer"), 0)
	assert_true(screen.forge_buttons["kame:lance"].disabled, "la forge des Monts s'arrête au rang 1")
	assert_true(screen.forge_buttons["kame:sabre"].disabled, "plus de minerai")
	screen.leave_button.pressed.emit()
	await wait_process_frames(3)
	assert_false(place.story.is_playing())


func test_the_menu_button_hides_while_a_camp_screen_is_open() -> void:
	var place: Place = await _place(_state("banc_foyer", Vector3(-3, 0, 1.4)))
	var layer := MenuLayer.create(place)
	add_child_autofree(layer)
	await _open(place, "foyer", Vector2(-3, 0))
	await wait_process_frames(2)
	assert_true(layer.place_busy())
	assert_false(layer.button.visible)


func test_the_hearth_gives_mastery_points_back() -> void:
	var state := _state("banc_foyer", Vector3(-3, 0, 1.4))
	state.flags["deblocage.maitrise"] = true
	state.party.set_member_value("kame", "xp", 1080)
	state.party.set_mastery("kame", ["lance_1", "lance_2"] as Array[String])
	var place: Place = await _place(state)
	var screen: FoyerScreen = await _open(place, "foyer", Vector2(-3, 0))
	assert_not_null(screen.reset_button, "RÉPARTIR une fois la Maîtrise ouverte")
	screen.reset_button.pressed.emit()
	assert_eq(place.state.party.mastery("kame"), [] as Array[String])
	assert_string_contains(screen.message.text, "3 points")
	screen.leave_button.pressed.emit()
	await wait_process_frames(3)
