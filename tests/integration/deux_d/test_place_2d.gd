extends GutTest
## Le lieu 2D ([Place2D]) : la même scène d'arrivée que le jeu 3D, le bouton contextuel près
## d'une cachette, la sauvegarde en mètres du récit, le voyage demandé.


func _place(flags: Dictionary) -> Place2D:
	var state := GameState.new()
	state.place = "appartements_aube"
	state.flags = flags
	var place := Place2D.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	return place


func _read_to_end(place: Place2D) -> void:
	var guard := 0
	while place.story.is_playing() and guard < 100:
		guard += 1
		if place.story.card.is_showing():
			# Attendre sa vraie fin, comme le jeu, au lieu de sauter l'événement au toucher.
			await wait_for_signal(place.story.card.done, 6.0)
		elif place.story.choices.visible:
			place.story.choices.tap(0)
			place.story.choices.tap(0)
		else:
			place.story.panel.tap()
			place.story.panel.tap()
		await wait_process_frames(1)


func test_arrival_scene_is_the_shared_story() -> void:
	var place := await _place({"eclairage": "fete", "prologue.en_cours": true})
	assert_true(place.story.is_playing())
	assert_eq(place.story.runner.scene.id, "prologue_01")
	assert_not_null(place.member("alma_defi"))
	assert_true(place.member("alma_defi").visible)


func test_hiding_spot_is_offered_near_the_chest() -> void:
	var place := await _place({"eclairage": "fete", "prologue.en_cours": true, "recit.prologue_01": true,
		"prologue.manche": 1})
	var chest: Dictionary = {}
	for t in place.story.triggers:
		if t.id == "coffre":
			chest = t
	var spot := place.layout.to_px(Vector2(chest.position[0], chest.position[1]))
	place.hero.position = spot + Vector2(150, 0)
	place.hero.set_facing(PlayerMotor.facing_yaw(Vector2(-1, 0)))
	await wait_physics_frames(3)
	assert_eq(place.story.offered_id(), "coffre")
	assert_true(place.story.act())
	await _read_to_end(place)
	assert_eq(place.state.flags.get("prologue.manche"), 2)


func test_capture_keeps_story_meters() -> void:
	var place := await _place({"eclairage": "fete", "recit.prologue_01": true})
	place.hero.position = Vector2(700, 600)
	var target := GameState.new()
	place.capture(target)
	assert_eq(target.place, "appartements_aube")
	var back := place.layout.to_px(Vector2(target.position.x, target.position.z))
	assert_almost_eq(back.x, 700.0, 0.01)
	assert_almost_eq(back.y, 600.0, 0.01)


func test_last_hiding_spot_asks_for_the_courtyard() -> void:
	var place := await _place({"eclairage": "fete", "prologue.en_cours": true, "recit.prologue_01": true,
		"prologue.manche": 3})
	var asked := []
	place.travel_requested.connect(func(step: Dictionary) -> void: asked.append(step))
	assert_true(place.story.play("prologue_01_lit"))
	await _read_to_end(place)
	assert_eq(asked.size(), 1)
	assert_eq(asked[0].get("lieu"), "grande_cour")


func test_hero_walks_with_the_stick_and_stops_at_walls() -> void:
	var place := await _place({"eclairage": "fete", "recit.prologue_01": true})
	var start := place.hero.position
	place.hero.forced_input = Vector2(0, 1)
	await wait_physics_frames(240)
	assert_lt(place.hero.position.y, start.y - 50.0, "il monte vers le haut de l'écran")
	assert_false(place.layout.blocked(place.hero.position), "jamais dans un mur")


func test_narrow_map_is_zoomed_to_fill_the_screen() -> void:
	var state := GameState.new()
	state.place = "sentier_brumes"
	state.flags = {"prologue.fini": true, "ch1.etape": "essai"}
	var place := Place2D.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	assert_eq(place.camera.zoom, Vector2(2, 2), "sentier : zoom de sa carte")
	var view := place.get_viewport_rect().size / 2.0
	var target := place.camera_target()
	assert_true(target.y >= view.y / 2.0 - 0.5 and target.y <= place.layout.size.y - view.y / 2.0 + 0.5,
		"la caméra ne montre pas au-delà de la carte")


func test_evening_tints_the_painting_by_its_moment() -> void:
	# Le récit ramène Kamé à l'École « le soir » sans éclairage nommé : la carte teinte par moment.
	for moment in ["", "soir"]:
		var state := GameState.new()
		state.place = "ecole_monts"
		state.moment = moment
		state.flags = {"prologue.fini": true, "ch1.etape": "marchand"}
		var place := Place2D.create(state)
		add_child_autofree(place)
		await wait_physics_frames(2)
		var tint := place.get_node_or_null("Eclairage") as CanvasModulate
		if moment.is_empty():
			assert_null(tint, "de jour : la peinture telle quelle")
		else:
			assert_not_null(tint, "le soir : teinte de la carte")
			assert_eq(tint.color, Color(str(place.layout.data.moments.soir)))


func test_hero_eases_in_and_does_not_tread_against_a_wall() -> void:
	var place := await _place({"eclairage": "fete", "recit.prologue_01": true})
	var hero := place.hero
	hero.velocity = Vector2.ZERO
	hero.forced_input = Vector2.RIGHT
	await wait_physics_frames(1)
	var first := (hero.velocity / place.layout.scale).length()
	assert_lt(first, Hero2D.WALK_M_S, "l'élan se prend : pas de vitesse pleine dès la première image")
	await wait_physics_frames(20)
	assert_almost_eq((hero.velocity / place.layout.scale).length(), Hero2D.WALK_M_S, 0.05)
	# Contre un mur : la poussée continue mais Kamé ne bouge plus, et ne piétine pas.
	for i in 400:
		await wait_physics_frames(1)
		if not hero.figure.walking:
			break
	assert_false(hero.figure.walking, "contre le mur, la planche s'arrête")


func test_aya_and_alma_scene_poses_do_not_leak_into_the_chapter4_room() -> void:
	var state := GameState.new()
	state.place = "chambre_aya"
	state.flags = {"chapitre1.fini":true, "ch4.etape":"chambre"}
	ChapterCards.mark_seen(state.flags)
	var place := Place2D.create(state)
	add_child_autofree(place)
	place.story.set_process(false)
	place.story.set_physics_process(false)
	await wait_physics_frames(3)
	place.story.runner = null
	place.refresh_cast()
	for id in ["aya_pardon", "alma_pardon"]:
		assert_false(place.member(id).visible, "%s reste hors de la visite du chapitre 4" % id)
	var scene := place.story.catalog.scene("ch12_aya_02_chambre")
	place.story.runner = StoryRunner.new(scene, state.flags)
	place.story.scene_started.emit(scene.id)
	for id in ["aya_pardon", "alma_pardon"]:
		assert_true(place.member(id).visible, "%s est présent pendant le pardon" % id)
	place.story.runner = null
	place.story.scene_finished.emit(scene.id)
	for id in ["aya_pardon", "alma_pardon"]:
		assert_false(place.member(id).visible, "%s cède la place après la scène" % id)
