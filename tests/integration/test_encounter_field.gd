extends GutTest
## Le combat sur place : les gardes montent la garde dans la salle, le guet lance le combat dans
## le lieu, et la fin du combat rend la main à l'exploration (drapeau, expérience et sauvegarde en
## victoire, répit en fuite, retour à la sauvegarde en défaite).

var place: Place
var field: EncounterField


func _place(start: String = "salle_du_trone_combat") -> void:
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/%s.json" % start))
	place = Place.create(state)
	add_child_autofree(place)
	field = place.get_node("Rencontres")
	field.autoplay = true


func after_each() -> void:
	Engine.time_scale = 1.0


func test_guards_stand_only_when_the_place_allows_it() -> void:
	_place("salle_du_trone")
	assert_eq(field.guards.size(), 0, "salle du socle : personne (captures et bot inchangés)")
	place.queue_free()
	_place()
	assert_eq(field.guards.size(), 1)
	var figures: Array = field.guards[0]["figures"]
	assert_eq(figures.size(), 3, "les trois ennemis de la rencontre sont visibles")
	for f: Node3D in figures:
		assert_true(absf(f.position.x) < 6.2 and absf(f.position.z) < 12.0, "dans la salle : %s" % f.position)


func test_a_won_guard_never_comes_back() -> void:
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/salle_du_trone_combat.json"))
	state.flags[EncounterField.flag_of("gardes_nef")] = true
	place = Place.create(state)
	add_child_autofree(place)
	assert_eq((place.get_node("Rencontres") as EncounterField).guards.size(), 0)


func test_fight_happens_on_site_then_exploration_resumes() -> void:
	_place()
	watch_signals(field)
	watch_signals(place)
	field.engage(field.guards[0], "avantage")
	assert_true(field.busy)
	assert_false(place.player.visible, "Kamé s'efface : son double combat sur le terrain")
	assert_false((place.stick.get_parent() as CanvasLayer).visible, "pas de joystick en combat")
	assert_true(field.battle_scene.stage.camera.current, "caméra du combat")
	assert_null(field.battle_scene.get_node_or_null("Scene/WorldEnvironment"), "la lumière du lieu")
	assert_eq(field.battle_scene.battle.opening, "avantage")
	for i in 4000:
		if get_signal_emit_count(field, "resolved") > 0:
			break
		await wait_physics_frames(2)
	assert_signal_emitted(field, "resolved")
	var outcome: String = get_signal_parameters(field, "resolved")[1]
	assert_eq(outcome, "victoire", "graine fixe du bot, avantage")
	assert_true(place.state.flags.get("combat.gardes_nef", false))
	assert_signal_emitted_with_parameters(place, "flag_set", ["combat.gardes_nef"])
	assert_eq(field.guards.size(), 0)
	assert_false(field.busy)
	assert_true(place.player.visible)
	assert_true(place.camera_rig.camera.current, "la caméra de l'exploration revient")
	assert_eq(Engine.time_scale, 1.0, "aucun ralenti ne reste")
	var lines: Array = field.last_results.get("progression", [])
	assert_eq(lines.size(), place.state.party.member_count(), "toute l'équipe gagne l'expérience")
	assert_gt(int(field.last_results.get("experience", 0)), 0)
	assert_gt(PartyProgress.new().xp(place.state.party, "kame"), Progression.shared().xp_for(3),
		"l'expérience reste dans la partie")


func test_fleeing_leaves_the_guards_with_a_respite() -> void:
	_place()
	var g: Dictionary = field.guards[0]
	field.engage(g, "normal")
	field.battle_scene.finished.emit({"resultat": "fuite"})
	assert_eq(field.guards.size(), 1)
	assert_true((g["figures"][0] as Node3D).visible)
	assert_gt(float(g["repit"]), 0.0)
	assert_false(place.state.flags.has("combat.gardes_nef"))
	place.player.global_position = Vector3(2.9, 0, 3.0)
	await wait_physics_frames(3)
	assert_false(field.busy, "pas de nouveau combat pendant le répit")


func test_defeat_goes_back_to_the_last_save() -> void:
	_place()
	var calls := [0]
	field.on_defeat = func() -> void: calls[0] += 1
	field.engage(field.guards[0], "embuscade")
	field.battle_scene.finished.emit({"resultat": "defaite"})
	assert_eq(calls[0], 1)
	assert_false(place.state.flags.has("combat.gardes_nef"))


