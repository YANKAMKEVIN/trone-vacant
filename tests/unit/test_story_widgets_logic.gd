extends GutTest
## Logique pure des écrans du récit : texte qui s'écrit, validation des choix, bouton contextuel.


func test_typewriter_writes_at_its_speed_and_tap_completes() -> void:
	var writer := Typewriter.new(45.0)
	writer.restart(90)
	writer.step(1.0)
	assert_eq(writer.visible(), 45)
	assert_false(writer.tap(), "le premier toucher achève la ligne")
	assert_eq(writer.visible(), 90)
	assert_true(writer.tap(), "le second passe à la suite")


func test_typewriter_finishes_by_itself() -> void:
	var writer := Typewriter.new(45.0)
	writer.restart(10)
	writer.step(0.5)
	assert_true(writer.is_done())
	assert_true(writer.tap())


func test_empty_line_is_done_at_once() -> void:
	var writer := Typewriter.new()
	writer.restart(0)
	assert_true(writer.is_done())


func test_ordinary_choice_validates_after_delay() -> void:
	var confirm := ChoiceConfirm.new(false, 0.3)
	assert_eq(confirm.tap(1), -1, "le premier toucher allume seulement")
	assert_eq(confirm.lit, 1)
	assert_eq(confirm.step(0.2), -1)
	assert_eq(confirm.step(0.11), 1)


func test_second_tap_validates_at_once() -> void:
	var confirm := ChoiceConfirm.new(false, 0.3)
	confirm.tap(0)
	assert_eq(confirm.tap(0), 0)


func test_tapping_another_card_moves_the_light() -> void:
	var confirm := ChoiceConfirm.new(false, 0.3)
	confirm.tap(0)
	confirm.step(0.2)
	confirm.tap(1)
	assert_eq(confirm.step(0.2), -1, "le délai repart de zéro sur la nouvelle carte")
	assert_eq(confirm.step(0.11), 1)


func test_oath_choice_needs_the_double_tap() -> void:
	var confirm := ChoiceConfirm.new(true, 0.3)
	confirm.tap(1)
	assert_eq(confirm.step(10.0), -1)
	assert_eq(confirm.tap(1), 1)


func test_context_target_needs_distance_and_facing() -> void:
	var picker := ContextTarget.new()
	var targets: Array[Vector2] = [Vector2(0, -1.0)]
	assert_eq(picker.pick(Vector2.ZERO, 0.0, targets), 0, "devant, à 1 m")
	assert_eq(picker.pick(Vector2.ZERO, PI, targets), -1, "dans le dos")
	assert_eq(picker.pick(Vector2(0, 1.0), 0.0, targets), -1, "trop loin (2 m)")
	var radii: Array[float] = [1.0]
	assert_eq(picker.pick(Vector2(0, 1.0), 0.0, targets, radii), 0, "le rayon de l'objet s'ajoute")


func test_context_target_prefers_what_kame_looks_at() -> void:
	var picker := ContextTarget.new()
	var targets: Array[Vector2] = [Vector2(-0.8, -0.8), Vector2(0.1, -1.2)]
	assert_eq(picker.pick(Vector2.ZERO, 0.0, targets), 1)


func _measure(text: String) -> float:
	return text.length() * 10.0


func test_pager_wraps_on_words_and_keeps_forced_breaks() -> void:
	var lines := TextPager.wrap("un deux trois\nquatre", _measure, 80.0)
	assert_eq(Array(lines), ["un deux", "trois", "quatre"])


func test_pager_never_splits_a_long_word() -> void:
	var lines := TextPager.wrap("anticonstitutionnellement court", _measure, 50.0)
	assert_eq(Array(lines), ["anticonstitutionnellement", "court"])


func test_pages_hold_three_lines_at_most() -> void:
	var pages := TextPager.pages(PackedStringArray(["1", "2", "3", "4"]), 3)
	assert_eq(Array(pages), ["1\n2\n3", "4"])
	assert_eq(Array(TextPager.pages(PackedStringArray(), 3)), [""])
