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