func test_story_mode_defeat_resumes_on_site_without_reloading() -> void:
	_place()
	var calls := [0]
	field.on_defeat = func() -> void: calls[0] += 1
	watch_signals(field)
	var g: Dictionary = field.guards[0]
	field.engage(g, "normal")
	field.battle_scene.finished.emit({"resultat": "defaite", "difficulte": "histoire"})
	assert_eq(calls[0], 0, "mode histoire : pas de retour à la sauvegarde")
	assert_signal_emitted_with_parameters(field, "resolved", ["gardes_nef", "defaite"])
	assert_false(field.busy, "l'exploration reprend sur place")
	assert_true((g["figures"][0] as Node3D).visible, "les gardes restent, comme après une fuite")
	assert_gt(float(g["repit"]), 0.0)
	assert_false(place.state.flags.has("combat.gardes_nef"))


func test_story_mode_defeat_relaunches_a_story_fight() -> void:
	_place()
	field.on_defeat = func() -> void: fail_test("mode histoire : pas de rechargement")
	place.story.combat.start({"evenement": "combat", "groupe": "gardes_nef"})
	var first := field.battle_scene
	assert_not_null(first)
	var first_id := first.get_instance_id()
	first.finished.emit({"resultat": "defaite", "difficulte": "histoire"})
	await wait_process_frames(2)
	assert_true(field.busy, "le même combat se relance")
	assert_not_null(field.battle_scene)
	assert_ne(field.battle_scene.get_instance_id(), first_id)


func test_walking_into_sight_starts_the_fight() -> void:
	_place()
	watch_signals(field)
	place.player.global_position = Vector3(0, 0, 6.5)
	place.player.set_facing(0.0)
	await wait_physics_frames(3)
	assert_signal_emitted(field, "engaged")
	assert_eq(get_signal_parameters(field, "engaged")[1], "normal", "vu de face")


func test_bot_retries_a_lost_fight_with_another_draw() -> void:
	_place()
	EncounterField.bot_defeats.clear()
	field.on_defeat = func() -> void: pass
	var g: Dictionary = field.guards[0]
	field.engage(g, "normal")
	var first := field.battle_scene.battle.rng.seed
	field.battle_scene.finished.emit({"resultat": "defaite"})
	assert_eq(EncounterField.bot_defeats.get(String(g["rencontre"])), 1)
	field.busy = false
	field.engage(g, "normal")
	assert_ne(field.battle_scene.battle.rng.seed, first,
		"le bot recommence avec un autre tirage, sinon il perd à l'infini (chapitre 6, ennemis durcis)")
	EncounterField.bot_defeats.clear()


func test_narrative_bot_parries_real_fights_but_not_training() -> void:
	_place()
	field.bot_defense = "parade"
	field.engage(field.guards[0], "normal")
	assert_eq(field.battle_scene.bot_defense, "parade")
	var state := GameState.new()
	state.place = "cour_armes"
	var school := Place.create(state)
	add_child_autofree(school)
	var practice := school.get_node("Rencontres") as EncounterField
	practice.autoplay = true
	practice.bot_defense = "parade"
	practice.engage(practice.group("poteau"), "normal")
	assert_true(practice.battle_scene.battle.moments.training)
	assert_eq(practice.battle_scene.bot_defense, "")


func test_walking_texts_leave_the_screen_when_a_fight_starts() -> void:
	_place()
	var story := place.story
	story.banner.paused = false
	story.title.hide_now()
	story.banner.queue.clear()
	story.banner.announce_objective("Essai")
	story.banner._process(0.0)
	assert_not_null(story.banner.current, "l'objectif est à l'écran")
	story.subtitle.say("Tidiane", "Reste près de moi.", 5.0)
	field.engage(field.guards[0], "avantage")
	assert_false(story.subtitle.is_showing(), "le sous-titre s'efface")
	assert_null(story.banner.current, "l'objectif se range")
	assert_eq(story.banner.queue.size(), 1, "et reviendra après le combat")


func test_fog_is_lighter_during_a_fight_and_comes_back() -> void:
	_place()
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.fog_enabled = true
	world.environment.fog_density = 0.1
	place.add_child(world)
	field._set_exploring(false)
	assert_almost_eq(world.environment.fog_density, 0.1 * EncounterField.COMBAT_FOG_SHARE, 0.0001, "brume allégée en combat")
	field._set_exploring(true)
	assert_almost_eq(world.environment.fog_density, 0.1, 0.0001, "et rendue après")

