extends GutTest
## La surface 3D garde la géométrie des listes et l’accès aux mêmes actions en FR/EN.


func test_airy_lists_preserve_margins_touch_targets_scroll_and_real_entries() -> void:
	var language := I18n.language()
	for lang in ["fr", "en"]:
		I18n.set_language(lang)
		var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
		var menu := BattleMenu.new(battle)
		for kind in ["techniques", "objets"]:
			var entries := menu.entries(battle.find("kame"), kind)
			var original := ActionPanel.new()
			var airy := ActionPanel.new()
			airy.airy = true
			add_child_autofree(original)
			add_child_autofree(airy)
			for panel in [original, airy]:
				panel.list_room = 420
				panel.show_list(entries)
			await wait_process_frames(4)
			assert_eq(airy.list_buttons().size(), original.list_buttons().size())
			assert_eq(airy._list_panel.get_combined_minimum_size(), original._list_panel.get_combined_minimum_size())
			assert_eq(airy._scroll.custom_minimum_size, original._scroll.custom_minimum_size)
			assert_lte(airy._list_panel.size.y, 420.0)
			assert_true(airy._scroll.follow_focus)
			for i in entries.size():
				var button := airy.list_buttons()[i] as Button
				assert_eq(button.get_meta("entry"), original.list_buttons()[i].get_meta("entry"))
				assert_eq(button.disabled, not bool(entries[i]["enabled"]))
				assert_gte(button.size.y, UiTokens.size("cible_min"))
				if not button.disabled:
					watch_signals(airy)
					PadNavigator.press(button)
					assert_signal_emitted_with_parameters(airy, "entry_pressed", [entries[i]])
	I18n.set_language(language)


func test_real_bilingual_list_text_and_costs_stay_inside_their_margins() -> void:
	var language := I18n.language()
	for lang in ["fr", "en"]:
		I18n.set_language(lang)
		var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
		for kind in ["techniques", "objets"]:
			var panel := ActionPanel.new()
			panel.airy = true
			add_child_autofree(panel)
			panel.list_room = 420
			var entries := BattleMenu.new(battle).entries(battle.find("kame"), kind)
			assert_gt(entries.size(), 0)
			panel.show_list(entries)
			await wait_process_frames(4)
			for button: Button in panel.list_buttons():
				var interior := button.get_global_rect().grow(-UiTokens.size("marge_interne") + 1)
				for label: Label in button.find_children("*", "Label", true, false):
					assert_true(interior.encloses(label.get_global_rect()), "%s: %s %s dans %s" % [lang, label.text, label.get_global_rect(), interior])
					if label.name == "Description":
						assert_lte(label.get_line_count(), 2, label.text)
					if label.name == "Cout":
						assert_gte(button.get_global_rect().end.x - label.get_global_rect().end.x, 23.9)
	I18n.set_language(language)


func test_real_back_button_keeps_its_touch_size_and_returns_from_the_list() -> void:
	var scene := BattleScene.create("essai_gardes", 3, "avantage", false, 60.0)
	add_child_autofree(scene)
	await wait_process_frames(6)
	var hud := scene.hud
	hud.ask(scene.battle.find("kame"))
	hud._on_command("techniques")
	assert_true(hud._back.visible)
	assert_gte(hud._back.custom_minimum_size.x, UiTokens.size("cible_min"))
	assert_gte(hud._back.custom_minimum_size.y, UiTokens.size("cible_min"))
	Manette.force_device(PadDevice.PAD)
	Manette.navigator.refresh()
	Manette.navigator._set_focus(hud._back)
	assert_eq(Manette.navigator.focus, hud._back)
	PadNavigator.press(hud._back)
	assert_false(hud._back.visible)
	assert_true(hud.actions._grid.visible)
	Manette.force_device(PadDevice.TOUCH)
