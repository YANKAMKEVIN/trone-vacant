extends GutTest
## Géométrie historique et vrais mots FR/EN : rien au centre du duel.

var _language: String


func before_each() -> void:
	_language = I18n.language()


func after_each() -> void:
	I18n.set_language(_language)
	Manette.force_device(PadDevice.TOUCH)


func _window() -> AttackWindow:
	var view := AttackWindow.new()
	add_child_autofree(view)
	view.set_anchors_preset(Control.PRESET_TOP_LEFT)
	view.size = Vector2(1920, 1080)
	return view


func test_both_presentations_keep_the_exact_right_and_left_timing_geometry() -> void:
	var view := _window()
	for airy in [false, true]:
		view.airy = airy
		view.left_handed = false
		assert_eq(view.button_rect(), Rect2(1344, 830, 480, 140))
		assert_eq(view.ring_center(), Vector2(1584, 705))
		view.left_handed = true
		assert_eq(view.button_rect(), Rect2(96, 830, 480, 140))
		assert_eq(view.ring_center(), Vector2(336, 705))


func test_bilingual_two_hit_instructions_and_verdicts_stay_in_the_timing_column() -> void:
	for lang in ["fr", "en"]:
		I18n.set_language(lang)
		for left in [false, true]:
			var view := _window()
			view.airy = true
			view.left_handed = left
			for beat in [1, 2]:
				view.open(0.5, beat, 2)
				assert_true(view.compact_labels().any(func(label: Dictionary) -> bool: return str(label.text).contains("%d / 2" % beat)))
				var original_impact := view._impact_us
				view.retime(0.2)
				assert_lt(view._impact_us, original_impact)
				var event := InputEventAction.new()
				event.action = "interact"
				event.pressed = true
				view._unhandled_input(event)
				var pressed := view._press_us
				view.press()
				assert_eq(view._press_us, pressed, "premier input conservé")
				assert_eq(await view.resolve(), "parfait")
				var labels := view.compact_labels()
				assert_true(labels.any(func(label: Dictionary) -> bool: return str(label.text).contains("+25")))
				for label in labels:
					var font := UiStyle.font(UiStyle.TEXT_FONT)
					var width := font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_CENTER, -1, label.fs).x
					var origin: Vector2 = label.center + Vector2(-width * 0.5, label.fs * 0.35)
					var bounds := CombatUi.defense_support_bounds(font, label.fs, label.text, origin)
					assert_true(Rect2(view.button_rect().position.x, 0, 480, 1080).encloses(bounds), label.text)
					assert_gte(int(label.fs), 24)
					assert_lte(int(label.fs), 34)


func test_single_hit_has_no_useless_combo_and_touch_target_still_covers_the_screen() -> void:
	var view := _window()
	view.airy = true
	view.open(0.5, 1, 1)
	assert_eq(view.compact_labels().size(), 2, "consigne + aide locale, pas de coup1/1")
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	touch.position = Vector2(20, 20)
	view._gui_input(touch)
	assert_true(view._pressed, "touch target historique plein écran")
	assert_eq(await view.resolve(), "parfait")
