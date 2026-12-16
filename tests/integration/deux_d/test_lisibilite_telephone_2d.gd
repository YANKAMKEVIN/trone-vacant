extends GutTest
## Lisibilité sur téléphone (QA 2D) : la consigne longue reste à l'écran, les choix se lisent.

const LONG: String = ("Ta torche est ton arme : FRAPPE les loups avec elle, le feu est leur faiblesse. "
	+ "Le léopard, lui, ne se tue pas : tiens-le à distance jusqu'à l'aube.")


func _show_banner(objective: bool) -> StoryBanner:
	var banner := StoryBanner.new()
	add_child_autofree(banner)
	if objective:
		banner.announce_objective(LONG)
	else:
		banner.notify(LONG)
	banner._process(0.0)
	return banner


func test_a_long_instruction_stays_on_screen() -> void:
	for objective: bool in [false, true]:
		var banner := _show_banner(objective)
		await wait_frames(3)
		var at := banner.current.position.x
		assert_gte(at, StoryBanner.SIDE_KEEP - 1.0, "sort de l'écran à gauche")
		assert_lte(at + banner.current.size.x, banner.size.x - StoryBanner.SIDE_KEEP + 1.0,
			"passe sous le bouton du menu")
		assert_lt(banner.current.size.y, banner.size.y * 0.3, "bande trop haute")


func test_2d_choices_are_large_and_fit_above_the_panel() -> void:
	var cards := ChoiceCards.new()
	cards.scene_look = true
	add_child_autofree(cards)
	var long := "Je vous ai menti : c'est moi qui ai ouvert la porte du sud, cette nuit-là, pour sauver mon frère resté dehors."
	cards.set_bottom(cards.size.y * 0.72)
	cards.show_choices([{"texte": long, "engage": "Dire la vérité"}, {"texte": long, "engage": "Se taire"},
		{"texte": long, "engage": "Mentir"}])
	await wait_frames(3)
	var phrase := cards.cards[0].get_child(0).get_child(0) as Label
	assert_gte(phrase.get_theme_font_size("font_size"), 48, "texte trop petit sur téléphone")
	var column := cards.cards[0].get_parent() as Control
	assert_gte(column.position.y, 0.0, "la pile sort par le haut")
	assert_gte(column.position.x, 0.0)
