extends GutTest
## Le prologue dans les lieux : scène d'arrivée, voyage demandé, passage discret, personnages
## temporaires, titre final. Le bot (tools/bot.sh prologue) le joue de bout en bout en CI.


func after_each() -> void:
	Engine.time_scale = 1.0


func _place(place_id: String, flags: Dictionary, at := Vector3.ZERO) -> Place:
	var state := GameState.new()
	state.place = place_id
	state.position = at
	state.flags = flags
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	return place


func _read_to_end(place: Place, option := 0) -> void:
	var guard := 0
	while place.story.is_playing() and guard < 100:
		guard += 1
		if place.story.card.is_showing():
			# Le carton possède sa durée : un ancien double toucher ne peut plus le sauter.
			await wait_for_signal(place.story.card.done, 6.0)
		elif place.story.choices.visible:
			place.story.choices.tap(option)
			place.story.choices.tap(option)
		else:
			place.story.panel.tap()
			place.story.panel.tap()
		await wait_process_frames(1)


func test_arrival_scene_plays_and_shows_the_place_name() -> void:
	var place: Place = await _place("appartements_aube", {"eclairage": "fete", "prologue.en_cours": true},
		Vector3(0, 0, 5))
	assert_true(place.story.is_playing())
	assert_eq(place.story.runner.scene.id, "prologue_01")
	assert_true(place.story.title.is_showing())


## Bug du lot 2 : l'étape « lieu » finissait la scène sans demander le voyage.
func test_place_step_requests_the_travel() -> void:
	var place: Place = await _place("appartements_aube", {"eclairage": "fete", "prologue.en_cours": true,
		"prologue.manche": 3, "recit.prologue_01": true}, Vector3(0, 0, 5))
	var asked := []
	place.travel_requested.connect(func(step: Dictionary) -> void: asked.append(step))
	assert_true(place.story.play("prologue_01_lit"))
	await _read_to_end(place)
	assert_eq(asked.size(), 1)
	assert_eq(asked[0].get("lieu"), "grande_cour")
	assert_eq(asked[0].get("eclairage"), "fete")
	assert_false(place.story.is_playing())


func test_courtyard_has_people_to_talk_to() -> void:
	var place: Place = await _place("grande_cour", {"eclairage": "fete", "prologue.en_cours": true,
		"recit.prologue_02": true}, Vector3(0, 0, 9))
	assert_not_null(place.story.cast.member("bakary"), "Bakary se tient dans la cour")
	place.player.global_position = Vector3(-3.9, 0, 3.2)
	place.player.set_facing(PlayerMotor.facing_yaw(Vector2(-5, 2) - Vector2(-3.9, 3.2)))
	await wait_physics_frames(2)
	assert_eq(place.story.offered_id(), "bakary")
	assert_eq(place.story.button.verb, "PARLER")


func test_garden_scene_fights_the_soldiers_then_resumes() -> void:
	var place: Place = await _place("jardins_fleuve", {"eclairage": "nuit", "prologue.en_cours": true},
		Vector3(0, 0, 10))
	var field := place.get_node("Rencontres") as EncounterField
	field.autoplay = true
	assert_eq(field.guards.size(), 1, "deux soldats barrent la porte")
	assert_eq(place.story.runner.scene.id, "prologue_08")
	var guard := 0
	while not field.busy and guard < 20:
		guard += 1
		place.story.panel.tap()
		place.story.panel.tap()
		await wait_process_frames(1)
	assert_true(field.busy, "la scène lance le combat")
	assert_true(place.story.is_playing(), "la scène attend la fin du combat")
	Engine.time_scale = 8.0
	await wait_for_signal(field.resolved, 60.0)
	Engine.time_scale = 1.0
	assert_true(place.state.flags.get("combat.soldats_porte", false), "victoire")
	await _read_to_end(place)
	assert_true(place.state.flags.get("recit.prologue_08", false))


func test_missing_fight_resumes_the_scene() -> void:
	var place: Place = await _place("jardins_fleuve", {"eclairage": "nuit", "prologue.en_cours": true,
		"recit.prologue_08": true}, Vector3(0, 0, 10))
	place.story.combat.start({"evenement": "combat", "groupe": "personne"})
	assert_push_warning("introuvable")


func test_title_closes_the_prologue() -> void:
	var place: Place = await _place("portes_veilleuses", {"eclairage": "aube", "prologue.en_cours": true,
		"recit.prologue_09_arrivee": true}, Vector3(0, 0, 6))
	assert_true(place.story.play("prologue_09"))
	await _read_to_end(place)
	assert_true(place.state.flags.get("prologue.fini", false))
	assert_false(place.state.flags.get("prologue.en_cours", true))
	assert_true(place.story.title.is_showing())
	assert_eq(place.story.title.name_label.text, StoryDirector.GAME_TITLE.to_upper())


