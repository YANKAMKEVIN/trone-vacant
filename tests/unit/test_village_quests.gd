extends GutTest
## Les quêtes d'habitants facultatives des chapitres 3 et 4 [D] (11 décembre) : chacune s'ouvre
## pendant sa fenêtre (après l'exercice et avant le Chemin au chapitre 3 ; à Kossa avant le
## Rempart au chapitre 4), se finit par une récompense, laisse une ligne aux Chroniques, et ne
## touche pas à l'histoire principale (aucune scène principale ne pose ou ne lit « quete. »).
## Les bots des deux chapitres les jouent toutes.

const QUESTS := {
	"chapitre3": {"eau": ["cour_novices", "maison_soins"], "ruches": ["terrasses_source"],
		"fougeres": ["maison_soins", "gorge_echos"]},
	"chapitre4": {"riz": ["kossa"], "nim": ["kossa", "digue_kossa"], "pirogue": ["kossa", "digue_kossa"]},
}


func _triggers(place: String) -> Array:
	return DataFile.load_dict("res://data/recit/declencheurs/%s.json" % place).declencheurs


func _scene(id: String) -> Dictionary:
	return DataFile.load_dict("res://data/recit/scenes/%s.json" % id)


func test_each_quest_opens_in_its_window_and_ends_with_a_reward() -> void:
	for chapter: String in QUESTS:
		var window := "recit.ch3_03_exercice" if chapter == "chapitre3" else "recit.ch4_03_kossa"
		var closes := "!recit.ch3_06_chemin" if chapter == "chapitre3" else "!recit.ch4_05_rempart"
		for quest: String in QUESTS[chapter]:
			var scenes: Array[String] = []
			for place: String in QUESTS[chapter][quest]:
				for t: Dictionary in _triggers(place):
					if str(t.get("si", "")).contains("quete.%s" % quest):
						assert_string_contains(str(t.si), closes, "%s : %s" % [quest, t.id])
						scenes.append(str(t.recit))
			assert_gt(scenes.size(), 2, "%s : demande, tâche, retour" % quest)
			var text := ""
			for id in scenes:
				text += JSON.stringify(_scene(id).etapes)
			assert_string_contains(text, "\"quete.%s\":\"finie\"" % quest)
			assert_true(text.contains("\"evenement\":\"objet\"") or text.contains("\"evenement\":\"cauris\""), quest)
			if chapter == "chapitre3" and quest != "fougeres":
				assert_true(_opens_after(QUESTS[chapter][quest], quest, window), quest)


func _opens_after(places: Array, quest: String, window: String) -> bool:
	for place: String in places:
		for t: Dictionary in _triggers(place):
			if str(t.get("si", "")).contains("!quete.%s" % quest):
				return str(t.si).contains(window)
	return false


func test_the_main_story_never_reads_the_quests() -> void:
	var dir := DirAccess.open("res://data/recit/scenes")
	for file in dir.get_files():
		if not file.ends_with(".json") or file.contains("_q_"):
			continue
		assert_false(FileAccess.get_file_as_string("res://data/recit/scenes/" + file).contains("quete.eau"), file)
		assert_false(FileAccess.get_file_as_string("res://data/recit/scenes/" + file).contains("quete.riz"), file)


func test_chronicles_and_bots_follow_every_quest() -> void:
	var chronicles := JSON.stringify(ChroniclesModel.data().recit)
	for chapter: String in QUESTS:
		var bot := BotJourney.load_journey(chapter)
		for quest: String in QUESTS[chapter]:
			assert_string_contains(chronicles, "quete.%s=finie" % quest)
			assert_has(bot.expect_flags, "quete.%s=finie" % quest)
