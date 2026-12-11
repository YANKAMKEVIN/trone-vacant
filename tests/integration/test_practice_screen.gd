extends GutTest


func after_each() -> void:
	get_tree().paused = false


func test_practice_runs_under_paused_settings_and_retry_replaces_world() -> void:
	var saved := Saves.state.to_dict().duplicate(true)
	var rendering := get_viewport().disable_3d
	var screen := SettingsScreen.create(false)
	add_child_autofree(screen)
	get_tree().paused = true
	screen._practice()
	await wait_process_frames(3)
	var practice := screen.practice
	practice.start("attaque")
	await wait_process_frames(3)
	assert_true(get_tree().paused)
	assert_null(practice.scene.party)
	assert_true(practice.scene.battle.moments.training)
	assert_true(practice.viewport.own_world_3d)
	assert_true(get_viewport().disable_3d)
	assert_false(practice.viewport.disable_3d)
	await get_tree().create_timer(0.5, true).timeout
	assert_true(practice.scene.hud.actions.visible)
	var first := practice.scene
	practice.retry()
	await wait_process_frames(3)
	assert_false(is_instance_valid(first))
	assert_eq(practice.viewport.get_child_count(), 1)
	practice.close()
	await wait_process_frames(2)
	assert_eq(Saves.state.to_dict(), saved, "PV, sac et progression restent intacts")
	assert_null(screen.practice)
	assert_eq(get_viewport().disable_3d, rendering)
	assert_true(get_tree().paused, "fermer l'exercice ne ferme pas la pause de la partie")


func test_defensive_drills_receive_real_player_inputs() -> void:
	var saved := Saves.state.to_dict().duplicate(true)
	for id in ["parade", "esquive", "saut"]:
		var practice := PracticeScreen.new()
		add_child_autofree(practice)
		practice.start(id)
		var battle := practice.scene.battle
		practice.scene.stage.speed = 8.0
		var registered := false
		for i in 600:
			var view := practice.scene.defense_view
			if view.is_open() and Time.get_ticks_usec() >= view._impact_us:
				view.press("parade" if id == "parade" else ("esquive" if id == "esquive" else "saut"))
			for action in battle.log:
				if action.has("defense"):
					assert_false("rate" in String(action.defense))
					assert_true(String(action.defense).contains(id))
					registered = true
			if registered:
				break
			await wait_physics_frames(1)
		assert_true(registered, id + " : décision réelle enregistrée")
		practice.close()
		await wait_process_frames(2)
	assert_eq(Saves.state.to_dict(), saved)
