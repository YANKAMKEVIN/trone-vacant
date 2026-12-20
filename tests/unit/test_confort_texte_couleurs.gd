extends GutTest
## Confort de lecture : la vitesse et la taille du texte choisies s'appliquent vraiment au dialogue
## (elles étaient gardées mais jamais lues), et les palettes d'accessibilité (daltonisme,
## contraste renforcé) remplacent les couleurs des jetons sans rien casser quand on les retire.


func after_each() -> void:
	UiTokens.text_scale = 1.0
	UiTokens.set_palettes([])


# --- vitesse du texte ---------------------------------------------------------------------------

func test_every_speed_option_gives_its_own_rate() -> void:
	var s := PlayerSettings.defaults()
	var seen: Array[float] = []
	for id in PlayerSettings.option_ids("vitesse_texte"):
		assert_true(s.set_choice("vitesse_texte", id))
		seen.append(s.characters_per_second())
	assert_eq(seen, [25.0, 45.0, 80.0, 0.0])


func test_instant_writer_shows_everything_at_once() -> void:
	var writer := Typewriter.new(0.0)
	writer.restart(12, "Bonjour tout.")
	assert_true(writer.instant)
	assert_true(writer.is_done())
	assert_eq(writer.visible(), 12)


func test_set_speed_applies_at_next_restart() -> void:
	var writer := Typewriter.new(45.0)
	writer.set_speed(10.0)
	writer.restart(20)
	writer.step(1.0)
	assert_eq(writer.visible(), 10, "10 caractères par seconde")
	writer.set_speed(0.0)
	writer.restart(20)
	assert_true(writer.is_done())
	writer.set_speed(25.0)
	writer.restart(20)
	assert_false(writer.is_done(), "repasser à une vitesse finie rend l'écriture progressive")


func test_dialogue_panel_follows_the_chosen_speed() -> void:
	var saved: String = Settings.values.text_speed
	Settings.values.set_choice("vitesse_texte", "instantanee")
	var panel := DialoguePanel.new()
	add_child_autofree(panel)
	panel.show_line("Alma", "Viens vite.")
	assert_true(panel.is_waiting(), "instantané : la page est déjà finie")
	Settings.values.set_choice("vitesse_texte", "lente")
	panel.show_line("Alma", "Viens vite.")
	assert_false(panel.is_waiting(), "lente : la page s'écrit")
	assert_eq(panel.writer.speed, 25.0)
	Settings.values.set_choice("vitesse_texte", saved)


# --- taille du texte ----------------------------------------------------------------------------

func test_reading_size_follows_text_scale_and_menus_do_not() -> void:
	var base := UiTokens.font_size("dialogue")
	assert_eq(UiTokens.reading_size("dialogue"), base)
	UiTokens.text_scale = 1.3
	assert_eq(UiTokens.reading_size("dialogue"), int(roundf(base * 1.3)))
	assert_eq(UiTokens.font_size("dialogue"), base, "les menus gardent leur taille")
	var scene := UiTokens.font_size("dialogue_scene")
	assert_eq(UiTokens.reading_size("dialogue_scene"), int(roundf(scene * 1.15)),
		"les textes de scène, déjà très grands, suivent à moitié")


func test_reading_size_never_goes_below_the_minimum() -> void:
	for scale in [1.0, 1.15, 1.3]:
		UiTokens.text_scale = scale
		for token in ["dialogue", "locuteur", "legende", "dialogue_scene"]:
			assert_gte(UiTokens.reading_size(token), int(UiTokens.size("texte_min")), "%s ×%s" % [token, scale])


func test_dialogue_box_grows_with_the_text_size() -> void:
	var panel := DialoguePanel.new()
	add_child_autofree(panel)
	panel.size = Vector2(1920, 1080)
	panel.refit()
	var small := panel.box.size.y
	UiTokens.text_scale = 1.3
	panel.refit()
	assert_gt(panel.box.size.y, small, "la boîte suit la taille choisie : trois lignes y tiennent")
	assert_lte(panel.box.size.y, 1080.0 * 0.45, "sans manger plus de 45 % de l'écran")


func test_settings_apply_text_size_to_the_tokens() -> void:
	var saved: String = Settings.values.text_size
	Settings.values.set_choice("taille_texte", "130")
	Settings.apply_ui()
	assert_almost_eq(UiTokens.text_scale, 1.3, 0.001)
	Settings.values.set_choice("taille_texte", saved)
	Settings.apply_ui()
	assert_almost_eq(UiTokens.text_scale, Settings.values.text_scale(), 0.001)


# --- couleurs -----------------------------------------------------------------------------------

func test_colorblind_palettes_change_the_bars_and_alerts() -> void:
	var green := UiTokens.color("PV_HAUT")
	var red := UiTokens.color("PV_BAS")
	for palette in ["rouge_vert", "bleu_jaune"]:
		UiTokens.set_palettes([palette])
		assert_ne(UiTokens.color("PV_HAUT"), green, palette)
		assert_ne(UiTokens.color("PV_BAS"), red, palette)


