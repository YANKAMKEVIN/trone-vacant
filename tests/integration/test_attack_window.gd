extends GutTest


func _window() -> AttackWindow:
	var view := AttackWindow.new()
	add_child_autofree(view)
	return view


func test_touch_at_impact_is_perfect() -> void:
	var view := _window()
	view.open(0.5, 1, 1)
	view.press()
	assert_eq(await view.resolve(), "parfait")
	assert_false(view.is_open())


func test_mashing_does_not_replace_an_early_press() -> void:
	var view := _window()
	view.open(0.5, 1, 2)
	view.press()
	view._press_us -= 1_000_000
	var first := view._press_us
	view.press()
	assert_eq(view._press_us, first)
	assert_eq(await view.resolve(), "rate")


func test_missing_touch_never_blocks_the_turn() -> void:
	var view := _window()
	view.open(0.01, 1, 1)
	assert_eq(await view.resolve(), "rate")


func test_keyboard_and_ground_combo_cue() -> void:
	var view := _window()
	view.open(0.5, 1, 1)
	var event := InputEventAction.new()
	event.action = "interact"
	event.pressed = true
	view._unhandled_input(event)
	assert_true(view._pressed)
	var defense := DefenseWindow.new()
	add_child_autofree(defense)
	defense.open([Vector2(500, 300)] as Array[Vector2], 0.5, 0, true)
	defense.set_sequence(2, 3)
	assert_true(defense._ground)
	assert_true(defense.sequence.contains("2 / 3"))
