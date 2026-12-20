extends GutTest
## Contrôle d'un aller-retour de sauvegarde ([SaveCheck]) : il voit ce qui diffère, jamais le bruit.


func _state() -> GameState:
	var state := GameState.new()
	state.place = "jardins_fleuve"
	state.position = Vector3(1.5, 0.0, -2.25)
	state.flags = {"recit.a": true, "n": 3}
	return state


func test_identical_state_has_no_difference() -> void:
	var live := _state().to_dict()
	assert_eq(SaveCheck.differences(live, live.duplicate(true)), [] as Array[String])


func test_disk_round_trip_is_identical() -> void:
	var fs := preload("res://tests/helpers/memory_file_system.gd").new()
	var system := SaveSystem.new("user://t.json", fs)
	var live := _state().to_dict()
	assert_eq(system.write(live), OK)
	assert_eq(SaveCheck.differences(live, system.read()), [] as Array[String])


func test_a_lost_flag_is_named() -> void:
	var live := _state().to_dict()
	var lost := _state()
	lost.flags.erase("recit.a")
	assert_eq(SaveCheck.differences(live, lost.to_dict()), ["flags"] as Array[String])


func test_several_differences_are_listed_sorted() -> void:
	var other := _state()
	other.place = "ailleurs"
	other.moment = "nuit"
	assert_eq(SaveCheck.differences(_state().to_dict(), other.to_dict()), ["moment", "place"] as Array[String])


func test_position_tolerates_float_noise_but_not_a_move() -> void:
	var near := _state()
	near.position += Vector3(0.0004, 0.0, 0.0)
	assert_eq(SaveCheck.differences(_state().to_dict(), near.to_dict()), [] as Array[String])
	var far := _state()
	far.position += Vector3(0.5, 0.0, 0.0)
	assert_eq(SaveCheck.differences(_state().to_dict(), far.to_dict()), ["position"] as Array[String])


func test_a_missing_key_is_a_difference() -> void:
	var live := _state().to_dict()
	var cut := live.duplicate(true)
	cut.erase("bestiaire")
	assert_eq(SaveCheck.differences(live, cut), ["bestiaire"] as Array[String])
	var broken := live.duplicate(true)
	broken["position"] = "x"
	assert_eq(SaveCheck.differences(live, broken), ["position"] as Array[String])
