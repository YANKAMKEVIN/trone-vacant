extends GutTest
## Récapitulatif « où en suis-je » à la reprise : chapitre, lieu, objectif, temps de jeu ; rien
## avant une minute de jeu ; la carte ne bloque pas le toucher et s'efface seule.


func _state(seconds: float) -> GameState:
	var state := GameState.new()
	state.play_time = seconds
	return state


func test_nothing_to_recall_in_the_first_minute() -> void:
	assert_false(ResumeRecap.worth_showing(_state(20.0)))
	assert_true(ResumeRecap.worth_showing(_state(600.0)))


func test_recap_lists_chapter_place_objective_and_time() -> void:
	var state := _state(3720.0)
	state.flags[StoryRunner.OBJECTIVE_FLAG] = "Trouver le gué"
	var recap := ResumeRecap.build(state, "Palais d'Ekondo")
	var keys: Array = recap.lines.map(func(l: Dictionary) -> String: return l.cle)
	assert_eq(keys.size(), 4)
	var values: Array = recap.lines.map(func(l: Dictionary) -> String: return l.valeur)
	assert_has(values, "Palais d'Ekondo")
	assert_has(values, "Trouver le gué")
	assert_eq(values[3], KingdomMenuModel.play_time_text(3720.0))
	assert_true(str(values[0]).contains("·"), "chapitre et titre : %s" % values[0])


func test_empty_values_are_left_out_and_default_objective_is_kept() -> void:
	var recap := ResumeRecap.build(_state(100.0), "")
	for line: Dictionary in recap.lines:
		assert_ne(str(line.valeur).strip_edges(), "", str(line.cle))
	assert_lt(recap.lines.size(), 5)


func test_card_never_blocks_touches_and_goes_away() -> void:
	var card := RecapCard.create(ResumeRecap.build(_state(600.0), "Palais"))
	add_child_autofree(card)
	await wait_process_frames(2)
	assert_eq(card.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	for child in card.find_children("*", "Control", true, false):
		assert_eq((child as Control).mouse_filter, Control.MOUSE_FILTER_IGNORE, child.name)
	watch_signals(card)
	card.dismiss()
	assert_signal_emitted(card, "finished")


func test_card_fits_inside_the_screen() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1920, 1080)
	add_child_autofree(viewport)
	var state := _state(600.0)
	state.flags[StoryRunner.OBJECTIVE_FLAG] = "Retrouver Alma avant la fin de la nuit, au gué des deux fleuves, sans être vus des gardes"
	var card := RecapCard.create(ResumeRecap.build(state, "Palais d'Ekondo"))
	viewport.add_child(card)
	await wait_process_frames(3)
	var panel := card.get_child(0) as Control
	assert_lte(panel.get_rect().end.y, 1080.0)
	assert_lte(panel.get_rect().end.x, 1920.0)