func test_health_colors_stay_apart_in_luminance() -> void:
	# Pour un œil qui confond le rouge et le vert, la barre se lit aussi à sa clarté.
	for palette in ["", "rouge_vert", "bleu_jaune"]:
		UiTokens.set_palettes([palette] if palette != "" else [])
		var high := UiTokens.color("PV_HAUT").get_luminance()
		var mid := UiTokens.color("PV_MOYEN").get_luminance()
		var low := UiTokens.color("PV_BAS").get_luminance()
		assert_gt(absf(high - low), 0.08, "%s : plein / presque vide" % palette)
		assert_gt(absf(mid - low), 0.08, "%s : moyen / presque vide" % palette)


func test_removing_palettes_restores_the_original_colors() -> void:
	var before := UiTokens.color("PV_BAS")
	UiTokens.set_palettes(["rouge_vert", "contraste_fort"])
	assert_ne(UiTokens.color("PV_BAS"), before)
	UiTokens.set_palettes([])
	assert_eq(UiTokens.color("PV_BAS"), before)
	assert_true(UiTokens.palette_overrides().is_empty())


func test_unknown_palette_is_ignored() -> void:
	var before := UiTokens.color("PV_BAS")
	UiTokens.set_palettes(["arc_en_ciel", ""])
	assert_eq(UiTokens.color("PV_BAS"), before)


func test_high_contrast_darkens_panels_and_lightens_secondary_text() -> void:
	var panel := UiTokens.color("NUIT")
	var soft := UiTokens.color("IVOIRE_DOUX")
	UiTokens.set_palettes(["contraste_fort"])
	assert_gt(UiTokens.color("NUIT").a, panel.a)
	assert_gt(UiTokens.color("IVOIRE_DOUX").get_luminance(), soft.get_luminance())
	assert_gte(_contrast(UiTokens.color("IVOIRE_DOUX"), UiTokens.color("NUIT_FORTE")), 7.0,
		"texte secondaire sur fond de panneau : AAA")


func test_default_text_colors_reach_aa_on_panels() -> void:
	for text in ["IVOIRE", "IVOIRE_DOUX", "OR", "TURQUOISE"]:
		var ratio := _contrast(UiTokens.color(text), UiTokens.color("NUIT_FORTE"))
		assert_gte(ratio, 4.5, "%s sur NUIT_FORTE" % text)


func test_settings_combine_colorblind_mode_then_contrast() -> void:
	var s := PlayerSettings.defaults()
	assert_eq(s.palettes(), [] as Array[String])
	assert_true(s.set_choice("daltonisme", "rouge_vert"))
	assert_eq(s.palettes(), ["rouge_vert"] as Array[String])
	s.set_switch("contraste_fort", true)
	assert_eq(s.palettes(), ["rouge_vert", "contraste_fort"] as Array[String])
	s.set_choice("daltonisme", "aucun")
	assert_eq(s.palettes(), ["contraste_fort"] as Array[String])


func test_accessibility_choices_survive_the_file_and_wrong_values_are_ignored() -> void:
	var s := PlayerSettings.defaults()
	s.set_choice("daltonisme", "bleu_jaune")
	s.set_switch("sous_titres", false)
	s.set_switch("contraste_fort", true)
	var back := PlayerSettings.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	assert_eq(back.colorblind, "bleu_jaune")
	assert_false(back.switch("sous_titres"))
	assert_true(back.switch("contraste_fort"))
	assert_eq(PlayerSettings.from_dict({"daltonisme": "violet"}).colorblind, "aucun")
	assert_true(PlayerSettings.defaults().switch("sous_titres"), "sous-titres montrés par défaut")
	assert_false(PlayerSettings.defaults().switch("contraste_fort"))


func test_battle_gauge_uses_the_active_palette() -> void:
	UiTokens.set_palettes(["rouge_vert"])
	assert_eq(UiTokens.color("PV_BAS"), Color("d55e00"))


## Rapport de contraste WCAG entre deux couleurs (la transparence du fond est ignorée).
func _contrast(a: Color, b: Color) -> float:
	var la := _relative(a)
	var lb := _relative(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)


func _relative(c: Color) -> float:
	var channel := func(v: float) -> float:
		return v / 12.92 if v <= 0.03928 else pow((v + 0.055) / 1.055, 2.4)
	return 0.2126 * channel.call(c.r) + 0.7152 * channel.call(c.g) + 0.0722 * channel.call(c.b)


func test_subtitles_switch_hides_walking_lines() -> void:
	var saved: bool = Settings.values.switch("sous_titres")
	var subtitle := WalkingSubtitle.new()
	add_child_autofree(subtitle)
	Settings.values.set_switch("sous_titres", false)
	subtitle.say("Alma", "Attends-moi.", 1.0)
	assert_false(subtitle.is_showing(), "coupés : rien ne s'affiche")
	Settings.values.set_switch("sous_titres", true)
	subtitle.say("Alma", "Attends-moi.", 1.0)
	assert_true(subtitle.is_showing())
	Settings.values.set_switch("sous_titres", saved)
