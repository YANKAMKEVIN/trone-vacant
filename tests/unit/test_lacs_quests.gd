extends GutTest
## Les quatre quêtes d'habitants du chapitre 6 [D] (dossier 06, section 7.2) : chacune s'ouvre à
## Mbanda pendant les soins ou la nuit, se joue pendant le chapitre (terrasses, puits éteints,
## Mbanda la nuit), se rend la nuit à Mbanda, et donne son acte d'Allégeance aux Lacs. Leurs
## drapeaux portent « lacs_ » pour ne pas se mêler aux quêtes de Kossa (« quete.pirogue » au ch. 4).
## Le bot de la Brume les joue toutes ; celui du Jour n'en joue aucune (l'histoire seule : refus).

const QUESTS := {
	"lacs_grenier": {"acte": "grenier", "places": ["mbanda", "rizieres_terrasses"]},
	"lacs_pirogue": {"acte": "pirogue", "places": ["mbanda", "puits_eteints"]},
	"lacs_remedes": {"acte": "remedes", "places": ["mbanda", "rizieres_terrasses"]},
	"lacs_cache": {"acte": "cache_cache", "places": ["mbanda"]},
}
const STEPS := ["ch6.etape=soins", "ch6.etape=sadio", "ch6.etape=puits", "ch6.etape=nuit"]


func _triggers(place: String) -> Array:
	return DataFile.load_dict("res://data/recit/declencheurs/%s.json" % place).declencheurs


func _scene(id: String) -> Dictionary:
	return DataFile.load_dict("res://data/recit/scenes/%s.json" % id)


func _quest_scenes(quest: String) -> Array[String]:
	var scenes: Array[String] = []
	for place: String in QUESTS[quest].places:
		for t: Dictionary in _triggers(place):
			if str(t.get("si", "")).contains("quete.%s" % quest):
				var si := str(t.si)
				assert_true(STEPS.any(func(s: String) -> bool: return si.begins_with(s)), "%s : %s" % [quest, t.id])
				scenes.append(str(t.recit))
	return scenes


func test_each_quest_is_given_played_and_returned_inside_the_chapter() -> void:
	for quest: String in QUESTS:
		var scenes := _quest_scenes(quest)
		assert_gt(scenes.size(), 2, "%s : demande, tâche, retour" % quest)
		var text := ""
		for id in scenes:
			text += JSON.stringify(_scene(id).etapes)
		assert_string_contains(text, "\"quete.%s\":\"finie\"" % quest)
		assert_string_contains(text, "\"acte\":\"%s\"" % QUESTS[quest].acte)


func test_every_village_act_of_the_lakes_has_its_quest() -> void:
	var p := ProvinceAllegiance.load_province("lacs_de_brume")
	var ids: Array[String] = []
	for row: Dictionary in p.data.actes:
		ids.append(str(row.id))
	for quest: String in QUESTS:
		assert_has(ids, QUESTS[quest].acte)


func test_the_lake_quests_never_reuse_the_kossa_flags() -> void:
	for quest: String in QUESTS:
		for id in _quest_scenes(quest):
			var text := JSON.stringify(_scene(id))
			assert_false(text.contains("\"quete.pirogue\""), id)
			assert_false(text.contains("\"quete.riz\""), id)


func test_the_brume_bot_plays_them_all_and_the_day_bot_none() -> void:
	var brume := BotJourney.load_journey("chapitre6")
	var jour := BotJourney.load_journey("chapitre6_jour")
	for quest: String in QUESTS:
		assert_has(brume.expect_flags, "quete.%s=finie" % quest)
		assert_does_not_have(jour.expect_flags, "quete.%s=finie" % quest)
	assert_has(brume.expect_flags, "serment.lacs_de_brume=jure")
	assert_has(jour.expect_flags, "serment.lacs_de_brume=refuse")
