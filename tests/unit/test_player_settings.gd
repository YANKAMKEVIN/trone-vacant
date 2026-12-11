extends GutTest
## Réglages du joueur : défauts des données, valeurs fausses ignorées, ancien fichier du socle lu.


func test_defaults_come_from_data() -> void:
	var s := PlayerSettings.defaults()
	assert_eq(s.volumes.get("musique"), 0.8)
	assert_eq(s.text_speed, "normale")
	assert_eq(s.text_size, "100")
	assert_true(s.switch("vibrations"))
	assert_false(s.switch("mouvements_reduits"))
	assert_eq(s.graphics_tier, "", "vide : le niveau du téléphone")


func test_round_trip() -> void:
	var s := PlayerSettings.defaults()
	s.set_volume("effets", 0.25)
	s.set_choice("vitesse_texte", "rapide")
	s.set_choice("taille_texte", "130")
	s.set_switch("gaucher", true)
	s.graphics_tier = "bas"
	var back := PlayerSettings.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	assert_eq(back.to_dict(), s.to_dict())
	assert_almost_eq(back.text_scale(), 1.3, 0.001)
	assert_eq(back.characters_per_second(), 80.0)


func test_wrong_values_keep_defaults() -> void:
	var s := PlayerSettings.from_dict({
		"volumes": {"musique": "fort", "effets": 7.0, "inconnu": 0.1},
		"vitesse_texte": "turbo",
		"taille_texte": 115,
		"interrupteurs": {"vibrations": "non", "gaucher": true},
		"graphics_tier": 3,
	})
	assert_eq(s.volumes.musique, 0.8)
	assert_eq(s.volumes.effets, 1.0, "borné à 1")
	assert_false(s.volumes.has("inconnu"))
	assert_eq(s.text_speed, "normale")
	assert_eq(s.text_size, "100")
	assert_true(s.switch("vibrations"))
	assert_true(s.switch("gaucher"))
	assert_eq(s.graphics_tier, "")


func test_reads_the_socle_settings_file() -> void:
	var s := PlayerSettings.from_dict({"graphics_tier": "moyen"})
	assert_eq(s.graphics_tier, "moyen", "le choix fait avant les Réglages est gardé")
	assert_eq(s.volumes.voix, 1.0)


func test_setters_refuse_unknown() -> void:
	var s := PlayerSettings.defaults()
	assert_false(s.set_volume("cloches", 0.5))
	assert_false(s.set_volume("musique", NAN))
	assert_false(s.set_choice("vitesse_texte", "turbo"))
	assert_false(s.set_choice("couleur", "rouge"))
	assert_false(s.set_switch("fly", true))
	assert_true(s.set_volume("musique", -1.0))
	assert_eq(s.volumes.musique, 0.0)


func test_silence_is_really_silent() -> void:
	assert_eq(PlayerSettings.linear_to_db_safe(0.0), -80.0)
	assert_almost_eq(PlayerSettings.linear_to_db_safe(1.0), 0.0, 0.001)


func test_defense_mode_is_kept_and_matches_the_combat_data() -> void:
	var s := PlayerSettings.defaults()
	assert_eq(s.defense, "normale", "au toucher par défaut")
	assert_true(s.set_choice("defense", "tres_large"))
	assert_false(s.set_choice("defense", "turbo"))
	var back := PlayerSettings.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	assert_eq(back.defense, "tres_large")
	assert_eq(PlayerSettings.from_dict({"defense": "n'importe"}).defense, "normale")
	assert_eq(PlayerSettings.from_dict({}).defense, "normale", "ancien fichier sans ce réglage")
	assert_eq(PlayerSettings.option_ids("defense"), BattleDefense.mode_ids(),
		"les Réglages proposent les modes du combat")
