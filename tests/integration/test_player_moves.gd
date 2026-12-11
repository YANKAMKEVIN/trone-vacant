extends GutTest
## Arrêt et demi-tour joués par les clips Mixamo en course ([PlayerMoves]), dans le banc des
## gestes (allée libre au sud, z = 8).


func _place() -> Place:
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/banc_gestes.json"))
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	place.player.camera_yaw = 0.0
	place.player.global_position = Vector3(-10, 0, 8)
	return place


## Fait courir Kamé vers +x (joystick à droite, caméra au nord) pendant [param seconds] s.
func _run_east(hero: Player, seconds: float) -> void:
	hero.forced_run = true
	hero.forced_input = Vector2(1, 0)
	await wait_seconds(seconds)


func test_the_run_ends_on_its_stop_clip() -> void:
	var place: Place = await _place()
	var hero := place.player
	await _run_east(hero, 1.2)
	var released_at := hero.global_position.x
	hero.forced_input = Vector2.ZERO
	await wait_physics_frames(6)
	assert_true(hero.moves.active(), "l'arrêt joué")
	assert_eq(hero.model.clip_playing, "arret_course")
	await wait_seconds(1.0)
	assert_false(hero.moves.active(), "arrêt fini")
	assert_eq(hero.model.clip_weight, 0.0, "le repos reprend")
	# Pas plus loin que le freinage de la course (v² / 2a ≈ 0,35 m) : dans le couloir des
	# servantes, un arrêt plus long sortait Kamé de sa cachette sous les yeux d'un garde (bot).
	var slide := hero.global_position.x - released_at
	var braking := pow(hero.motor.run_speed, 2) / (2.0 * hero.motor.deceleration)
	assert_between(slide, braking * 0.6, braking + 0.2, "il s'arrête sur son dernier pas (%.2f m)" % slide)
	assert_lt(hero.ground_speed(), 0.05, "immobile")


func test_pushing_again_cuts_the_stop() -> void:
	var place: Place = await _place()
	var hero := place.player
	await _run_east(hero, 1.2)
	hero.forced_input = Vector2.ZERO
	await wait_physics_frames(6)
	assert_true(hero.moves.active())
	hero.forced_input = Vector2(1, 0)
	await wait_physics_frames(2)
	assert_false(hero.moves.active(), "le joystick reprend la main tout de suite")
	await wait_seconds(0.3)
	assert_eq(hero.model.clip_weight, 0.0, "fondu de sortie fini")
	assert_gt(hero.ground_speed(), 2.0, "il repart")


func test_pulling_back_plays_the_half_turn() -> void:
	var place: Place = await _place()
	var hero := place.player
	await _run_east(hero, 1.2)
	var facing_east := hero.facing
	hero.forced_input = Vector2(-1, 0)
	await wait_physics_frames(4)
	assert_true(hero.moves.active(), "le demi-tour joué")
	assert_eq(hero.model.clip_playing, "demi_tour_course")
	assert_almost_eq(hero.facing, facing_east, 0.01, "le corps tourne dans le clip, pas d'un coup")
	await wait_seconds(0.8)
	assert_false(hero.moves.active())
	assert_almost_eq(absf(wrapf(hero.facing - facing_east, -PI, PI)), PI, 0.05, "il regarde vers l'ouest")
	await wait_seconds(0.4)
	assert_lt(hero.velocity.x, -2.0, "il court vers l'ouest")
