extends GutTest
## Menu de pause d'un lieu occupé (combat, dialogue, cinématique) : s'ouvre quand le menu du
## royaume ne le peut pas, fige le jeu, jamais au milieu d'une fenêtre de frappe ou de défense,
## et rend la main sans rien laisser en pause.

const BUSY_SCRIPT: String = "extends Node\nvar busy: bool = true\n"
const WINDOW_SCRIPT: String = "extends Node\nvar open_now: bool = true\nfunc is_open() -> bool:\n\treturn open_now\n"


func after_each() -> void:
	get_tree().paused = false


func _script(source: String) -> GDScript:
	var script := GDScript.new()
	script.source_code = source
	script.reload()
	return script


func _busy_place() -> Node:
	var place := Node.new()
	var field := Node.new()
	field.name = "Rencontres"
	field.set_script(_script(BUSY_SCRIPT))
	place.add_child(field)
	add_child_autofree(place)
	return place


func test_rules_open_only_when_busy_and_free() -> void:
	assert_true(PauseRules.can_open(true, false, false))
	assert_false(PauseRules.can_open(false, false, false), "hors combat : c'est le menu du royaume")
	assert_false(PauseRules.can_open(true, true, false), "pas au milieu d'une fenêtre de frappe")
	assert_false(PauseRules.can_open(true, false, true), "pas par-dessus un menu")


func test_combat_windows_are_found_by_group() -> void:
	var window := Node.new()
	window.set_script(_script(WINDOW_SCRIPT))
	window.add_to_group(PauseRules.WINDOW_GROUP)
	add_child_autofree(window)
	assert_true(PauseRules.any_window_open(get_tree()))
	window.set("open_now", false)
	assert_false(PauseRules.any_window_open(get_tree()))


func test_real_windows_join_the_group() -> void:
	var attack := AttackWindow.new()
	var defense := DefenseWindow.new()
	add_child_autofree(attack)
	add_child_autofree(defense)
	assert_true(attack.is_in_group(PauseRules.WINDOW_GROUP))
	assert_true(defense.is_in_group(PauseRules.WINDOW_GROUP))
	assert_false(PauseRules.any_window_open(get_tree()), "fermées au départ")


func test_pause_opens_during_a_busy_place_and_resumes() -> void:
	var layer := MenuLayer.create(_busy_place())
	add_child_autofree(layer)
	assert_true(layer.place_busy())
	layer.open_pause()
	assert_not_null(layer.pause)
	assert_true(get_tree().paused)
	layer.pause.resume()
	assert_null(layer.pause)
	assert_false(get_tree().paused, "REPRENDRE relance le jeu")


func test_pause_refuses_during_a_window_and_outside_busy_places() -> void:
	var layer := MenuLayer.create(_busy_place())
	add_child_autofree(layer)
	var window := Node.new()
	window.set_script(_script(WINDOW_SCRIPT))
	window.add_to_group(PauseRules.WINDOW_GROUP)
	add_child_autofree(window)
	layer.open_pause()
	assert_null(layer.pause)
	assert_false(get_tree().paused)
	window.set("open_now", false)
	layer.place.get_node("Rencontres").set("busy", false)
	layer.open_pause()
	assert_null(layer.pause, "lieu libre : pas de pause")


func test_second_open_does_nothing_and_back_closes_settings_before_the_pause() -> void:
	var layer := MenuLayer.create(_busy_place())
	add_child_autofree(layer)
	layer.open_pause()
	var first := layer.pause
	layer.open_pause()
	assert_eq(layer.pause, first)
	first.settings_button.pressed.emit()
	assert_not_null(first.settings)
	first.go_back()
	assert_null(first.settings, "le retour ferme les réglages d'abord")
	assert_not_null(layer.pause)
	first.go_back()
	assert_null(layer.pause, "puis reprend")
	assert_false(get_tree().paused)


func test_pause_buttons_are_real_touch_targets_and_reachable() -> void:
	var layer := MenuLayer.create(_busy_place())
	add_child_autofree(layer)
	layer.open_pause()
	await wait_process_frames(2)
	var view := layer.get_viewport().get_visible_rect().size
	for b: Button in [layer.pause.resume_button, layer.pause.settings_button, layer.pause.title_button]:
		assert_gte(b.size.y, UiTokens.size("cible_min"), b.name)
		assert_true(b.is_in_group(PadNavigator.TARGET), "%s : à la manette" % b.name)
		assert_true(Rect2(Vector2.ZERO, view).encloses(b.get_global_rect()), "%s dans l'écran" % b.name)
	layer.close_pause()


func test_title_from_the_pause_unpauses_and_asks_for_the_title() -> void:
	var layer := MenuLayer.create(_busy_place())
	add_child_autofree(layer)
	watch_signals(layer)
	layer.open_pause()
	layer.pause.title_button.pressed.emit()
	assert_signal_emitted(layer, "title_requested")
	assert_false(get_tree().paused)
