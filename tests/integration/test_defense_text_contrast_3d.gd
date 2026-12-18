extends GutTest
## Le soutien réellement utilisé garde du contraste jusque sous les lettres de bord.


func _luminance(color: Color) -> float:
	var linear := color.srgb_to_linear()
	return linear.r * 0.2126 + linear.g * 0.7152 + linear.b * 0.0722


func test_real_defense_words_remain_readable_over_sky_foliage_and_bright_ground() -> void:
	var language := I18n.language()
	var support := CombatUi.defense_scrim_image()
	var ink := UiTokens.color("IVOIRE")
	for lang in ["fr", "en"]:
		I18n.set_language(lang)
		var words := [BattleTiming.text("defense_courte"), BattleTiming.text("sol_court"), BattleTiming.text("action_3d"),
			I18n.t("PARADE"), I18n.t("ESQUIVE"), I18n.t("SAUTER")]
		for i in words.size():
			var font := UiStyle.font(UiStyle.TEXT_FONT if i < 3 else UiStyle.TITLE_FONT)
			var fs := 34 if i < 4 else 28
			var origin := Vector2(700, 200)
			var bounds := CombatUi.defense_support_bounds(font, fs, words[i], origin)
			var width := font.get_string_size(words[i], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			assert_lt(bounds.size.y, 80.0, "soutien limité à une ligne")
			assert_lt(bounds.get_area(), 1920.0 * 1080.0 * 0.04)
			for x in [0.0, 0.5, 1.0]:
				for y in [0.0, 0.5, 1.0]:
					var point := origin + Vector2(width * x, -font.get_ascent(fs) + font.get_height(fs) * y)
					var uv := (point - bounds.position) / bounds.size
					var pixel := support.get_pixel(roundi(uv.x * (support.get_width() - 1)),
						roundi(uv.y * (support.get_height() - 1)))
					for backdrop in [Color.WHITE, Color("879b54"), Color("df9b5b")]:
						var behind := Color(backdrop.r * (1.0 - pixel.a) + pixel.r * pixel.a,
							backdrop.g * (1.0 - pixel.a) + pixel.g * pixel.a,
							backdrop.b * (1.0 - pixel.a) + pixel.b * pixel.a)
						var contrast := (_luminance(ink) + 0.05) / (_luminance(behind) + 0.05)
						assert_gte(contrast, 4.5, "%s %s, bord (%s,%s)" % [lang, words[i], x, y])
	assert_eq(support.get_pixel(0, 0).a, 0.0, "bord extérieur transparent")
	assert_eq(support.get_pixel(127, 31).a, 0.0)
	I18n.set_language(language)


func test_rounded_support_preserves_bounds_and_has_a_transparent_outer_perimeter() -> void:
	var image := CombatUi.defense_scrim_image()
	assert_eq(image.get_size(), Vector2i(128, 32), "même ressource locale, aucune grande surface")
	for x in image.get_width():
		assert_eq(image.get_pixel(x, 0).a, 0.0)
		assert_eq(image.get_pixel(x, 31).a, 0.0)
	for y in image.get_height():
		assert_eq(image.get_pixel(0, y).a, 0.0)
		assert_eq(image.get_pixel(127, y).a, 0.0)
	assert_lt(image.get_pixel(8, 4).a, image.get_pixel(64, 16).a, "angles fondus, pas de plateau rectangulaire jusqu’au bord")