func test_corridor_guard_catches_and_hideout_is_offered() -> void:
	var place: Place = await _place("couloir_servantes", {"eclairage": "nuit", "prologue.en_cours": true,
		"recit.prologue_05": true}, Vector3(0, 0, 12.5))
	var field := place.get_node("Discretion") as StealthField
	assert_true(field.is_active())
	var caught := []
	field.caught.connect(func() -> void: caught.append(true))
	place.player.global_position = Vector3(1.5, 0, 5.6)
	place.player.set_facing(0.0)
	await wait_physics_frames(2)
	assert_eq(place.story.offered_id(), "cachette_A")
	assert_eq(place.story.button.verb, "SE CACHER")
	place.player.global_position = Vector3(0, 0, -5.5)
	await wait_physics_frames(2)
	assert_eq(caught.size(), 1, "devant le soldat : vu")
	assert_almost_eq(place.player.global_position.z, 12.5, 0.01, "retour au départ")


func test_passages_sleep_outside_the_prologue() -> void:
	var place: Place = await _place("couloir_servantes", {}, Vector3(0, 0, 12.5))
	var field := place.get_node("Discretion") as StealthField
	assert_false(field.is_active())
	assert_false(field.visible)


func test_cast_follows_the_story() -> void:
	var place: Place = await _place("appartements_aube", {"eclairage": "nuit", "prologue.en_cours": true},
		Vector3(0, 0, 4))
	await wait_process_frames(2)
	var fatou := place.story.cast.member("fatou_nuit")
	assert_not_null(fatou)
	assert_true(fatou.visible, "Fatou entre la nuit du drame")
	assert_not_null(fatou.get_node_or_null("fatou"), "avec son modèle 3D")
	assert_false(place.story.cast.member("alma_defi").visible, "pas Alma du soir de fête")
	assert_false(place.story.cast.member("nale_blessee").visible)
	await _read_to_end(place)
	assert_false(fatou.visible, "partie avec les jumeaux à la fin de la scène")


func test_corridor_guard_has_its_model() -> void:
	var place: Place = await _place("couloir_servantes", {"eclairage": "nuit", "prologue.en_cours": true,
		"recit.prologue_05": true}, Vector3(0, 0, 12.5))
	var field := place.get_node("Discretion") as StealthField
	assert_true(field.guards[0] is CharacterModel, "le soldat a le modèle du garde")


func test_the_gate_handoff_plays_alma_and_restores_kames_party() -> void:
	var previous := HeroNames.flags
	var forest: Place = await _place("foret_fleuve", {"eclairage": "nuit", "prologue.en_cours": true,
		"recit.prologue_08_foret": true, "prologue.foret_traversee": true}, Vector3(-4.5, 0, -12))
	forest.state.party.add_item("tonique", 2)
	forest.state.party.add_cauris(37)
	var before := forest.state.party.to_dict()
	var travels := []
	forest.travel_requested.connect(func(step: Dictionary) -> void: travels.append(step))
	assert_true(forest.story.play("prologue_08_fleuve"))
	await _drive_handoff(forest)
	assert_eq(travels.size(), 1)
	assert_eq(forest.state.flags.get("heros"), "sika")
	assert_eq(HeroNames.name_of("sika", "Sika", forest.state.flags), "Alma", "elle n'est pas encore nommée Sika")
	var loaded := GameState.from_dict(JSON.parse_string(JSON.stringify(forest.state.to_dict())))
	loaded.place = "portes_veilleuses"
	loaded.position = Vector3(0, 0, -5.8)
	loaded.flags["recit.prologue_09_arrivee"] = true
	HeroNames.flags = loaded.flags
	var gates := Place.create(loaded)
	add_child_autofree(gates)
	await wait_physics_frames(5)
	assert_eq(gates.player.hero, "sika")
	assert_true(gates.player.model.model_path.contains("/alma/"), "le corps d'Alma, pas celui de Kamé")
	assert_eq(loaded.party.chief, "sika")
	assert_lt(gates.story.cast.member("fatou_portes").position.distance_to(gates.player.position), 3.0,
		"Fatou demande l'ouverture auprès de la porte, pas à l'autre bout de la cour")
	if not gates.story.is_playing(): gates.story.play("prologue_09")
	await _drive_handoff(gates)
	assert_eq(loaded.flags.get("heros"), "kame")
	HeroSwitch.sync(loaded)
	assert_eq(loaded.party.to_dict(), before, "Kamé reprend son sac, ses Cauris et son équipe")
	assert_eq(HeroNames.name_of("sika", "Sika", loaded.flags), "Sika", "le nom donné par Aya reste ensuite secret à Kamé")
	HeroNames.flags = previous


func _drive_handoff(place: Place) -> void:
	for turn in 150:
		if not place.story.is_playing(): return
		if place.story.card.is_showing():
			await wait_for_signal(place.story.card.done, 6.0)
		else:
			place.story.panel.tap()
			place.story.panel.tap()
		place.story._process(1.0)
		await wait_process_frames(1)
