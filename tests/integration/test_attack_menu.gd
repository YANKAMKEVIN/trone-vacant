extends GutTest
## Menu compact : vrais choix, géométrie bilingue, focus manette et mouvements réduits.

var _language: String
var _reduced: bool


func before_each() -> void:
	_language = I18n.language()
	_reduced = Settings.values.switch("mouvements_reduits")


func after_each() -> void:
	I18n.set_language(_language)
	Settings.values.switches["mouvements_reduits"] = _reduced
	Manette.force_device(PadDevice.TOUCH)


func _panel() -> ActionPanel:
	var p := ActionPanel.new()
	add_child_autofree(p)
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	p.show_commands(BattleMenu.new(battle).commands(battle.find("kame")))
	return p


func test_bilingual_commands_keep_touch_targets_without_the_tall_column() -> void:
	for lang in ["fr", "en"]:
		I18n.set_language(lang)
		var p := _panel()
		await wait_process_frames(4)
		var buttons := p.command_buttons()
		assert_eq(buttons.size(), 4)
		assert_lt(p.size.y, UiTokens.size("cible_min") * 5,
			"moins haut que les cinq anciennes lignes, en " + lang)
		for i in buttons.size():
			var b := buttons[i] as CombatCommandButton
			assert_gte(b.size.x, UiTokens.size("cible_min"))
			assert_gte(b.size.y, UiTokens.size("cible_min"))
			assert_true(p.get_global_rect().encloses(b.get_global_rect()))
			for word: Label in b.find_children("*", "Label", true, false):
				assert_true(b.get_global_rect().encloses(word.get_global_rect()),
					"texte dans la cible : " + word.text)
			for j in range(i + 1, buttons.size()):
				assert_false(b.get_global_rect().intersects(buttons[j].get_global_rect()))
		assert_gt(buttons[0].size.x, buttons[1].size.x)
		assert_false(p._defend.get_global_rect().intersects(buttons[0].get_global_rect()))
		p.queue_free()
		await wait_process_frames(1)


func test_weapon_icon_follows_equipment_without_reading_the_translated_hint() -> void:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var p := ActionPanel.new()
	add_child_autofree(p)
	for weapon in ["lance", "sabre", "masse"]:
		battle.find("kame").weapon = weapon
		p.show_commands(BattleMenu.new(battle).commands(battle.find("kame")))
		var first := p.command_buttons()[0] as CombatCommandButton
		assert_eq(first.mark.kind, CommandIcon.weapon_kind(weapon))
		assert_true(first.primary)


func test_defend_finishes_the_secondary_grid_and_keeps_its_own_action() -> void:
	var p := _panel()
	await wait_process_frames(4)
	assert_eq(p._defend.get_parent(), p._grid)
	assert_eq(p._grid.get_child_count(), 4)
	assert_eq(p._grid.get_child(3), p._defend)
	assert_lt(p.size.y, UiTokens.size("cible_min") * 4,
		"trois rangées de choix, sans la grande quatrième rangée de défense")
	var defended := [0]
	var commands: Array[String] = []
	p.defend_pressed.connect(func() -> void: defended[0] += 1)
	p.command_pressed.connect(func(id: String) -> void: commands.append(id))
	PadNavigator.press(p._defend)
	assert_eq(defended[0], 1)
	assert_true(commands.is_empty(), "défendre ne déclenche pas une frappe")
	p.set_defend_label("DEFEND")
	assert_eq((p._defend as CombatCommandButton).title.text, "DEFEND")


func test_pad_focus_reveals_detail_without_moving_targets_and_touch_clears_it() -> void:
	var screen := Control.new()
	screen.size = Vector2(1920, 1080)
	PadNavigator.screen_root(screen)
	add_child_autofree(screen)
	var p := _panel()
	p.reparent(screen)
	await wait_process_frames(3)
	var second := p.command_buttons()[1] as CombatCommandButton
	var rect := second.get_global_rect()
	assert_eq(p._context.modulate.a, 0.0)
	Manette.force_device(PadDevice.PAD)
	Manette.navigator.refresh()
	Manette.navigator._set_focus(second)
	await wait_process_frames(2)
	assert_eq(p._context.modulate.a, 1.0)
	assert_eq(p._context.text, second.detail.text)
	assert_gte(p._context.size.x, second.detail.get_minimum_size().x)
	assert_eq(second.get_global_rect(), rect)
	Manette.navigator._set_focus(p.command_buttons()[2])
	await wait_process_frames(2)
	Manette.navigator._set_focus(second)
	await wait_process_frames(2)
	assert_eq(p._context.text, second.detail.text)
	assert_eq(p._context.modulate.a, 1.0, "le précédent ne cache pas le nouveau rappel")
	Manette.force_device(PadDevice.TOUCH)
	await wait_process_frames(2)
	assert_eq(p._context.modulate.a, 0.0)


func test_rebuilding_before_the_next_frame_does_not_duplicate_actions_or_signals() -> void:
	var p := _panel()
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	p.show_commands(BattleMenu.new(battle).commands(battle.find("kame")))
	assert_eq(p.command_buttons().size(), 4)
	var calls: Array[String] = []
	p.command_pressed.connect(func(id: String) -> void: calls.append(id))
	PadNavigator.press(p.command_buttons()[0])
	assert_eq(calls, ["frapper"] as Array[String])
	p.hide_all()
	assert_false(p._primary.visible)
	assert_false(p._grid.visible)


func test_reduced_motion_opens_without_a_stagger_or_delayed_invisible_buttons() -> void:
	Settings.values.switches["mouvements_reduits"] = true
	var p := _panel()
	assert_eq(p.modulate.a, 1.0)
	assert_true(p.command_buttons().all(func(b: Node) -> bool:
		return (b as Control).modulate.a > 0.0))
