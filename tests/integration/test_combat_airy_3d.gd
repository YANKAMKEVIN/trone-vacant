extends GutTest
## La scène réelle conserve ses parcours et laisse les bords accueillir l'information.


func test_fresh_commands_stay_inside_the_viewport_without_a_manual_layout_pass() -> void:
	var scene := BattleScene.create("essai_gardes", 3, "avantage", false, 60.0)
	add_child_autofree(scene)
	assert_true(await wait_until(func() -> bool: return scene.hud.actions.visible, 10.0))
	await wait_process_frames(8)
	var bounds := Rect2(Vector2.ZERO, scene.hud.size)
	assert_true(bounds.encloses(scene.hud.actions.get_global_rect()),
		"le premier menu doit tenir sans appel correcteur du test à _layout")
	for button: Button in scene.hud.actions.command_buttons() + [scene.hud.actions._defend]:
		if button.is_visible_in_tree(): assert_true(bounds.encloses(button.get_global_rect()))


func test_real_hud_keeps_side_portraits_clear_of_team_and_commands() -> void:
	var scene := BattleScene.create("essai_gardes", 3, "avantage", false, 60.0)
	add_child_autofree(scene)
	await wait_process_frames(6)
	var hud := scene.hud
	hud.size = Vector2(1920, 1080)
	hud._layout()
	await wait_process_frames(4)
	var order := hud.order_bar.get_global_rect()
	assert_lt(order.end.x, hud.size.x * 0.15, "portraits au bord gauche")
	assert_lt(order.end.y, hud._card_column.get_global_rect().position.y)
	assert_gt(hud.actions.get_global_rect().position.x, hud.size.x * 0.65,
		"commandes à droite")
	hud.reaction(true)
	assert_true(hud.order_bar.visible, "ordre encore lisible pendant la défense")


func test_airy_bilingual_commands_keep_readable_text_inside_the_touch_targets() -> void:
	var language := I18n.language()
	for lang in ["fr", "en"]:
		I18n.set_language(lang)
		var panel := ActionPanel.new()
		panel.airy = true
		add_child_autofree(panel)
		var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
		panel.show_commands(BattleMenu.new(battle).commands(battle.find("kame")))
		await wait_process_frames(4)
		for button: Button in panel.command_buttons() + [panel._defend]:
			assert_gte(button.size.x, UiTokens.size("cible_min"))
			assert_gte(button.size.y, UiTokens.size("cible_min"))
			for label: Label in button.find_children("*", "Label", true, false):
				if label.visible:
					assert_true(button.get_global_rect().encloses(label.get_global_rect()), label.text)
	I18n.set_language(language)


func test_four_allies_clear_commands_and_both_lists_at_standard_and_wide_sizes() -> void:
	var scene := BattleScene.create("essai_gardes", 3, "avantage", false, 60.0)
	var original := scene.battle.side_of(Combatant.ALLY, true)
	for c in original:
		if c.uid != "kame":
			scene.battle.fighters.erase(c)
	for id in ["alma", "fatou", "tidiane"]:
		var fighter := Combatant.from_profile(id, scene.battle.catalog.fighters[id],
			Combatant.ALLY, scene.battle.side_of(Combatant.ALLY, true).size())
		scene.battle.fighters.append(fighter)
	add_child_autofree(scene)
	await wait_process_frames(6)
	var hud := scene.hud
	for width in [1920, 2340]:
		hud.size = Vector2(width, 1080)
		for mode in ["commandes", "techniques", "objets"]:
			hud.ask(scene.battle.find("kame"))
			if mode != "commandes":
				hud._on_command(mode)
			await wait_process_frames(4)
			hud._layout()
			await wait_process_frames(3)
			var visible_menu := hud.actions.get_global_rect()
			assert_eq(hud._cards.size(), 4)
			for card: TeamCard in hud._cards.values():
				assert_false(card.get_global_rect().intersects(visible_menu), str(width) + mode)
				assert_true(Rect2(Vector2.ZERO, hud.size).encloses(card.get_global_rect()))
				assert_gte(card.size.y, UiTokens.size("cible_min"))
				for label: Label in card.find_children("*", "Label", true, false):
					if label.visible:
						assert_true(card.get_global_rect().encloses(label.get_global_rect()), label.text)
			assert_true(Rect2(Vector2.ZERO, hud.size).encloses(visible_menu), mode)
			if mode != "commandes":
				var back := hud._back.get_global_rect()
				assert_gt(back.position.x, hud.size.x * 0.75, "retour près des choix à droite")
				assert_true(Rect2(Vector2.ZERO, hud.size).encloses(back))
				assert_false(back.intersects(visible_menu), "ligne de retour distincte de la liste")
				for card: TeamCard in hud._cards.values():
					assert_false(back.intersects(card.get_global_rect()))
