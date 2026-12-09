extends GutTest
## Le bot squelette joue la salle du trône avec les vraies commandes, puis sauvegarde et relit.

const MemoryFs := preload("res://tests/helpers/memory_file_system.gd")


func after_each() -> void:
	Engine.time_scale = 1.0
	Saves.open("partie")


func test_bot_walks_to_the_throne_and_saves() -> void:
	var fs := MemoryFs.new()
	Saves.open("bot_test", fs)
	Saves.reset(Boot.debug_state("salle_du_trone"))
	var place := Place.create(Saves.state)
	add_child_autofree(place)
	Saves.capture = place.capture
	var driver := BotDriver.new()
	driver.quit_on_finish = false
	driver.setup("salle_du_trone", place)
	add_child_autofree(driver)
	Engine.time_scale = 4.0
	await wait_for_signal(driver.finished, 20.0)
	assert_eq(driver.report.get("problems"), [], str(driver.report))
	assert_true(driver.report.get("ok", false))
	assert_true(fs.files.has(Saves.slot_path("bot_test")), "partie écrite")
	var reread := GameState.from_dict(SaveSystem.new(Saves.slot_path("bot_test"), fs).read())
	assert_true(reread.flags.get("salle_du_trone.trone_approche", false))
	assert_true(reread.position.z < -7.0)
