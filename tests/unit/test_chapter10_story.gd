extends GutTest
## Chapitre 10, l'histoire (dossier 10, lot 3) : douze étapes en scènes, la seconde trahison
## évitable (la grande quête ne s'ouvre qu'après deux indices et ne peut aboutir sans les lettres),
## le choix Hospitalité ou Renvoi, qui jure (Mvondo ou Ayissi), le Feu-signal rallumé dans tous les
## parcours, Tamo actif dès la vallée, les combats de jour ou de nuit, le raccord depuis le
## chapitre 9, aucun « Alma », aucun visage, aucun rapprochement entre le frère et les rumeurs, la
## Foudre fermée, les deux parcours du bot en CI.

const PLACES: Array[String] = ["sentier_falaises", "mbehla", "vallee", "bergeries", "falaises_aigles",
	"pierre_serment", "cretes_feux", "fort_col", "tour_feu_signal", "tour_mvondo"]


func _triggers(file: String) -> Array:
	return DataFile.load_dict("res://data/recit/declencheurs/%s.json" % file).get("declencheurs", [])


func _trigger(file: String, id: String) -> Dictionary:
	for t: Dictionary in _triggers(file):
		if str(t.id) == id:
			return t
	return {}


func _scene(id: String) -> Dictionary:
	return DataFile.load_dict("res://data/recit/scenes/%s.json" % id)


func _chapter_scenes() -> Array[String]:
	var out: Array[String] = []
	for file in DirAccess.get_files_at("res://data/recit/scenes"):
		if file.begins_with("ch10_"):
			out.append(file.get_basename())
	return out


func test_every_trigger_plays_a_known_scene_of_the_chapter() -> void:
	for place in PLACES:
		var list := _triggers(place)
		assert_false(list.is_empty(), place)
		for t: Dictionary in list:
			var id := str(t.recit)
			assert_true(id.begins_with("ch10_"), "%s : %s" % [place, id])
			assert_true(FileAccess.file_exists("res://data/recit/scenes/%s.json" % id), id)


func test_placed_fights_use_every_chapter10_encounter() -> void:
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
		if id.begins_with("ch10_"):
			assert_true(used.has(id), "rencontre posée : %s" % id)


func test_night_and_day_variants_follow_the_moment() -> void:
	assert_true(EncounterField.at_moment("", "nuit"))
	assert_true(EncounterField.at_moment("nuit", "nuit"))
	assert_false(EncounterField.at_moment("nuit", "matin"))
	assert_true(EncounterField.at_moment("!nuit", "matin"))
	assert_false(EncounterField.at_moment("!nuit", "nuit"))
	var catalog := BattleCatalog.shared().encounters
	for entry: Dictionary in DataFile.load_dict("res://data/battle/placements/bergeries.json").rencontres:
		var night := str(entry.get("moment", "")) == "nuit"
		assert_eq(str(catalog[str(entry.rencontre)].get("terrain", "")), "nuit_glacee" if night else "",
			"%s : Nuit glacée la nuit seulement" % entry.rencontre)
	var tower := DataFile.load_dict("res://data/battle/placements/tour_feu_signal.json").rencontres as Array
	assert_eq(tower.size(), 2, "Ngambi de nuit (Nuit glacée) ou de jour")


func test_the_great_quest_opens_after_two_clues_and_needs_the_letters() -> void:
	var tower := _trigger("mbehla", "tour")
	var flags := {"ch10.etape": "nuit", "deblocage.voie.voile": true}
	assert_false(StoryScene.holds(str(tower.si), flags), "pas de tour sans soupçon")
	var p := ProvinceAllegiance.load_province("hautes_terres")
	p.note_clue(flags, "tribut_double")
	assert_false(StoryScene.holds(str(tower.si), flags), "un indice ne suffit pas")
	p.note_clue(flags, "jurer_tot")
	assert_true(StoryScene.holds(str(tower.si), flags), "deux indices ouvrent la quête")
	var accuse := _trigger("mbehla", "ayissi")
	assert_false(StoryScene.holds(str(accuse.si), flags), "jamais d'accusation sans preuve")
	assert_true(StoryScene.holds(str(_trigger("mbehla", "ayissi_soupcon").si), flags))
	flags["hautes_terres.lettres"] = true
	assert_true(StoryScene.holds(str(accuse.si), flags), "avec les lettres d'Akissi")
	var text := JSON.stringify(_scene("ch10_q_parole_pierre"))
	assert_string_contains(text, "\"seconde_trahison_dejouee\":true")
	assert_string_contains(text, "\"acte\":\"parole_double\"")
	assert_string_contains(JSON.stringify(_scene("ch10_q_lettres")),
		"Une parole donnée à une voleuse de collier n'engage personne.")


