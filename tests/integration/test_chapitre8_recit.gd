extends GutTest
## Le récit du chapitre 8 (dossier 08, lot 4) : chaque déclencheur mène à une scène qui existe, le
## chapitre suit la fin des Collines de Fer, les étapes s'ouvrent dans l'ordre, le choix ouvre la
## bonne porte de la montée, le faux message retire deux éclaireurs à Zoa, Bakary promet sans voir
## le collier, aucun texte ne nomme « Alma », et chaque voie compte ses actes dans l'Allégeance.

const PLACES: Array[String] = ["lisiere", "ekok", "couvert", "camp_rebelle", "vieux_fromager",
	"ravin_rouge", "montee", "bois_sacre", "clairiere_armes", "lisiere_brulee"]


func _trigger(place: String, id: String) -> Dictionary:
	for trigger in StoryCatalog.triggers(place):
		if str(trigger.id) == id:
			return trigger
	fail_test("%s : pas de déclencheur %s" % [place, id])
	return {}


func _open(place: String, id: String, flags: Dictionary) -> bool:
	return StoryScene.holds(str(_trigger(place, id).get("si", "")), flags)


func _scenes() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for file in DirAccess.get_files_at("res://data/recit/scenes"):
		if file.begins_with("ch8_") and file.ends_with(".json"):
			out.append(DataFile.load_dict("res://data/recit/scenes/" + file))
	return out


func _steps(scene_id: String) -> Array:
	return DataFile.load_dict(StoryCatalog.scene_path(scene_id)).etapes


func test_every_trigger_plays_a_known_scene() -> void:
	for place in PLACES:
		for trigger in StoryCatalog.triggers(place):
			assert_true(FileAccess.file_exists(StoryCatalog.scene_path(str(trigger.recit))),
				"%s, %s : %s" % [place, trigger.id, trigger.recit])


func test_the_chapter_follows_from_the_iron_hills() -> void:
	var flags := {"chapitre7.fini": true}
	assert_true(_open("sombe", "dormir", flags))
	flags["ch8.etape"] = "lisiere"
	assert_false(_open("sombe", "dormir", flags), "une seule fois")
	var hero := false
	for step: Dictionary in _steps("ch8_00_raccord"):
		hero = hero or str(step.get("pose", {}).get("heros", "")) == "sika"
	assert_true(hero, "le raccord rend la main à Sika")


## La fin du chapitre passe la main à Kamé, au début du chapitre 9 (piste de limon).
func test_the_end_leads_to_the_great_river() -> void:
	var flags := {}
	var place := ""
	for step: Dictionary in _steps("ch8_12_serment"):
		flags.merge(step.get("pose", {}), true)
		place = str(step.get("lieu", place))
	assert_true(flags.get("chapitre8.fini", false))
	assert_eq(str(flags.get("heros", "")), "kame")
	assert_eq(str(flags.get("ch9.etape", "")), "piste")
	assert_eq(place, "piste_limon")
	assert_true(_open("piste_limon", "arrivee", flags), "la scène d'arrivée du chapitre 9 se lance")


func test_steps_open_in_order() -> void:
	var flags := {"ch8.etape": "ekok", "ch8.pas": 2}
	assert_true(_open("ekok", "ma_ekobo", flags))
	assert_false(_open("ekok", "vers_couvert", flags), "le couvert attend le premier soir")
	flags.merge({"ch8.etape": "couvert", "ch8.pas": 4, "recit.ch8_03_soir": true}, true)
	assert_true(_open("ekok", "vers_couvert", flags))
	assert_false(_open("couvert", "vers_fromager", flags), "le vieux fromager attend Yandé")
	assert_false(_open("ekok", "vers_montee", flags), "la montée attend le Ravin rouge")
	flags["ch8.pas"] = 10
	assert_true(_open("ekok", "vers_montee", flags))


func test_the_choice_opens_the_right_summit() -> void:
	var bois := {"ch8.choix": "bois", "ch8.pas": 10}
	var paix := {"ch8.choix": "paix", "ch8.pas": 10}
	assert_true(_open("montee", "vers_bois", bois))
	assert_false(_open("montee", "vers_clairiere", bois))
	assert_true(_open("montee", "vers_clairiere", paix))
	assert_false(_open("montee", "vers_bois", paix))


