extends GutTest
## Traduction ([I18n], docs/tech/traduction.md) : données et textes du code dans la langue
## choisie, clés techniques jamais traduites, caches vidés au changement de langue.


func after_each() -> void:
	I18n.set_language("fr")


func test_french_is_the_source() -> void:
	assert_eq(I18n.language(), "fr")
	assert_eq(I18n.t("Oui"), "Oui")
	assert_eq(str(PlayerSettings.data().get("langue", {}).get("nom", "")), "Langue")


func test_data_and_code_in_english() -> void:
	assert_true(I18n.set_language("en"))
	assert_eq(I18n.t("Oui"), "Yes")
	assert_eq(I18n.t("Texte sans traduction"), "Texte sans traduction", "un texte inconnu reste tel quel")
	var d := DataFile.load_dict("res://data/ui/reglages.json")
	assert_eq(str(d.langue.nom), "Language")
	var music: Dictionary = {}
	for v: Dictionary in d.volumes:
		if v.id == "musique":
			music = v
	assert_eq(str(music.nom), "Music", "le nom affiché se traduit")
	assert_eq(str(music.bus), "Musique", "le bus audio est un identifiant : jamais traduit")
	assert_eq(str(music.id), "musique")


func test_identifiers_stay_french_in_stories() -> void:
	I18n.set_language("en")
	var catalog := StoryCatalog.shared()
	assert_eq(catalog.validate_all(), [] as Array[String], "les scènes restent valides en anglais")
	assert_eq(VerbLabels.text("SE CACHER"), "HIDE")
	assert_eq(VerbLabels.text("PARLER"), "TALK")


func test_a_scene_hour_and_look_bone_are_not_translated_as_words() -> void:
	var step := {"moment_3d": "nuit", "regard_os": "LeftHand", "texte": "nuit"}
	I18n._walk(step, {"nuit": "night", "LeftHand": "Left hand"})
	assert_eq(step.moment_3d, "nuit", "identifiant du climat, quelle que soit la langue du carton")
	assert_eq(step.regard_os, "LeftHand", "le regard conserve le vrai nom de l'os")
	assert_eq(step.texte, "night", "le mot affiché reste traduisible")


func test_caches_follow_the_language() -> void:
	assert_eq(str(PlayerSettings.data().langue.nom), "Langue")
	I18n.set_language("en")
	assert_eq(str(PlayerSettings.data().langue.nom), "Language", "le cache a été vidé")
	I18n.set_language("fr")
	assert_eq(str(PlayerSettings.data().langue.nom), "Langue")


func test_unknown_language_falls_back_to_french() -> void:
	I18n.set_language("en")
	I18n.set_language("xx")
	assert_eq(I18n.language(), "fr")


func test_first_language_from_phone() -> void:
	assert_eq(I18n.from_locale("fr_FR"), "fr")
	assert_eq(I18n.from_locale("fr"), "fr")
	assert_eq(I18n.from_locale("en_US"), "en")
	assert_eq(I18n.from_locale("de_DE"), "en", "une langue absente : l'anglais")


func test_language_kept_in_player_settings() -> void:
	var s := PlayerSettings.from_dict({"langue": "en"})
	assert_eq(s.language, "en")
	assert_eq(PlayerSettings.from_dict(s.to_dict()).language, "en")
	assert_eq(PlayerSettings.from_dict({"langue": "xx"}).language, "", "langue inconnue ignorée")


func test_launch_option() -> void:
	var o := LaunchOptions.parse(PackedStringArray(["--langue=en"]))
	assert_eq(o.language, "en")
	assert_true(o.unknown.is_empty())
	assert_true(LaunchOptions.is_ours("--langue=en"))


## Chaque `static var` du jeu est soit un cache de textes vidé au changement de langue, soit
## déclaré sans texte : un nouveau cache oublié afficherait des textes de l'ancienne langue.
func test_every_static_var_is_classified() -> void:
	var known: Array[String] = []
	known.append_array(I18n.CACHES)
	known.append_array(I18n.NO_TEXT)
	var found: Array[String] = []
	for root in ["res://core", "res://game"]:
		_scan(root, found)
	for entry in found:
		assert_has(known, entry, "%s : à ranger dans I18n.CACHES (textes) ou I18n.NO_TEXT" % entry)
	for entry in I18n.CACHES:
		assert_has(found, entry, "%s : n'existe plus, à retirer de I18n.CACHES" % entry)


func _scan(dir: String, out: Array[String]) -> void:
	for sub in DirAccess.get_directories_at(dir):
		_scan(dir + "/" + sub, out)
	var pattern := RegEx.create_from_string("^static var (\\w+)")
	for file in DirAccess.get_files_at(dir):
		if not file.ends_with(".gd"):
			continue
		var path := dir + "/" + file
		for line in FileAccess.get_file_as_string(path).split("\n"):
			var m := pattern.search(line)
			if m != null:
				out.append(path + ":" + m.get_string(1))


## L'objectif en cours est un drapeau de la partie : il reste en français dans la sauvegarde
## (une partie change de langue sans rien perdre) et se traduit à l'affichage.
func test_objective_kept_french_and_shown_translated() -> void:
	I18n.set_language("en")
	var scene: Dictionary = DataFile.load_dict(StoryCatalog.scene_path("ch10_02_festin"))
	var goals: Array = scene.etapes.filter(func(s: Dictionary) -> bool: return s.has("objectif"))
	assert_eq(str(goals[0].objectif), "Le foyer de la cour, puis la porte des vallées, à l'est",
		"gardé en français dans les données (et donc dans la partie)")
	assert_eq(I18n.shown(str(goals[0].objectif)), "The courtyard hearth, then the valley gate, to the east")
	var state := GameState.new()
	state.flags[StoryRunner.OBJECTIVE_FLAG] = "Tenir le gué avec Alma"
	var model := KingdomMenuModel.build(state, "", {"last_saved_unix": 0, "now_unix": 0, "write_status": OK, "can_write": true})
	assert_eq(model.objective, "Hold the ford with Alma")


func test_team_card_names_the_weapon_in_the_language() -> void:
	I18n.set_language("en")
	var catalog := BattleCatalog.shared()
	var c := Combatant.from_profile("kame", catalog.fighters["kame"], 0, 0)
	c.weapon = "lance"
	assert_gt(c.weapons.size(), 1, "Kamé porte plusieurs armes : la carte nomme celle en main")
	var card := TeamCard.new(c)
	add_child_autofree(card)
	assert_string_contains(card._detail.text, "Spear", "l'arme se traduit (jamais l'identifiant « Lance »)")
	assert_false(card._detail.text.contains("Lance"))


## Défaut des captures boutique : « HISTORIQUE » restait en français en anglais.
func test_dialogue_aid_buttons_follow_the_language() -> void:
	I18n.set_language("en")
	var panel := DialoguePanel.new()
	add_child_autofree(panel)
	assert_eq(panel.history_button.text, "HISTORY")
	assert_eq(panel.skip_button.text, "SKIP")
	I18n.set_language("fr")
	var fr_panel := DialoguePanel.new()
	add_child_autofree(fr_panel)
	assert_eq(fr_panel.history_button.text, "HISTORIQUE")
