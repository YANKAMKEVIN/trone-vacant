extends GutTest
## Le récit dans un lieu : scène jouée avec les écrans de la bible UI/UX, commandes coupées,
## plan sur l'épaule, choix gardé dans la partie, bouton contextuel près d'un déclencheur.

var place: Place


func before_each() -> void:
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/salle_du_trone.json"))
	place = Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(2)


func _tap_screen(target: Control, at: Vector2) -> void:
	for pressed in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = at
		event.pressed = pressed
		target._gui_input(event)


func test_scene_shows_the_speaker_and_stops_exploration() -> void:
	assert_true(place.story.play("essai_cache_cache"))
	assert_true(place.story.panel.visible)
	assert_eq(place.story.panel.speaker_label.text, "ALMA")
	assert_false(place.stick.visible, "le joystick disparaît pendant un dialogue")
	assert_false(place.stick.is_processing_input())
	assert_eq(place.player.forced_input, Vector2.ZERO, "Kamé ne bouge plus")
	assert_true(place.camera_rig.in_dialogue)
	assert_false(place.story.button.is_offered())


func test_tap_completes_the_line_then_advances() -> void:
	place.story.play("essai_cache_cache")
	var panel := place.story.panel
	await wait_process_frames(2)
	assert_false(panel.is_waiting(), "le texte s'écrit encore")
	var center := panel.size / 2.0
	_tap_screen(panel, center)
	assert_true(panel.is_waiting(), "un toucher achève la ligne")
	assert_eq(panel.speaker_label.text, "ALMA")
	_tap_screen(panel, center)
	assert_eq(panel.speaker_label.text, "KAMÉ", "un second toucher passe à la suite")


func test_choice_is_kept_in_the_save_and_exploration_returns() -> void:
	var finished := []
	place.story.scene_finished.connect(func(id: String) -> void: finished.append(id))
	place.story.play("essai_cache_cache")
	var guard := 0
	while place.story.is_playing() and guard < 50:
		guard += 1
		if place.story.choices.visible:
			assert_eq(place.story.choices.cards.size(), 2)
			place.story.choices.tap(1)
			assert_eq(place.story.choices.confirm.lit, 1, "le premier toucher allume la carte")
			place.story.choices.tap(1)
		else:
			place.story.panel.tap()
			place.story.panel.tap()
	assert_eq(finished, ["essai_cache_cache"])
	assert_eq(place.state.flags.get("essai.main"), "alma")
	assert_eq(place.state.flags.get("objectif"), "Trouver Alma dans ses trois cachettes.")
	assert_true(place.stick.visible)
	assert_eq(place.player.forced_input, Vector2.INF)
	assert_false(place.camera_rig.in_dialogue)
	assert_true(place.story.banner.is_busy(), "objectif et objet s'annoncent après le dialogue")


func test_cinematic_bars_slide_in_and_out() -> void:
	place.story.play("essai_chanson")
	assert_true(place.story.bars.shown)
	assert_gt(place.story.bars.top.size.y, 0.0)
	await wait_seconds(0.8)
	assert_eq(place.story.panel.speaker_label.text, "LE GRIOT")
	place.story.panel.tap()
	place.story.panel.tap()
	place.story.panel.tap()
	place.story.panel.tap()
	assert_false(place.story.is_playing())
	assert_false(place.story.bars.shown)


func test_context_button_appears_near_the_throne_facing_it() -> void:
	place.player.global_position = Vector3(0.0, 0.0, -6.4)
	place.player.set_facing(0.0)
	await wait_physics_frames(2)
	assert_eq(place.story.offered_id(), "trone")
	assert_true(place.story.button.is_offered())
	assert_eq(place.story.button.verb, "EXAMINER")
	place.player.set_facing(PI)
	await wait_physics_frames(2)
	assert_eq(place.story.offered_id(), "", "dos tourné : pas de bouton")


func test_pressing_the_context_button_plays_its_scene() -> void:
	place.player.global_position = Vector3(0.0, 0.0, -6.4)
	place.player.set_facing(0.0)
	await wait_physics_frames(2)
	_tap_screen(place.story.button, Vector2(10, 10))
	assert_true(place.story.is_playing())
	assert_eq(place.story.runner.scene.id, "essai_cache_cache")


func test_unknown_scene_is_refused() -> void:
	assert_false(place.story.play("nulle_part"))
	assert_push_error("Scène inconnue")
	assert_false(place.story.is_playing())


func test_bars_height_matches_cinema_ratio() -> void:
	assert_almost_eq(CinemaBars.bar_height(Vector2(2350, 1080), 2.35), 40.0, 0.01)
	assert_eq(CinemaBars.bar_height(Vector2(1000, 400), 2.35), 0.0)


func test_the_junction_notification_names_the_fallen_companion_in_both_languages() -> void:
	var language := I18n.language()
	place.state.flags["fin.etre_cher"] = "abena"
	for lang in ["fr", "en"]:
		I18n.set_language(lang)
		var catalog := StoryCatalog.shared()
		var notification: Dictionary = {}
		for step: Dictionary in catalog.scene("ch14_05_jonction").steps:
			if str(step.get("notification", "")).contains("{nom:"):
				notification = step.duplicate(true)
		assert_false(notification.is_empty())
		var scene_id: String = "qa_notification_nom_" + str(lang)
		catalog._scenes[scene_id] = StoryScene.from_data({
			"id":scene_id, "une_fois":false, "etapes":[notification, {"attendre":1.0}]})
		place.story.catalog = catalog
		place.story.banner.queue.clear()
		assert_true(place.story.play(scene_id))
		assert_eq(place.story.banner.queue.size(), 1)
		if place.story.banner.queue.is_empty(): continue
		var text := str(place.story.banner.queue[0].texte)
		assert_true(text.begins_with("Abena"), "%s : le nom choisi par la partie est affiché" % lang)
		assert_false(text.contains("{nom:"), "aucun marqueur technique à l’écran")
		assert_true(text.contains("ne se relèvera pas" if lang == "fr" else "will not rise again"))
		place.story._end(false)
		catalog._scenes.erase(scene_id)
	I18n.set_language(language)
