extends GutTest

const MemoryFs := preload("res://tests/helpers/memory_file_system.gd")
var boot: Boot
var fs: MemoryFs


func before_each() -> void:
	fs = MemoryFs.new()
	boot = load("res://game/boot/boot.tscn").instantiate()
	boot.slot_override = "audit"
	add_child_autofree(boot)
	Saves.open("audit", fs)


func after_each() -> void:
	Saves.capture = Callable()
	Saves.open("partie")


func test_background_save_during_fade_keeps_destination_and_completed_scene() -> void:
	Saves.reset(GameState.new())
	boot.start_place()
	await wait_process_frames(2)
	Saves.state.flags["recit.avant_voyage"] = true
	boot.travel({"lieu": "grande_cour", "position": [0, 9]})
	Saves.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	var saved := Saves.system.read()
	assert_eq(saved.place, "grande_cour")
	assert_true(saved.flags.get("recit.avant_voyage", false))
	await wait_until(func() -> bool: return not boot.traveling, 5.0)
	assert_eq(boot.place.layout.id, "grande_cour")


func test_defeat_in_tower_never_saves_the_roof_stage() -> void:
	var state := Boot.debug_state("chapitre5_justice")
	state.place = "grand_grenier"
	state.flags["ch5.etape"] = "grenier"
	Saves.reset(state)
	boot.start_place()
	boot.place.story.triggers.clear()
	await wait_process_frames(2)
	Saves.save_now()
	var story := boot.place.story
	story.play("ch5_10_tour")
	for i in 30:
		if story._waiting_event:
			break
		story._next()
	var field := boot.place.get_node("Rencontres") as EncounterField
	var reloaded := [false]
	field.on_defeat = func() -> void: reloaded[0] = true
	assert_not_null(field.battle_scene)
	field.battle_scene.finished.emit({"resultat": "defaite"})
	assert_true(reloaded[0])
	var saved := Saves.system.read()
	assert_eq(saved.flags.get("ch5.etape"), "grenier")
	assert_false(saved.flags.get("recit.ch5_10_tour", false))
	assert_eq(state.flags.get("ch5.etape"), "grenier")


func test_arrival_resumes_a_scene_even_if_original_trigger_no_longer_matches() -> void:
	var state := GameState.new()
	state.place = "cour_novices"
	var scene := StoryCatalog.shared().scene("ch3_06_autel")
	var runner := StoryRunner.new(scene, state.flags, null, true)
	runner.start()
	while runner.current_kind() != "choix":
		runner.advance()
	runner.choose(0)
	Saves.reset(GameState.from_dict(state.to_dict()))
	boot.start_place()
	boot.place.story.triggers.clear()
	await wait_process_frames(3)
	assert_true(boot.place.story.is_playing())
	assert_eq(boot.place.story.runner.scene.id, scene.id)
	assert_eq(boot.place.state.flags.get("allegeance.ndeye"), 4)


func test_next_travel_requested_during_opening_fade_is_queued() -> void:
	Saves.reset(GameState.new())
	boot.start_place()
	await wait_process_frames(2)
	boot.travel({"lieu": "grande_cour", "position": [0, 9]})
	boot.travel({"lieu": "cour_armes", "position": [0, 7]})
	await wait_until(func() -> bool:
		return not boot.traveling and boot.place.layout.id == "cour_armes", 8.0)
	assert_eq(boot.place.layout.id, "cour_armes")
	assert_eq(Saves.system.read().place, "cour_armes")


func test_bot_verifies_the_committed_destination_during_a_fade() -> void:
	Saves.reset(GameState.new())
	boot.start_place()
	await wait_process_frames(2)
	boot.travel({"lieu": "grande_cour", "position": [0, 9]})
	var driver := BotDriver.new()
	driver.journey = BotJourney.from_data({"place": "salle_du_trone", "waypoints": []})
	driver.route = driver.journey.current()
	driver.route.status = BotRoute.Status.ARRIVED
	driver.place = boot.place
	driver.quit_on_finish = false
	add_child_autofree(driver)
	driver._finish()
	assert_true(driver.report.get("ok", false), str(driver.report))
	await wait_until(func() -> bool: return not boot.traveling, 5.0)
