extends GutTest
## Chapitre 6, l'histoire (dossier 06, lot 3) : douze étapes en scènes, les deux passages Voilés
## valides, les combats placés qui existent, le raccord depuis la fin du chapitre 5, les deux
## parcours du bot (Brume et Jour) en CI.

const PLACES: Array[String] = ["chenal_roseaux", "mbanda", "rizieres_terrasses", "ilot_pecheurs",
	"puits_eteints", "grand_puits", "colonne_puits"]


func _triggers(file: String) -> Array:
	return DataFile.load_dict("res://data/recit/declencheurs/%s.json" % file).get("declencheurs", [])


func test_every_trigger_plays_a_known_scene_of_the_chapter() -> void:
	for place in PLACES + ["kelenga.ch6"]:
		var list := _triggers(place)
		assert_false(list.is_empty(), place)
		for t: Dictionary in list:
			var id := str(t.recit)
			assert_true(id.begins_with("ch6_"), "%s : %s" % [place, id])
			assert_true(FileAccess.file_exists("res://data/recit/scenes/%s.json" % id), id)


func test_the_veiled_passages_are_sound() -> void:
	for place in ["ilot_pecheurs", "grand_puits"]:
		var data := DataFile.load_dict("res://data/recit/discretion/%s.json" % place)
		var stealth := Stealth.from_data(data)
		assert_eq(stealth.validate(), [] as Array[String], place)
		assert_string_contains(str(data.si), "ch6.etape=", place)


func test_placed_fights_use_chapter6_encounters() -> void:
	var encounters := BattleCatalog.shared().encounters
	for place in PLACES:
		var path := "res://data/battle/placements/%s.json" % place
		if not FileAccess.file_exists(path):
			continue
		for entry: Dictionary in DataFile.load_dict(path).rencontres:
			assert_true(encounters.has(str(entry.rencontre)), str(entry.rencontre))


func test_the_choice_lights_the_wells_only_in_the_mist() -> void:
	var council := DataFile.load_dict("res://data/recit/scenes/ch6_07_conseil.json")
	var text := JSON.stringify(council)
	assert_string_contains(text, "lacs.puits_rallumes")
	assert_string_contains(text, "\"acte\":\"brume\"")
	assert_string_contains(text, "\"acte\":\"jour\"")


func test_chapter5_hands_over_to_sika() -> void:
	var t: Dictionary = _triggers("kelenga.ch6")[0]
	assert_eq(str(t.si), "chapitre5.fini & !ch6.etape")
	var flags := {"chapitre5.fini": true}
	assert_true(StoryScene.holds(str(t.si), flags))
	flags["ch6.etape"] = "chenal"
	assert_false(StoryScene.holds(str(t.si), flags))


func test_both_branches_are_played_by_the_bot() -> void:
	var mist := BotJourney.load_journey("chapitre6")
	var day := BotJourney.load_journey("chapitre6_jour")
	assert_has(mist.expect_flags, "serment.lacs_de_brume=jure")
	assert_has(mist.expect_flags, "lacs.choix=brume")
	assert_has(day.expect_flags, "serment.lacs_de_brume=refuse")
	assert_has(day.expect_flags, "lacs.choix=jour")
	var ci := FileAccess.get_file_as_string("res://.github/workflows/ci.yml")
	assert_string_contains(ci, "tools/bot.sh chapitre6 --depart=chapitre6")
	assert_string_contains(ci, "tools/bot.sh chapitre6_jour --depart=chapitre6_jour")
