extends GutTest


func test_round_trip() -> void:
	var state := GameState.new()
	state.place = "salle_du_trone"
	state.position = Vector3(1.5, 0.0, -7.25)
	state.yaw = 1.2
	state.play_time = 42.0
	state.flags = {"salle_du_trone.trone_approche": true}
	var copy := GameState.from_dict(SaveEnvelope.unwrap(SaveEnvelope.wrap(state.to_dict(), 1)).payload)
	assert_eq(copy.position, state.position)
	assert_almost_eq(copy.yaw, 1.2, 1e-9)
	assert_eq(copy.play_time, 42.0)
	assert_eq(copy.flags, state.flags)


func test_garbage_fields_fall_back_to_defaults() -> void:
	var state := GameState.from_dict({"place": 3, "position": [1, "x", 2], "yaw": "nord",
		"play_time": -5, "flags": []})
	assert_eq(state.place, GameState.DEFAULT_PLACE)
	assert_eq(state.position, Vector3.ZERO)
	assert_eq(state.yaw, 0.0)
	assert_eq(state.play_time, 0.0)
	assert_eq(state.flags, {})


func test_empty_dict_is_a_new_game() -> void:
	var state := GameState.from_dict({})
	assert_eq(state.place, GameState.DEFAULT_PLACE)
	assert_eq(state.flags, {})


func test_moment_round_trip_and_garbage() -> void:
	var state := GameState.new()
	state.moment = "nuit"
	assert_eq(GameState.from_dict(state.to_dict()).moment, "nuit")
	assert_eq(GameState.from_dict({"moment": 3}).moment, "", "mal typé : le moment du lieu")
	assert_eq(GameState.from_dict({}).moment, "")
