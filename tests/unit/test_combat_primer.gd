extends GutTest


func test_primer_closes_with_a_signal_and_frees_itself() -> void:
	var primer := CombatPrimer.new()
	add_child(primer)
	watch_signals(primer)
	primer.close()
	assert_signal_emitted(primer, "closed")
	await get_tree().process_frame
	assert_false(is_instance_valid(primer))


func test_verdict_percent_follows_the_multipliers() -> void:
	var mult := float(BattleTiming.data().get("multiplicateurs", {}).get("parfait", 1.0))
	assert_eq(int(round((mult - 1.0) * 100.0)), 25)


func test_the_whole_card_and_its_button_stay_on_screen() -> void:
	# QA 2D : la carte sortait de l'écran, COMPRIS n'était presque plus visible.
	var layer := CanvasLayer.new()
	add_child_autofree(layer)
	var primer := CombatPrimer.new()
	layer.add_child(primer)
	await wait_process_frames(3)
	var screen := Rect2(Vector2.ZERO, primer.get_viewport_rect().size)
	for button: Node in primer.find_children("*", "Button", true, false):
		assert_true(screen.encloses((button as Button).get_global_rect()), "COMPRIS est à l'écran")
	var panel := primer.find_children("*", "PanelContainer", true, false)[0] as Control
	assert_true(screen.encloses(panel.get_global_rect()), "la carte entière est à l'écran")
	assert_almost_eq(panel.get_global_rect().get_center(), screen.get_center(), Vector2(2, 2), "la carte est centrée")
