extends GutTest
## Le récit du chapitre 5 (dossier 05, lot 4) : chaque déclencheur mène à une scène qui existe,
## les étapes s'ouvrent dans l'ordre, le choix qui divise ouvre la bonne entrée du Grenier, la
## promesse demande la peur cachée, et chaque voie compte ses actes dans l'Allégeance.

const PLACES: Array[String] = ["col_des_vents", "kelenga", "piste_termitieres", "camp_deserteurs",
	"falaises_vent", "abords_grenier", "grand_grenier", "toit_tour"]


func _trigger(place: String, id: String) -> Dictionary:
	for trigger in StoryCatalog.triggers(place):
		if str(trigger.id) == id:
			return trigger
	fail_test("%s : pas de déclencheur %s" % [place, id])
	return {}


func _open(place: String, id: String, flags: Dictionary) -> bool:
	return StoryScene.holds(str(_trigger(place, id).get("si", "")), flags)


func test_every_trigger_plays_a_known_scene() -> void:
	for place in PLACES:
		for trigger in StoryCatalog.triggers(place):
			assert_true(FileAccess.file_exists(StoryCatalog.scene_path(str(trigger.recit))),
				"%s, %s : %s" % [place, trigger.id, trigger.recit])


func test_the_chapter_follows_from_the_end_of_chapter_four() -> void:
	var flags := {"chapitre4.fini": true}
	assert_true(_open("cour_novices", "vers_chapitre5", flags))
	flags["ch5.etape"] = "col"
	assert_false(_open("cour_novices", "vers_chapitre5", flags), "une seule fois")
	var steps: Array = DataFile.load_dict(StoryCatalog.scene_path("ch5_00_raccord")).etapes
	var hero := false
	for step: Dictionary in steps:
		hero = hero or str(step.get("pose", {}).get("heros", "")) == "kame"
	assert_true(hero, "le raccord rend la main à Kamé")


func test_steps_open_in_order() -> void:
	var flags := {"ch5.etape": "kelenga", "ch5.pas": 2}
	assert_true(_open("kelenga", "assiatou", flags))
	assert_false(_open("kelenga", "koffi", flags), "Koffi après Dame Assiatou")
	flags["recit.ch5_02_assiatou"] = true
	assert_true(_open("kelenga", "koffi", flags))
	assert_false(_open("kelenga", "vers_abords", flags), "le Grenier attend l'étape 9")
	flags["ch5.pas"] = 9
	assert_true(_open("kelenga", "vers_abords", flags))
	assert_false(_open("grand_grenier", "escalier", flags), "la tour attend la garde de l'escalier")
	flags["ch5.pas"] = 10
	assert_true(_open("grand_grenier", "escalier", flags))


func test_the_divisive_choice_opens_the_right_door() -> void:
	assert_false(_open("abords_grenier", "caves", {"ch5.choix": "justice"}), "justice : la grande porte")
	assert_true(_open("abords_grenier", "caves", {"ch5.choix": "pardon"}))
	assert_true(_open("abords_grenier", "caves", {"ch5.choix": "mere"}))
	assert_false(_open("abords_grenier", "caves", {"ch5.choix": "mere", "chapitre5.fini": true}))
	assert_true(_open("abords_grenier", "grande_porte", {"ch5.choix": "pardon"}))


func test_the_promise_needs_the_hidden_fear() -> void:
	var flags := {"ch5.etape": "grenier", "ch5.pas": 9}
	assert_false(_open("kelenga", "assiatou_promesse", flags))
	assert_false(_open("grand_grenier", "cellule", flags), "Issa reste caché sans les indices")
	flags["peur.hautes_savanes.soupcon"] = true
	assert_true(_open("kelenga", "assiatou_promesse", flags))
	assert_true(_open("grand_grenier", "cellule", flags))
	flags["ch5.issa"] = "delivre"
	assert_false(_open("grand_grenier", "cellule", flags))


func test_the_mother_judges_only_after_her_quest() -> void:
	var scene := DataFile.load_dict(StoryCatalog.scene_path("ch5_07_conseil"))
	var jumps := 0
	for step: Dictionary in scene.etapes:
		if str(step.get("aller", "")) == "avec_mere":
			assert_eq(str(step.si), "quete.potiere=finie")
			jumps += 1
	assert_eq(jumps, 1)
	assert_false(_open("kelenga", "kadi_retour", {"quete.potiere": "fronde"}), "elle attend le camp")
	assert_true(_open("kelenga", "kadi_retour", {"quete.potiere": "fronde", "recit.ch5_05_camp": true, "ch5.pas": 6}))


## Les actes de chaque voie, rejoués dans l'Allégeance : la justice avec la tour de guet jure
## (25,5), l'histoire seule refuse (17,5), la voie de la mère avec Issa jure largement.
func test_each_path_ends_as_the_dossier_says() -> void:
	var province := ProvinceAllegiance.load_province("hautes_savanes")
	var paths := {
		"justice": [["tour_de_guet", "justice", "massamba_vaincu", "massamba_epargne"], "jure"],
		"histoire": [["justice", "massamba_vaincu"], "refuse"],
		"mere": [["tour_de_guet", "fils_potiere", "puits_muet", "jugement_mere", "issa_delivre",
			"massamba_vaincu", "massamba_remis"], "jure"],
		"trahie": [["pardon", "massamba_vaincu", "promesse_trahie"], "refuse"],
	}
	for name: String in paths:
		var flags := {}
		for act: String in paths[name][0]:
			assert_true(_scene_has_act(act), "%s : une scène pose l'acte %s" % [name, act])
			province.apply_act(flags, act)
		province.swear(flags)
		assert_eq(str(flags["serment.hautes_savanes"]), paths[name][1], name)


func _scene_has_act(act: String) -> bool:
	for file in DirAccess.get_files_at("res://data/recit/scenes"):
		if file.begins_with("ch5_") and file.ends_with(".json"):
			for step: Dictionary in DataFile.load_dict("res://data/recit/scenes/" + file).get("etapes", []):
				if str(step.get("evenement", "")) == "acte" and str(step.get("acte", "")) == act:
					return true
	return false


## La découverte du Tribut ouvre Assiatou, puis Koffi, sans gagner la province ni révéler Issa.
func test_arrival_tribute_and_assiatou_keep_the_progression_in_both_maps() -> void:
	var flags := {"ch5.etape": "col", "ch5.pas": 1}
	for id: String in ["ch5_01_col", "ch5_02_convoi", "ch5_02_assiatou"]:
		var runner := StoryRunner.new(StoryCatalog.shared().scene(id), flags)
		runner.start()
		var guard := 0
		while not runner.finished and guard < 40:
			runner.advance()
			guard += 1
		assert_true(runner.finished, id)
		assert_true(flags.get("recit." + id, false), "une seule lecture : " + id)
		if id == "ch5_02_convoi":
			assert_eq(str(flags["ch5.etape"]), "kelenga")
			assert_eq(int(flags["ch5.pas"]), 2)
			for map: String in ["kelenga", "savanes_region"]:
				assert_true(_open(map, "assiatou", flags), map)
				assert_false(_open(map, "koffi", flags), "Assiatou avant Koffi : " + map)
	for map: String in ["kelenga", "savanes_region"]:
		assert_true(_open(map, "koffi", flags), map)
	assert_false(flags.has("serment.hautes_savanes"))
	assert_false(flags.has("peur.hautes_savanes.soupcon"))
	assert_false(flags.has("ch5.issa"))