## Le choix change les scènes, pas la force de la province (dossier 08, 4.1 et 11).
func test_the_choice_does_not_change_the_army() -> void:
	var province := ProvinceAllegiance.load_province("foret_racines")
	var values: Array[float] = []
	for act: String in ["bois_sacre", "paix_des_armes"]:
		var flags := {}
		province.apply_act(flags, act)
		province.apply_act(flags, "zoa_vaincu")
		values.append(province.value(flags))
	assert_almost_eq(values[0], values[1], 0.01)


func test_the_false_message_leaves_two_scouts_behind() -> void:
	var data := DataFile.load_dict("res://data/battle/rencontres.json")
	for pair: Array in [["ch8_zoa_bois", "ch8_zoa_bois_leurre"], ["ch8_zoa_clairiere", "ch8_zoa_clairiere_leurre"]]:
		var full: Array = data[pair[0]].ennemis
		var lured: Array = data[pair[1]].ennemis
		assert_eq(full.size() - lured.size(), 2, pair[0])
		var scouts := full.filter(func(e: Dictionary) -> bool: return str(e.id) == "eclaireur_foret")
		assert_eq(scouts.size(), 2, "%s : deux éclaireurs" % pair[0])
		assert_false(lured.any(func(e: Dictionary) -> bool: return str(e.id) == "eclaireur_foret"))
	for scene_id: String in ["ch8_11_zoa_bois", "ch8_11_zoa_clairiere"]:
		var jumps := _steps(scene_id).filter(func(s: Dictionary) -> bool: return str(s.get("aller", "")) == "leurre")
		assert_eq(jumps.size(), 1, scene_id)
		assert_eq(str(jumps[0].si), "ch8.leurre", scene_id)


func test_bakary_promises_without_seeing_the_necklace() -> void:
	var flags := {}
	for step: Dictionary in _steps("ch8_12_bakary"):
		flags.merge(step.get("pose", {}), true)
	assert_true(flags.get("bakary_promesse", false))
	assert_false(flags.get("bakary_a_vu_collier", true), "Bakary ne voit pas le collier")
	for scene in _scenes():
		for step: Dictionary in scene.etapes:
			assert_false(bool(step.get("pose", {}).get("bakary_a_vu_collier", false)), str(scene.id))


func test_no_text_names_alma() -> void:
	for scene in _scenes():
		var text := JSON.stringify(scene.etapes)
		assert_false(text.contains("Alma"), "%s nomme Alma" % scene.id)
		for step: Dictionary in scene.etapes:
			assert_ne(str(step.get("dit", "")), "alma", "%s : Alma parle" % scene.id)
	var chronicle := JSON.stringify(DataFile.load_dict("res://data/chroniques/chroniques.json").recit.chapitre8)
	assert_false(chronicle.contains("Alma"))


## Les actes de chaque voie, rejoués dans l'Allégeance (dossier 08, 7.7) : l'histoire seule
## refuse (17,5), une quête d'habitant suffit pour le serment, les quêtes et la source jurent large.
func test_each_path_ends_as_the_dossier_says() -> void:
	var province := ProvinceAllegiance.load_province("foret_racines")
	var paths := {
		"histoire": [["bois_sacre", "zoa_vaincu"], "refuse"],
		"une_quete": [["paix_des_armes", "zoa_vaincu", "grand_calao"], "jure"],
		"tout": [["paix_des_armes", "oreille_de_zoa", "blesses_du_camp", "racines_qui_parlent",
			"source_liberee", "zoa_vaincu"], "jure"],
	}
	for name: String in paths:
		var flags := {}
		for act: String in paths[name][0]:
			assert_true(_scene_has_act(act), "%s : une scène pose l'acte %s" % [name, act])
			province.apply_act(flags, act)
		province.swear(flags)
		assert_eq(str(flags["serment.foret_racines"]), paths[name][1], name)


func test_bots_play_both_choices() -> void:
	for pair: Array in [["chapitre8_bois", "ch8.choix=bois"], ["chapitre8_paix", "ch8.choix=paix"]]:
		var bot := DataFile.load_dict("res://data/bot/%s.json" % pair[0])
		assert_true(pair[1] in bot.expect_flags, pair[0])
		assert_true("bakary_promesse" in bot.expect_flags, pair[0])
		assert_true(FileAccess.file_exists("res://data/debug_start/%s.json" % pair[0]), pair[0])


func _scene_has_act(act: String) -> bool:
	for scene in _scenes():
		for step: Dictionary in scene.etapes:
			if str(step.get("evenement", "")) == "acte" and str(step.get("acte", "")) == act:
				return true
	return false
