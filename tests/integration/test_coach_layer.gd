extends GutTest
## Premières minutes dans un vrai lieu ([CoachLayer]) : l'aide se pose sur le joystick puis
## s'efface quand Kamé marche ; le pouce droit apprend la caméra ; le bouton d'action, le menu et
## la sauvegarde ; rien pendant une scène ; Réglages → Aides à l'écran coupe tout.

const START := {"eclairage": "fete", "prologue.en_cours": true, "prologue.manche": 1,
	"recit.prologue_01": true}

var _aides_before: bool = true


func before_each() -> void:
	_aides_before = Settings.values.switch("aides")
	Settings.values.switches["aides"] = true
	Engine.time_scale = 4.0


func after_each() -> void:
	Settings.values.switches["aides"] = _aides_before
	Engine.time_scale = 1.0


func _place(flags: Dictionary, at := Vector3(0, 0, 2)) -> Place:
	var state := GameState.new()
	state.place = "appartements_aube"
	state.position = at
	state.flags = flags.duplicate()
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	return place


## Attend que l'aide [param id] paraisse, au plus [param seconds] secondes de jeu (temps de la partie).
func _wait_for(place: Place, id: String, seconds: float) -> bool:
	var start := place.state.play_time
	while place.state.play_time - start < seconds:
		if place.coach.coach.current == id:
			return true
		await wait_physics_frames(5)
	return place.coach.coach.current == id


## Laisse passer [param seconds] secondes de jeu.
func _advance(place: Place, seconds: float) -> void:
	var start := place.state.play_time
	while place.state.play_time - start < seconds:
		await wait_physics_frames(5)


func test_place_has_the_coach_and_the_seal() -> void:
	var place: Place = await _place(START)
	assert_not_null(place.coach)
	assert_not_null(place.coach.view)
	assert_not_null(place.coach.seal)
	assert_true(place.coach.layer < 10, "sous le menu du royaume")


func test_walk_hint_sits_on_the_joystick_and_leaves_when_kame_walks() -> void:
	var place: Place = await _place(START)
	assert_true(await _wait_for(place, "marcher", 8.0), "l'aide de la marche paraît")
	var view := place.coach.view
	assert_true(view.is_showing())
	var stick := place.coach.anchor_rect("joystick")
	assert_true(stick.has_point(place.stick.rest_center()), "posée sur le joystick")
	assert_lt(view.bubble.position.y + view.bubble.size.y, stick.position.y + 1.0, "bulle au-dessus")
	assert_true(view.get_viewport_rect().encloses(view.bubble.get_global_rect()), "dans l'écran")
	place.player.forced_input = Vector2(0, 1)
	await _advance(place, 2.5)
	place.player.forced_input = Vector2.INF
	assert_true(place.state.flags.get("aide.marcher", false), "acquise et gardée dans la partie")
	assert_ne(place.coach.coach.current, "marcher")


func test_right_thumb_teaches_the_camera() -> void:
	var flags := START.duplicate()
	flags["aide.marcher"] = true
	var place: Place = await _place(flags)
	assert_true(await _wait_for(place, "regarder", 10.0), "l'aide de la caméra paraît")
	var screen := place.stick.size
	var touch := InputEventScreenTouch.new()
	touch.index = 1
	touch.pressed = true
	touch.position = Vector2(screen.x * 0.75, screen.y * 0.5)
	place.stick._input(touch)
	for i in 6:
		var drag := InputEventScreenDrag.new()
		drag.index = 1
		drag.position = touch.position + Vector2(40.0 * (i + 1), 0.0)
		drag.relative = Vector2(40.0, 0.0)
		place.stick._input(drag)
	await wait_physics_frames(3)
	assert_gt(place.stick.camera_turned, 1.2)
	assert_true(place.state.flags.get("aide.regarder", false))


func test_action_button_hint_then_acting_learns_it() -> void:
	var flags := START.duplicate()
	flags.merge({"aide.marcher": true, "aide.regarder": true})
	var place: Place = await _place(flags, Vector3(-3.5, 0, 4.4))
	place.player.set_facing(0.0)
	await wait_physics_frames(3)
	assert_eq(place.story.offered_id(), "coffre", "le coffre s'offre")
	assert_true(await _wait_for(place, "examiner", 4.0), "l'aide du bouton paraît")
	var button := place.coach.anchor_rect("action")
	assert_true(button.has_point(place.story.button.get_global_rect().get_center()))
	assert_lt(place.coach.view.bubble.get_global_rect().end.x, button.position.x + 1.0, "à gauche du bouton")
	assert_true(place.story.act())
	await wait_physics_frames(2)
	assert_true(place.state.flags.get("aide.examiner", false))
	assert_false(place.coach.view.is_showing() and place.coach.coach.current == "examiner",
		"rien pendant la scène")


func test_save_pulses_the_seal_and_explains_it_once() -> void:
	var flags := START.duplicate()
	flags.merge({"aide.marcher": true, "aide.regarder": true, "aide.examiner": true})
	var place: Place = await _place(flags)
	Saves.saved.emit(OK)
	assert_true(place.coach.seal.is_lit())
	assert_true(await _wait_for(place, "sauvegarde", 2.0))
	await _advance(place, 6.0)
	assert_true(place.state.flags.get("aide.sauvegarde", false), "lue jusqu'au bout")


func test_failed_save_leaves_the_seal_off() -> void:
	var place: Place = await _place(START)
	Saves.saved.emit(ERR_FILE_CANT_WRITE)
	assert_false(place.coach.seal.is_lit())


func test_opening_the_menu_learns_the_menu_hint() -> void:
	var flags := START.duplicate()
	flags["prologue.manche"] = 3
	flags.merge({"aide.marcher": true, "aide.regarder": true, "aide.examiner": true,
		"aide.sauvegarde": true, "aide.courir": true})
	var place: Place = await _place(flags)
	assert_true(await _wait_for(place, "menu", 8.0), "l'aide du menu paraît")
	place.coach._on_menu_opened()
	assert_true(place.state.flags.get("aide.menu", false))


func test_nothing_shows_during_a_scene() -> void:
	var place: Place = await _place(START)
	assert_true(await _wait_for(place, "marcher", 8.0))
	assert_true(place.story.play("prologue_01_coffre"))
	await wait_physics_frames(2)
	assert_true(place.coach.busy())
	assert_eq(place.coach.coach.current, "", "l'aide s'efface quand la scène commence")


func test_setting_off_shows_nothing() -> void:
	Settings.values.switches["aides"] = false
	var place: Place = await _place(START)
	await _advance(place, 8.0)
	assert_eq(place.coach.coach.current, "")
	assert_false(place.coach.view.is_showing())


func test_hints_are_over_once_the_prologue_is_done() -> void:
	var place: Place = await _place({"eclairage": "fete", "prologue.manche": 1, "prologue.fini": true})
	await _advance(place, 8.0)
	assert_eq(place.coach.coach.current, "")