func test_the_choice_sets_the_flag_read_by_chapters_12_and_14() -> void:
	var text := JSON.stringify(_scene("ch10_07_tempete"))
	assert_string_contains(text, "\"hautes_terres.choix\":\"hospitalite\"")
	assert_string_contains(text, "\"hautes_terres.choix\":\"renvoi\"")
	assert_string_contains(text, "Tu as gardé notre loi mieux que nous.")
	assert_string_contains(text, "Pour une fois, c'est eux qui descendent la montagne les mains vides.")


func test_who_swears_depends_on_the_betrayal() -> void:
	var text := JSON.stringify(_scene("ch10_12_serment"))
	assert_string_contains(text, "\"hautes_terres.jureur\":\"ayissi\"")
	assert_string_contains(text, "\"hautes_terres.jureur\":\"mvondo\"")
	assert_string_contains(text, "Moi, je te jure avec le troupeau, la laine et le sang.")
	assert_string_contains(text, "Je te le jure sur la Pierre.")
	assert_string_contains(text, "\"chapitre10.fini\":true")
	var flags := {"ch10.etape": "aube"}
	assert_true(StoryScene.holds(str(_trigger("mbehla", "serment_mvondo").si), flags))
	assert_false(StoryScene.holds(str(_trigger("mbehla", "serment_ayissi").si), flags))
	flags["seconde_trahison_dejouee"] = true
	assert_false(StoryScene.holds(str(_trigger("mbehla", "serment_mvondo").si), flags))
	assert_true(StoryScene.holds(str(_trigger("mbehla", "serment_ayissi").si), flags))


func test_the_signal_fire_is_lit_on_every_path() -> void:
	var text := JSON.stringify(_scene("ch10_11_ngambi"))
	assert_string_contains(text, "\"feu_signal.rallume\":true")
	assert_string_contains(text, "Tout le nord va le voir.")
	for t: Dictionary in _triggers("tour_feu_signal"):
		assert_false(str(t.get("si", "")).contains("choix"), "le Feu se rallume quel que soit le choix")


func test_tamo_joins_active_in_the_valley() -> void:
	var party := PartyState.from_dict({"chef": "sika", "actifs": ["sika", "ndeye", "coumba", "yande"]})
	var step := {"evenement": "rejoint", "combattant": "tamo", "niveau_relatif": 0, "actif": true}
	assert_true(PartyEvents.apply(party, "rejoint", step))
	assert_eq(party.active, ["sika", "ndeye", "coumba", "tamo"] as Array[String], "Tamo prend la place du dernier")
	assert_eq(party.reserve, ["yande"] as Array[String])
	var plain := PartyState.from_dict({"chef": "sika", "actifs": ["sika", "ndeye", "coumba", "yande"]})
	assert_true(PartyEvents.apply(plain, "rejoint", {"combattant": "tamo"}))
	assert_eq(plain.reserve, ["tamo"] as Array[String], "sans « actif », la réserve comme avant")
	assert_string_contains(JSON.stringify(_scene("ch10_03_tamo")), "\"actif\":true")


