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
