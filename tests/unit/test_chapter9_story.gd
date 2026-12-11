extends GutTest
## Chapitre 9, l'histoire (dossier 09, lot 3) : douze étapes en scènes, la trahison écrite, le choix
## Briser ou Racheter, Modou vivant, la quête des Vannes fermée après l'étape 10, aucun « Alma »,
## les deux parcours du bot en CI.

const PLACES: Array[String] = ["piste_limon", "itondo", "mangrove", "iles_basses", "gue_hippopotames",
	"ile_paletuviers", "salines", "peage_pointe", "vannes", "tour_chaine", "salle_peage"]


func _triggers(file: String) -> Array:
	return DataFile.load_dict("res://data/recit/declencheurs/%s.json" % file).get("declencheurs", [])


func _scene(id: String) -> Dictionary:
	return DataFile.load_dict("res://data/recit/scenes/%s.json" % id)


func _chapter_scenes() -> Array[String]:
	var out: Array[String] = []
	for file in DirAccess.get_files_at("res://data/recit/scenes"):
		if file.begins_with("ch9_"):
			out.append(file.get_basename())
	return out


func test_every_trigger_plays_a_known_scene_of_the_chapter() -> void:
	for place in PLACES:
		var list := _triggers(place)
		assert_false(list.is_empty(), place)
		for t: Dictionary in list:
			var id := str(t.recit)
			assert_true(id.begins_with("ch9_"), "%s : %s" % [place, id])
			assert_true(FileAccess.file_exists("res://data/recit/scenes/%s.json" % id), id)


func test_placed_fights_use_chapter9_encounters() -> void:
	var encounters := BattleCatalog.shared().encounters
	var used := {}
	for place in PLACES:
		var path := "res://data/battle/placements/%s.json" % place
		if not FileAccess.file_exists(path):
			continue
		for entry: Dictionary in DataFile.load_dict(path).rencontres:
			assert_true(encounters.has(str(entry.rencontre)), str(entry.rencontre))
			used[str(entry.rencontre)] = true
	for id: String in encounters:
		if id.begins_with("ch9_"):
			assert_true(used.has(id), "rencontre posée : %s" % id)


func test_the_betrayal_is_written_whatever_the_player_does() -> void:
	var ambush := _scene("ch9_08_embuscade")
	var text := JSON.stringify(ambush)
	assert_string_contains(text, "premiere_trahison")
	assert_string_contains(text, "ch9.pa_eboa_mort")
	var t: Dictionary = _triggers("ile_paletuviers")[0]
	assert_eq(str(t.si), "ch9.etape=embuscade", "aucune condition sur les indices")
	for step: Dictionary in ambush.etapes:
		if step.has("aller") and step.has("si"):
			assert_false(str(step.si).contains("indice"), "les indices ne changent rien")
			assert_false(str(step.si).contains("trahison"))


func test_the_ambush_can_never_be_lost() -> void:
	var enc: Dictionary = BattleCatalog.shared().encounters["ch9_embuscade"]
	assert_true(bool(enc.get("imperdable", false)))
	assert_true(enc.has("fuir"))


func test_the_choice_sets_the_flag_read_by_chapters_12_and_14() -> void:
	var text := JSON.stringify(_scene("ch9_09_aveu"))
	assert_string_contains(text, "\"fleuve.choix\":\"briser_chaine\"")
	assert_string_contains(text, "\"fleuve.choix\":\"racheter_passage\"")
	assert_string_contains(text, "\"acte\":\"briser_chaine\"")
	assert_string_contains(text, "\"acte\":\"racheter_passage\"")


func test_modou_always_lives() -> void:
	for id in ["ch9_11_tour", "ch9_11_salle"]:
		var text := JSON.stringify(_scene(id))
		assert_string_contains(text, "\"modou_vivant\":true", id)
		assert_string_contains(text, "\"acte\":\"modou_chasse\"", id)


func test_the_vannes_close_after_step_ten() -> void:
	for t: Dictionary in _triggers("salines") + _triggers("vannes"):
		if str(t.recit).begins_with("ch9_q_vannes"):
			assert_string_contains(str(t.si), "ch9.etape=salines", str(t.id))
	var flags := {"ch9.etape": "peage"}
	for t: Dictionary in _triggers("salines"):
		if str(t.id) == "vannes":
			assert_false(StoryScene.holds(str(t.si), flags), "plus de Vannes au péage")
	assert_string_contains(JSON.stringify(_scene("ch9_10_depart")), "\"fleuve.vannes\":\"modou\"",
		"non faites : la peur reste pour le chapitre 12")


func test_no_alma_and_no_face_in_the_closing_dream() -> void:
	for id in _chapter_scenes():
		assert_false(JSON.stringify(_scene(id)).contains("Alma"), id)
	var dream := JSON.stringify(_scene("ch9_12_serment"))
	assert_string_contains(dream, "ne vois pas son visage")


func test_the_chapter_is_listed_and_starts_at_the_mud_track() -> void:
	var start := DataFile.load_dict("res://data/debug_start/chapitre9.json")
	assert_eq(str(start.place), "piste_limon")
	assert_eq(str(start.flags["ch9.etape"]), "piste")
	assert_string_contains(FileAccess.get_file_as_string("res://data/recit/chapitres.json"), "\"chapitre9\"")
	assert_true(FileAccess.file_exists("res://data/recit/scenes/ch9_01_piste.json"))


func test_spared_toll_guards_are_recorded() -> void:
	var src := FileAccess.get_file_as_string("res://game/battle/encounter_field.gd")
	assert_string_contains(src, "\"rendu.\" + id")
	var text := JSON.stringify(_scene("ch9_11_tour"))
	assert_string_contains(text, "rendu.ponton_1")
	assert_string_contains(text, "\"acte\":\"gardes_epargnes\"")


func test_both_choices_are_played_by_the_bot() -> void:
	var chain := BotJourney.load_journey("chapitre9")
	var toll := BotJourney.load_journey("chapitre9_racheter")
	assert_has(chain.expect_flags, "serment.grand_fleuve=jure")
	assert_has(chain.expect_flags, "fleuve.choix=briser_chaine")
	assert_has(chain.expect_flags, "fleuve.vannes=reprises")
	assert_has(toll.expect_flags, "serment.grand_fleuve=refuse")
	assert_has(toll.expect_flags, "fleuve.choix=racheter_passage")
	assert_has(toll.expect_flags, "fleuve.vannes=modou")
	for j: BotJourney in [chain, toll]:
		assert_has(j.expect_flags, "premiere_trahison")
		assert_has(j.expect_flags, "modou_vivant")
		assert_has(j.expect_flags, "ch9.pa_eboa_mort")
	var ci := FileAccess.get_file_as_string("res://.github/workflows/ci.yml")
	assert_string_contains(ci, "tools/bot.sh chapitre9 --depart=chapitre9_briser")
	assert_string_contains(ci, "tools/bot.sh chapitre9_racheter --depart=chapitre9_racheter")
