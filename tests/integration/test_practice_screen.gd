extends GutTest


func after_each() -> void:
	get_tree().paused = false
	I18n.set_language("fr")
	Manette.force_device(PadDevice.TOUCH)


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


func test_session_progress_offers_next_drill_without_touching_the_save() -> void:
	var saved := Saves.state.to_dict().duplicate(true)
	var practice := PracticeScreen.new()
	add_child_autofree(practice)
	practice.start("attaque")
	for i in 5:
		practice.scene.attack_view.judged.emit({"resultat": "bien", "toucher": "attaque",
			"diagnostic": "reussi", "ecart_s": 0.1})
	assert_true(practice._next.visible)
	assert_true(practice.exercise_buttons.attaque.text.contains(ReactionFeedback.text("acquis")))
	practice._next.pressed.emit()
	assert_eq(practice.current, "parade")
	assert_true(practice.coach.completed.has("attaque"))
	assert_eq(practice.coach.attempts, 0)
	practice.close()
	await wait_process_frames(2)
	assert_eq(Saves.state.to_dict(), saved)


func test_acquired_drill_controls_fit_all_four_buttons_in_both_languages() -> void:
	for language in ["fr", "en"]:
		I18n.set_language(language)
		for width in [1920, 2340]:
			var viewport := SubViewport.new()
			viewport.size = Vector2i(width, 1080)
			add_child_autofree(viewport)
			var practice := PracticeScreen.new()
			viewport.add_child(practice)
			practice.start("attaque")
			for i in 5:
				practice._observe({"resultat": "bien", "toucher": "attaque", "diagnostic": "reussi"})
			await wait_process_frames(4)
			var count := 0
			for b: Button in practice._bar.find_children("*", "Button", true, false):
				count += 1
				var rect := b.get_global_rect()
				assert_gte(rect.position.x, UiTokens.size("marge_ecran"))
				assert_lte(rect.end.x, width - UiTokens.size("marge_ecran"))
				assert_gte(rect.size.y, UiTokens.size("cible_min"))
			assert_eq(count, 4)
			practice.close()
			viewport.queue_free()
			await wait_process_frames(2)
	I18n.set_language("fr")


## Le rebase doit garder les annonces de main au-dessus des plaques du nouveau défi.
func test_formation_keeps_main_defense_cues_clear_and_training_momentum_enabled() -> void:
	var practice := PracticeScreen.new()
	add_child_autofree(practice)
	practice.start("formation")
	await wait_until(func() -> bool: return practice.scene.hud.actions.visible, 5.0)
	var scene := practice.scene
	assert_true(scene.battle.momentum.enabled, "l'arène conserve le Déséquilibre")
	scene.hud.reaction(true)
	await wait_physics_frames(2)
	for plate: EnemyPlate in scene.hud._plates.values():
		assert_gte(plate.position.y, DefenseWindow.cue_bottom() - 0.5)
		assert_true(plate._break.visible)
		assert_false(plate._intent.text.is_empty())
	scene.hud.reaction(false)
	practice.close()
	await wait_process_frames(2)


func test_2d_practice_uses_painted_stage_without_touching_the_party() -> void:
	var saved := Saves.state.to_dict().duplicate(true)
	var edition := Node.new()
	add_child_autofree(edition)
	edition.add_to_group("edition_2d")
	var practice := PracticeScreen.new()
	add_child_autofree(practice)
	practice.start("lance")
	await wait_process_frames(3)
	assert_true(practice.painted)
	assert_true(practice.scene.stage is BattleStage2D)
	assert_true(practice.scene.director.cam.reduced_motion)
	assert_true(practice.viewport.transparent_bg)
	assert_true(practice._painting.visible)
	assert_true(practice.exercise_buttons.has("conduit"))
	assert_not_null(SpearDuel2D.sprite(practice.scene.stage, "kame"))
	practice.show_menu()
	assert_false(practice._painting.visible)
	practice.close()
	await wait_process_frames(2)
	assert_eq(Saves.state.to_dict(), saved)


func test_exercise_menu_scrolls_instead_of_cutting_off_the_leave_button() -> void:
	var practice := PracticeScreen.new()
	practice.painted = true
	add_child_autofree(practice)
	await wait_process_frames(3)
	assert_lte(practice._menu_scroll.get_global_rect().end.y, get_viewport().get_visible_rect().size.y)
	assert_eq(practice._menu.get_parent(), practice._menu_scroll)
	var leave := practice._menu.get_child(practice._menu.get_child_count()-1) as Button
	assert_not_null(leave)
	Manette.force_device(PadDevice.PAD)
	Manette.navigator.refresh()
	assert_true(leave in Manette.navigator.candidates)
	Manette.navigator._set_focus(leave)
	await wait_process_frames(2)
	assert_true(practice._menu_scroll.get_global_rect().intersects(leave.get_global_rect()))
	practice.close()


func test_lance_exercise_does_not_stack_the_captain_on_kame() -> void:
	var flags := HeroNames.flags.duplicate(true)
	HeroNames.flags = {}
	var practice := PracticeScreen.new()
	practice.painted = true
	add_child_autofree(practice)
	practice.start("lance")
	var stage := practice.scene.stage
	var hero := stage.figure("kame")
	for c in practice.scene.battle.side_of(Combatant.ENEMY):
		var enemy := stage.figure(c.uid)
		var gap := enemy.position.x - hero.position.x
		var bodies := (float(hero.get_meta("taille")) + float(enemy.get_meta("taille"))) * 0.25
		assert_gt(gap, bodies, c.uid+" : pas de corps empilé sur Kamé au choix d'une attaque")
	practice.close()
	await wait_process_frames(2)
	HeroNames.flags = flags
