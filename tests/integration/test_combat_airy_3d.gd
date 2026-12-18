extends GutTest
## La scène réelle conserve ses parcours et laisse les bords accueillir l'information.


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