func test_the_fragment_gives_a_brother_without_name_or_face() -> void:
	var text := JSON.stringify(_scene("ch10_06_fragment"))
	assert_string_contains(text, "Ton frère a l'autre moitié.")
	assert_string_contains(text, "J'ai un frère.")
	assert_string_contains(text, "Tu ne vois pas son visage.")
	assert_string_contains(text, "\"deblocage.lien_vital\":true")
	assert_string_contains(text, "\"deblocage.pique_aigle\":true")
	for id in _chapter_scenes():
		var scene := JSON.stringify(_scene(id).etapes)
		assert_false(scene.contains("Alma"), id)
		for word in ["fils du vieux roi", "guerrier", "Kamé", "rumeur"]:
			assert_false(scene.contains(word), "%s : rien ne rapproche le frère de « %s »" % [id, word])


func test_lightning_stays_closed_all_chapter() -> void:
	for id: String in BattleCatalog.shared().encounters:
		if id.begins_with("ch10_"):
			assert_has(BattleCatalog.shared().encounters[id].get("verrous", []) as Array, "voie.foudre", id) \
				if id != "ch10_frere_tamo" else pass_test(id)
	for id in _chapter_scenes():
		assert_false(JSON.stringify(_scene(id)).contains("deblocage.voie.foudre"), id)


func test_chapter9_hands_over_to_sika_on_the_cliff_path() -> void:
	var text := JSON.stringify(_scene("ch9_12_serment"))
	assert_string_contains(text, "\"heros\":\"sika\"")
	assert_string_contains(text, "\"ch10.etape\":\"sentier\"")
	assert_string_contains(text, "\"lieu\":\"sentier_falaises\"")
	var start := DataFile.load_dict("res://data/debug_start/chapitre10.json")
	assert_eq(str(start.place), "sentier_falaises")
	assert_eq(str(start.flags["ch10.etape"]), "sentier")
	assert_string_contains(FileAccess.get_file_as_string("res://data/recit/chapitres.json"), "\"chapitre10\"")
	assert_eq(str(Chapters.current({"chapitre9.fini": true, "ch10.etape": "sentier"}).get("id", "")), "chapitre10")


func test_both_choices_day_and_night_are_played_by_the_bot() -> void:
	var host := BotJourney.load_journey("chapitre10")
	var sent := BotJourney.load_journey("chapitre10_renvoi")
	assert_has(host.expect_flags, "hautes_terres.choix=hospitalite")
	assert_has(host.expect_flags, "seconde_trahison_dejouee")
	assert_has(host.expect_flags, "hautes_terres.jureur=ayissi")
	assert_has(sent.expect_flags, "hautes_terres.choix=renvoi")
	assert_has(sent.expect_flags, "serment.hautes_terres=refuse")
	for j: BotJourney in [host, sent]:
		assert_has(j.expect_flags, "feu_signal.rallume")
		assert_has(j.expect_flags, "chapitre10.fini")
		assert_has(j.expect_flags, "tamo.compagnon")
	var ci := FileAccess.get_file_as_string("res://.github/workflows/ci.yml")
	assert_string_contains(ci, "tools/bot.sh chapitre10 --depart=chapitre10_hospitalite")
	assert_string_contains(ci, "tools/bot.sh chapitre10_renvoi --depart=chapitre10_renvoi")


## Bug trouvé en CI : au niveau 33, le bot de l'Hospitalité perdait contre Ngambi de nuit ; une
## défaite recharge la scène, donc le bot rejouait le chapitre en boucle jusqu'au délai. Les
## départs des bots ne sont jamais sous le niveau de la rencontre la plus haute du chapitre.
func test_bot_teams_are_never_below_the_hardest_encounter() -> void:
	var hardest := 0
	for id: String in BattleCatalog.shared().encounters:
		if id.begins_with("ch10_"):
			hardest = maxi(hardest, int(BattleCatalog.shared().encounters[id].get("niveau_equipe", 0)))
	assert_gt(hardest, 0)
	for name in ["chapitre10_hospitalite", "chapitre10_renvoi"]:
		var start := DataFile.load_dict("res://data/debug_start/%s.json" % name)
		for id: String in start.party.membres:
			var level := Progression.shared().level_of(int(start.party.membres[id].get("xp", 0)))
			assert_true(level >= hardest, "%s, %s : niveau %d < %d" % [name, id, level, hardest])
