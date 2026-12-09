extends GutTest
## Autoload `Saves` : sauvegarde à la mise en arrière-plan, partie trop récente protégée.

const MemoryFs := preload("res://tests/helpers/memory_file_system.gd")

var fs: MemoryFs


func before_each() -> void:
	fs = MemoryFs.new()


func after_each() -> void:
	Saves.open("partie")


func test_new_slot_is_a_new_game() -> void:
	assert_eq(Saves.open("t", fs), ERR_FILE_NOT_FOUND)
	assert_true(Saves.can_write())
	assert_eq(Saves.state.place, GameState.DEFAULT_PLACE)


func test_background_saves_with_capture() -> void:
	Saves.open("t", fs)
	Saves.capture = func(state: GameState) -> void: state.play_time = 77.0
	Saves.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	var payload := SaveSystem.new(Saves.slot_path("t"), fs).read()
	assert_eq(payload.get("play_time"), 77.0)


func test_no_background_save_before_a_world_exists() -> void:
	Saves.open("t", fs)
	Saves.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	assert_false(fs.files.has(Saves.slot_path("t")))


func test_newer_game_is_never_overwritten() -> void:
	var newer := SaveEnvelope.wrap({"place": "ailleurs"}, SaveMigrations.CURRENT + 1)
	fs.files[Saves.slot_path("t")] = newer
	Saves.open("t", fs)
	assert_false(Saves.can_write())
	assert_eq(Saves.save_now(), ERR_LOCKED)
	assert_eq(fs.files[Saves.slot_path("t")], newer)


func test_reopen_restores_state() -> void:
	Saves.open("t", fs)
	Saves.state.flags["x"] = true
	Saves.state.position = Vector3(1, 0, -2)
	assert_eq(Saves.save_now(), OK)
	Saves.open("t", fs)
	assert_eq(Saves.state.flags, {"x": true})
	assert_eq(Saves.state.position, Vector3(1, 0, -2))
