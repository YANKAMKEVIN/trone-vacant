extends GutTest
## Aides du dialogue : PASSER saute les répliques d'une scène déjà vue sans toucher aux choix ni
## aux événements ; l'historique garde les répliques sautées et se lit même long.


func _scene(steps: Array) -> StoryScene:
	return StoryScene.from_data({"id": "essai", "une_fois": false, "etapes": steps})


func test_skip_stops_on_the_next_choice() -> void:
	var runner := StoryRunner.new(_scene([
		{"dit": "alma", "texte": "Un"}, {"dit": "kame", "texte": "Deux"},
		{"choix": [{"texte": "A"}, {"texte": "B"}]},
		{"dit": "alma", "texte": "Après"}]), {})
	runner.start()
	var step := runner.skip_lines()
	assert_eq(StoryScene.kind_of(step), "choix", "le choix reste au joueur")
	assert_false(runner.finished)
	assert_eq(runner.log.entries.size(), 2, "les répliques sautées restent dans l'historique")


func test_skip_stops_on_an_event_and_never_runs_it() -> void:
	var runner := StoryRunner.new(_scene([
		{"dit": "alma", "texte": "Un"}, {"evenement": "combat"}, {"dit": "alma", "texte": "Fin"}]), {})
	runner.start()
	var step := runner.skip_lines()
	assert_eq(StoryScene.kind_of(step), "evenement")
	assert_eq(runner.current_kind(), "evenement")


func test_skip_to_the_end_finishes_the_scene() -> void:
	var flags := {}
	var runner := StoryRunner.new(_scene([{"dit": "alma", "texte": "Un"}, {"dit": "alma", "texte": "Deux"}]), flags)
	runner.start()
	assert_eq(runner.skip_lines(), {})
	assert_true(runner.finished)


func test_skip_on_a_non_line_does_nothing() -> void:
	var runner := StoryRunner.new(_scene([{"evenement": "combat"}]), {})
	runner.start()
	assert_eq(StoryScene.kind_of(runner.skip_lines()), "evenement")


func test_only_a_scene_played_to_the_end_is_skippable() -> void:
	assert_false(DialogueAids.seen({}, "essai"))
	assert_true(DialogueAids.seen({StoryDirector.runner_flag("essai"): true}, "essai"))


func test_log_keeps_twenty_lines() -> void:
	var log := StoryLog.new()
	for i in 30:
		log.add("alma", "ligne %d" % i)
	assert_eq(log.entries.size(), 20)
	assert_eq(log.entries.back().texte, "ligne 29")


func test_panel_aids_are_real_touch_targets() -> void:
	var panel := DialoguePanel.new()
	add_child_autofree(panel)
	panel.size = Vector2(1920, 1080)
	panel.refit()
	for b: Button in [panel.history_button, panel.skip_button]:
		assert_gte(b.size.y, UiTokens.size("cible_min"), b.name)
		assert_gte(b.size.x, UiTokens.size("cible_min"), b.name)
		assert_gte(b.position.x, 0.0)
		assert_lte(b.get_rect().end.x, 1920.0)
		assert_gte(b.position.y, 0.0, "%s reste à l'écran" % b.name)
	assert_false(panel.skip_button.visible, "PASSER seulement pour une scène déjà vue")
	panel.skippable = true
	assert_true(panel.skip_button.visible)


func test_panel_buttons_emit_their_signals() -> void:
	var panel := DialoguePanel.new()
	add_child_autofree(panel)
	watch_signals(panel)
	panel.history_button.pressed.emit()
	panel.skip_button.pressed.emit()
	assert_signal_emitted(panel, "history_requested")
	assert_signal_emitted(panel, "skip_requested")


func test_long_history_scrolls_inside_the_screen() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1920, 1080)
	add_child_autofree(viewport)
	var history := StoryHistory.new()
	viewport.add_child(history)
	var log := StoryLog.new()
	for i in 20:
		log.add("alma", "Une longue réplique qui prend de la place, avec plusieurs mots, pour passer sur deux ou trois lignes de texte. %d" % i)
	UiTokens.text_scale = 1.3
	history.open(log, func(id: String) -> String: return id)
	await wait_process_frames(2)
	UiTokens.text_scale = 1.0
	var box := history.get_child(1) as Control
	assert_lte(box.get_rect().end.y, 1080.0, "la boîte tient dans l'écran")
	assert_gte(box.position.y, 0.0)
