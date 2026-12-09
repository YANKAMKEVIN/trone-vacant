extends GutTest
## Jetons de la bible UI/UX : présents, lisibles, et conformes à ses interdits.


func test_colors_of_the_bible() -> void:
	assert_eq(UiTokens.color("TURQUOISE"), Color("3fd9c8"))
	assert_almost_eq(UiTokens.color("NUIT").a, 0.84, 0.01)
	for name in ["NUIT", "NUIT_FORTE", "LAITON", "OR", "TURQUOISE", "LUEUR", "IVOIRE",
			"IVOIRE_DOUX", "BRAISE", "PV_HAUT", "PV_MOYEN", "PV_BAS", "ENERGIE"]:
		assert_true((UiTokens.data().colors as Dictionary).has(name), name)


func test_unknown_color_is_loud() -> void:
	assert_eq(UiTokens.color("ROSE"), Color.MAGENTA)
	assert_push_error("Jeton de couleur inconnu")


func test_bible_minimums() -> void:
	assert_true(UiTokens.size("cible_min") >= 128.0, "cible tactile ≥ 128 px (48 dp)")
	assert_true(UiTokens.size("bouton_action") >= UiTokens.size("cible_min"))
	for size: int in (UiTokens.data().font_sizes as Dictionary).values():
		assert_true(size >= UiTokens.size("texte_min"), "texte ≥ 24 px")


func test_touch_stick_uses_tokens() -> void:
	var stick := TouchStick.new()
	assert_eq(stick.radius, 130.0)
	stick.free()
