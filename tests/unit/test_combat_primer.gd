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


## Sur le S24 (2340 × 1080), la carte partait du centre vers le bas : « COMPRIS » hors de l'écran.
func test_primer_card_is_fully_on_screen() -> void:
	var primer := CombatPrimer.new()
	add_child_autofree(primer)
	await wait_physics_frames(3)
	var screen := primer.get_viewport_rect()
	var buttons := primer.find_children("*", "Button", true, false)
	assert_eq(buttons.size(), 1)
	assert_true(screen.encloses((buttons[0] as Button).get_global_rect()), "le bouton COMPRIS à l'écran")
