extends GutTest
## Cinématiques jouées par-dessus un lieu ([CinematicGate]) : carton du chapitre qui commence à
## l'arrivée (une seule fois), commandes coupées pendant qu'il joue, PASSER au toucher, retour à
## l'exploration ; générique demandé par une scène ; données du générique.

var place: Place


func _place(flags: Dictionary) -> Place:
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/salle_du_trone.json"))
	state.flags.merge(flags, true)
	var p := Place.create(state)
	add_child_autofree(p)
	return p


func test_chapter_card_plays_on_arrival_and_stops_exploration() -> void:
	place = _place({"prologue.fini": true})
	await wait_physics_frames(3)
	assert_not_null(place.story.motion, "le carton du chapitre 1 joue à l'arrivée")
	assert_eq(place.story.motion.reel.id, "carton_chapitre1")
	assert_eq(place.state.flags.get(ChapterCards.FLAG), "chapitre1", "marqué vu dès le début")
	assert_eq(place.player.forced_input, Vector2.ZERO, "le héros attend")
	assert_false(place.stick.is_processing_input(), "joystick coupé")


func test_skip_returns_to_exploration_and_the_card_never_replays() -> void:
	place = _place({"prologue.fini": true})
	await wait_physics_frames(3)
	var player := place.story.motion
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	player._gui_input(touch)
	assert_true(player.skip_button.visible, "un toucher montre PASSER")
	player.skip_button.pressed.emit()
	await wait_for_signal(player.finished, 2.0)
	await wait_process_frames(2)
	assert_null(place.story.motion, "le carton est parti")
	assert_eq(place.player.forced_input, Vector2.INF, "le joueur reprend la main")
	assert_eq(ChapterCards.due(place.state.flags), "")


func test_no_card_inside_the_prologue() -> void:
	place = _place({})
	await wait_physics_frames(3)
	assert_null(place.story.motion)


func test_card_shows_map_then_title() -> void:
	place = _place({"prologue.fini": true, "chapitre1.fini": true, "chapitre2.fini": true,
		"chapitre3.fini": true, "ch5.etape": "col"})
	await wait_physics_frames(3)
	var player := place.story.motion
	assert_eq(player.reel.id, "carton_chapitre5")
	player.playing = false
	player.seek(3.0)
	assert_true(player.map_view.visible, "la carte du voyage")
	player.seek(player.reel.duration() - 2.0)
	assert_true(player.card_view.visible, "le titre gravé")
	assert_eq(player.card_view.title_text(), "La première province")


func test_scene_event_plays_the_credits_then_resumes() -> void:
	place = _place({})
	await wait_physics_frames(2)
	place.story._waiting_event = true
	place.story._on_event("motion", {"id": "generique"})
	await wait_process_frames(2)
	var player := place.story.motion
	assert_not_null(player, "le générique joue")
	assert_eq(player.reel.id, "generique")
	player.skip()
	await wait_for_signal(player.finished, 2.0)
	await wait_process_frames(2)
	assert_null(place.story.motion)
	assert_false(place.story._waiting_event, "la scène reprend")


func test_credits_data_is_valid() -> void:
	var reel := MotionReel.load_reel("generique")
	assert_eq(Array(reel.problems()), [])
	assert_lt(reel.duration(), MotionReel.MAX_DURATION_S)
	var all := ""
	for s in reel.shots:
		for c in MotionCards.cards_of(s):
			all += str(c.get("titre", "")) + " "
	assert_string_contains(all, "FluidR3_GM, Frank Wen (CC BY 3.0)", "mention CC BY obligatoire")
	assert_string_contains(all, "Godot Engine", "licence MIT de Godot")
	for f in ["couronnement", "exil", "prix_fort"]:
		var steps: Array = DataFile.load_dict("res://data/recit/scenes/ch14_palais_06_%s.json" % f).etapes
		assert_true(steps.any(func(s: Dictionary) -> bool: return s.get("evenement", "") == "motion"),
			"générique après la fin %s" % f)
