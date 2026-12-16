extends GutTest
## La consigne de la torche reste entière et centrée, en FR/EN et après redimensionnement.

func _torch() -> String:
	var scene := JSON.parse_string(FileAccess.get_file_as_string(
		"res://data/recit/scenes/ch1_06_epreuve.json")) as Dictionary
	for step: Dictionary in scene.etapes:
		if step.has("notification"):
			return str(step.notification)
	return ""


func test_long_instruction_wraps_inside_each_landscape_viewport_in_both_languages() -> void:
	var french := _torch()
	var english := DataFile.load_dict("res://data/i18n/en/recit/scenes/ch1_06_epreuve.json")
	for text: String in [french, str(english[french])]:
		var viewport := SubViewport.new()
		viewport.size = Vector2i(1920, 540)
		add_child_autofree(viewport)
		var banner := StoryBanner.new()
		viewport.add_child(banner)
		banner.set_process(false)
		banner._show({"texte": text, "ton": "info"})
		for width in [1920, 1170, 960, 1920]:
			viewport.size = Vector2i(width, 540)
			await wait_process_frames(4)
			var panel := banner.current
			var label := panel.get_child(0).get_child(0) as Label
			var margin := UiTokens.size("marge_ecran")
			assert_gte(panel.position.x, margin - 1.0)
			assert_lte(panel.position.x + panel.size.x, width - margin + 1.0)
			assert_almost_eq(panel.position.x + panel.size.x / 2.0, width / 2.0, 1.0)
			assert_gt(label.get_line_count(), 1, "consigne longue répartie sur plusieurs lignes")
			assert_eq(label.max_lines_visible, -1, "aucune fin de phrase masquée")
			assert_eq(label.text, text)
			assert_lte(panel.size.y + margin, 540.0, "hauteur recomposée dans l'écran")
		assert_gt(float(banner.get("_left")), UiTokens.duration("notification"),
			"temps de lecture allongé pour la consigne")


func test_objective_also_fits_a_narrow_landscape_screen() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(960, 540)
	add_child_autofree(viewport)
	var banner := StoryBanner.new()
	viewport.add_child(banner)
	banner.set_process(false)
	banner._show({"texte": "Tenir le gué avec Alma", "objectif": true})
	await wait_process_frames(4)
	assert_lte(banner.current.size.x, 960.0 - UiTokens.size("marge_ecran") * 2.0)
	assert_gte(banner.current.position.x, UiTokens.size("marge_ecran"))
	assert_lte(banner.current.size.y + UiTokens.size("marge_ecran"), 540.0)


func test_capture_cases_keep_both_languages_on_an_english_host() -> void:
	var language := I18n.language()
	I18n.set_language("en")
	var helper: RefCounted = load("res://tools/capture/capture_story_banners_impl.gd").new()
	var cases: Array = helper.call("cases")
	I18n.set_language(language)
	assert_eq(cases.size(), 4)
	assert_true(str(cases[0][1]).begins_with("Ta torche"))
	assert_true(str(cases[1][1]).begins_with("Your torch"))
