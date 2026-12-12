extends GutTest
## Premières minutes au banc du foyer ([CoachLayer]) : l'aide de la récolte sur le bouton PRENDRE,
## acquise en prenant ; celles du foyer (SE REPOSER) et de la forge (FORGER) ; l'Allégeance,
## acquise en ouvrant les Serments. Rien du prologue ici.

const FLAGS := {"prologue.fini": true, "deblocage.lance": true, "deblocage.sabre": true,
	"deblocage.objets": true}

var _aides_before: bool = true


func before_each() -> void:
	_aides_before = Settings.values.switch("aides")
	Settings.values.switches["aides"] = true
	Engine.time_scale = 4.0


func after_each() -> void:
	Settings.values.switches["aides"] = _aides_before
	Engine.time_scale = 1.0


func _place(flags: Dictionary, at: Vector3, look_at: Vector2) -> Place:
	var state := GameState.new()
	state.place = "banc_foyer"
	state.position = at
	state.flags = flags.duplicate()
	# Comme un départ direct : le carton du chapitre 1 ne s'impose pas (il cache les commandes).
	ChapterCards.mark_seen(state.flags)
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(2)
	place.player.set_facing(PlayerMotor.facing_yaw(look_at - Vector2(at.x, at.z)))
	await wait_physics_frames(3)
	return place


func _wait_for(place: Place, id: String, seconds: float) -> bool:
	var start := place.state.play_time
	while place.state.play_time - start < seconds:
		if place.coach.coach.current == id:
			return true
		await wait_physics_frames(5)
	return place.coach.coach.current == id


func test_harvest_hint_on_take_button_then_taking_learns_it() -> void:
	var place: Place = await _place(FLAGS, Vector3(-5.4, 0, 3.0), Vector2(-6.0, 3.0))
	assert_eq(place.story.offered_id(), "recolte.herbes_1")
	assert_true(await _wait_for(place, "recolte", 3.0), "l'aide de la récolte paraît")
	assert_true(place.story.act())
	await wait_physics_frames(3)
	assert_true(place.state.flags.get("aide.recolte", false))
	assert_false(place.state.flags.get("aide.foyer", false), "le foyer n'est pas appris en récoltant")


func test_hearth_hint_on_rest_button() -> void:
	var place: Place = await _place(FLAGS, Vector3(-3.0, 0, 1.3), Vector2(-3.0, 0.0))
	assert_eq(place.story.button.verb, "SE REPOSER")
	assert_true(await _wait_for(place, "foyer", 3.0), "l'aide du foyer paraît")
	assert_true(place.story.act())
	await wait_physics_frames(3)
	assert_true(place.state.flags.get("aide.foyer", false))


func test_forge_hint_on_forge_button() -> void:
	var place: Place = await _place(FLAGS, Vector3(4.6, 0, -0.6), Vector2(4.6, -2.0))
	assert_eq(place.story.button.verb, "FORGER")
	assert_true(await _wait_for(place, "forge", 3.0), "l'aide de la forge paraît")
	assert_true(place.story.act())
	await wait_physics_frames(3)
	assert_true(place.state.flags.get("aide.forge", false))


func test_allegiance_hint_on_the_menu_learned_by_the_oaths_screen() -> void:
	var flags := FLAGS.duplicate()
	flags["serments.ouverts"] = true
	var place: Place = await _place(flags, Vector3(0, 0, 6), Vector2(0, 7))
	assert_true(await _wait_for(place, "allegeance", 6.0), "l'aide de l'Allégeance paraît")
	place.coach._on_entry_opened("sac")
	await wait_physics_frames(2)
	assert_false(place.state.flags.get("aide.allegeance", false), "le sac n'apprend pas les Serments")
	place.coach._on_entry_opened("serments")
	await wait_physics_frames(2)
	assert_true(place.state.flags.get("aide.allegeance", false))


func test_no_allegiance_hint_before_the_oaths_open() -> void:
	var place: Place = await _place(FLAGS, Vector3(0, 0, 6), Vector2(0, 7))
	var start := place.state.play_time
	while place.state.play_time - start < 6.0:
		assert_ne(place.coach.coach.current, "allegeance")
		await wait_physics_frames(10)
