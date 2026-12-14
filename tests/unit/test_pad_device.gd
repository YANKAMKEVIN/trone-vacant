extends GutTest
## L'appareil utilisé en dernier ([PadDevice]) : les aides et les icônes le suivent. Une manette
## touchée prend la main, un stick qui dérive ne compte pas, le toucher la reprend, et un toucher
## fabriqué par le moteur à partir de la souris ne dit rien.


func _button(pressed: bool, device: int = 2) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new()
	e.button_index = JOY_BUTTON_A
	e.pressed = pressed
	e.device = device
	return e


func _axis(value: float) -> InputEventJoypadMotion:
	var e := InputEventJoypadMotion.new()
	e.axis = JOY_AXIS_LEFT_X
	e.axis_value = value
	return e


func test_starts_on_touch_and_follows_the_pad() -> void:
	var d := PadDevice.new()
	assert_eq(d.kind, PadDevice.TOUCH)
	assert_false(d.is_pad())
	assert_true(d.note(_button(true)), "une manette touchée prend la main")
	assert_true(d.is_pad())
	assert_eq(d.pad_id, 2, "on retient quelle manette")
	assert_false(d.note(_button(true)), "déjà la manette : rien ne change")
	assert_false(d.note(_button(false)), "un relâché ne dit rien")


func test_a_drifting_stick_does_not_count() -> void:
	var d := PadDevice.new()
	d.threshold = 0.5
	assert_false(d.note(_axis(0.3)))
	assert_eq(d.kind, PadDevice.TOUCH)
	assert_true(d.note(_axis(-0.8)))
	assert_eq(d.kind, PadDevice.PAD)


func test_touch_and_keys_take_back() -> void:
	var d := PadDevice.new()
	d.note(_button(true))
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	assert_true(d.note(touch))
	assert_eq(d.kind, PadDevice.TOUCH)
	var key := InputEventKey.new()
	key.pressed = true
	key.keycode = KEY_E
	assert_true(d.note(key))
	assert_eq(d.kind, PadDevice.KEYBOARD)


func test_engine_emulated_events_are_ignored() -> void:
	var d := PadDevice.new()
	d.note(_button(true))
	var fake := InputEventScreenTouch.new()
	fake.pressed = true
	fake.device = InputEvent.DEVICE_ID_EMULATION
	assert_false(d.note(fake), "toucher tiré de la souris (project.godot)")
	var motion := InputEventMouseMotion.new()
	assert_false(d.note(motion), "un mouvement de souris ne change rien")
	assert_true(d.is_pad())
