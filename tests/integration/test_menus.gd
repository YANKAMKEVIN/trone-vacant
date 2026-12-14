extends GutTest
## Menu du royaume, Réglages et écran titre dans l'arbre : pause du monde, entrées fermées,
## réglages appliqués tout de suite et gardés, deux touchers pour effacer une partie.

const MemoryFs := preload("res://tests/helpers/memory_file_system.gd")

var fs: MemoryFs


func before_each() -> void:
	fs = MemoryFs.new()
	Settings.open("user://reglages_test.json", fs)


func after_each() -> void:
	get_tree().paused = false
	Settings.open(Settings.PATH)
	Graphics.apply(Graphics.recommended())


func _menu() -> KingdomMenu:
	var model := KingdomMenuModel.build(GameState.new(), "Palais d'Ekondo",
		{"last_saved_unix": 0, "now_unix": 0, "write_status": OK, "can_write": true})
	var menu := KingdomMenu.create(model)
	add_child_autofree(menu)
	return menu


func test_menu_has_eight_medallions_and_the_plaque() -> void:
	var menu := _menu()
	assert_eq(menu.medallions.size(), 8, "sept entrées et la Photo (3D)")
	assert_false((menu.medallions["serments"] as Medallion).open)
	assert_true(menu.plaque.is_inside_tree())
	for m: Medallion in menu.medallions.values():
		assert_true(m.size.x >= UiTokens.size("cible_min") and m.size.y >= UiTokens.size("cible_min"),
			"cible tactile ≥ 128 px")


func test_locked_entry_opens_nothing() -> void:
	var menu := _menu()
	menu.open_entry("serments")
	await wait_seconds(0.3)
	assert_null(menu.screen)
	assert_false(menu.busy)


func test_settings_open_and_close() -> void:
	Settings.values.switches["mouvements_reduits"] = true  # ouverture sans long vol
	var menu := _menu()
	menu.open_entry("reglages")
	await wait_until(func() -> bool: return not menu.busy, 3.0)
	assert_true(menu.screen is SettingsScreen)
	menu.go_back()
	await wait_until(func() -> bool: return not menu.busy, 3.0)
	assert_null(menu.screen)


func test_settings_apply_at_once_and_are_kept() -> void:
	var screen := SettingsScreen.create(true)
	add_child_autofree(screen)
	var graphics: HBoxContainer = screen.controls["graphismes"]
	(graphics.get_node("Choix_bas") as Button).pressed.emit()
	assert_eq(Graphics.tier, "bas", "appliqué tout de suite")
	(screen.controls["vibrations"].get_node("Choix_non") as Button).pressed.emit()
	assert_false(Settings.values.switch("vibrations"))
	var reread := PlayerSettings.from_dict(SaveSystem.new("user://reglages_test.json", fs).read())
	assert_eq(reread.graphics_tier, "bas")
	assert_false(reread.switch("vibrations"))


func test_volume_reaches_the_bus() -> void:
	Settings.set_volume("musique", 0.5)
	var bus := AudioServer.get_bus_index("Musique")
	assert_true(bus >= 0, "bus Musique dans default_bus_layout.tres")
	assert_almost_eq(AudioServer.get_bus_volume_db(bus), linear_to_db(0.5), 0.01)


func test_title_settings_have_no_game_section() -> void:
	var screen := SettingsScreen.create(false)
	add_child_autofree(screen)
	assert_false(screen.controls.has("ecran_titre"))


func test_new_game_over_a_game_needs_two_touches() -> void:
	var title := TitleScreen.create(TitleModel.build(OK, GameState.new(), "Palais d'Ekondo"))
	add_child_autofree(title)
	watch_signals(title)
	title.press("nouvelle_partie")
	await wait_seconds(0.6)
	assert_signal_not_emitted(title, "new_game_requested")
	assert_eq((title.cards["nouvelle_partie"] as TitleCard).help.text, TitleModel.text("confirmer_effacement"))
	title.press("nouvelle_partie")
	await wait_seconds(0.8)
	assert_signal_emitted(title, "new_game_requested")


func test_unreadable_game_cannot_be_erased() -> void:
	var title := TitleScreen.create(TitleModel.build(ERR_FILE_CORRUPT, GameState.new(), ""))
	add_child_autofree(title)
	assert_false(title.cards.has("continuer"))
	assert_true((title.cards["nouvelle_partie"] as TitleCard).disabled)


func test_menu_button_is_ignored_by_the_stick() -> void:
	var stick := TouchStick.new()
	add_child_autofree(stick)
	var button := RoundButton.create("menu", 0.6)
	add_child_autofree(button)
	button.position = Vector2(1700, 40)
	stick.blockers.append(button)
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	touch.position = button.get_global_rect().get_center()
	stick._input(touch)
	assert_eq(stick._camera_finger, -1, "le doigt sur le bouton ne tourne pas la caméra")
