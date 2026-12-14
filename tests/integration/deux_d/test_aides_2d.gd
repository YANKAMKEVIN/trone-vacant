extends GutTest
## Premières minutes du jeu 2D ([CoachLayer2D]) : les aides du prologue se posent sur les commandes
## et s'effacent quand le geste est fait ; jamais d'aide de caméra (elle est fixe).

const START := {"eclairage": "fete", "prologue.en_cours": true, "prologue.manche": 1, "recit.prologue_01": true}

var _aides_before: bool = true


func before_each() -> void:
	_aides_before = Settings.values.switch("aides")
	Settings.values.switches["aides"] = true
	Engine.time_scale = 4.0


func after_each() -> void:
	Settings.values.switches["aides"] = _aides_before
	Engine.time_scale = 1.0
	Audio.stop_music()
	Audio.current_music = ""


func _place(id: String, flags: Dictionary) -> Place2D:
	var state := GameState.new()
	state.place = id
	state.flags = flags.duplicate()
	var place := Place2D.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	return place


func _wait_for(place: Place2D, id: String, seconds: float) -> bool:
	var start := place.state.play_time
	while place.state.play_time - start < seconds:
		if place.coach.coach.current == id:
			return true
		await wait_physics_frames(5)
	return place.coach.coach.current == id


func test_walk_hint_sits_on_the_joystick_and_leaves_when_kame_walks() -> void:
	var place := await _place("appartements_aube", START)
	assert_true(await _wait_for(place, "marcher", 5.0), "l'aide de la marche paraît")
	assert_true(place.coach.view.is_showing())
	assert_almost_eq(place.coach.view.anchor.get_center().distance_to(place.stick.rest_center()), 0.0, 1.0, "posée sur le joystick")
	place.hero.position = place.layout.spawn
	for way: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.UP, Vector2.DOWN]:
		place.hero.forced_input = way
		await wait_physics_frames(30)
	assert_true(bool(place.state.flags.get("aide.marcher", false)), "marcher l'apprend")


func test_the_camera_hint_never_shows_and_running_follows_walking() -> void:
	var place := await _place("appartements_aube", START)
	var coach := place.coach.coach
	assert_eq(coach.hint("regarder"), {}, "la caméra est fixe en 2D")
	assert_eq(str(coach.hint("courir").get("apres", "")), "marcher")
	assert_eq(coach.validate(), [] as Array[String])
	var flags := START.duplicate()
	flags["prologue.manche"] = 2
	flags["aide.marcher"] = true
	var second := await _place("appartements_aube", flags)
	assert_true(await _wait_for(second, "courir", 8.0), "puis l'aide de la course")


func test_guards_teach_hiding() -> void:
	var place := await _place("couloir_servantes", {"eclairage": "nuit", "prologue.en_cours": true, "recit.prologue_05": true})
	if not place.coach.is_sneaking():
		place.stealth._show(true)
	assert_true(place.stealth.is_active(), "les gardes font leur ronde")
	assert_true(await _wait_for(place, "se_cacher", 6.0), "l'aide des cachettes paraît")


func test_hints_stay_silent_once_the_prologue_is_over_or_switched_off() -> void:
	var flags := START.duplicate()
	flags["prologue.fini"] = true
	var place := await _place("appartements_aube", flags)
	assert_false(await _wait_for(place, "marcher", 5.0))
	Settings.values.switches["aides"] = false
	var off := await _place("appartements_aube", START)
	assert_false(await _wait_for(off, "marcher", 5.0), "Réglages → Aides à l'écran")


func test_a_save_lights_the_seal() -> void:
	var place := await _place("appartements_aube", START)
	Saves.saved.emit(OK)
	await wait_frames(4)
	assert_gt(place.coach.seal.modulate.a, 0.0, "le sceau d'or s'allume")
