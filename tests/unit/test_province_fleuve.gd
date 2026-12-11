extends GutTest
## L'Allégeance du Grand Fleuve (dossier 09, sections 4, 5 et 7) : l'histoire seule (+17,5)
## refusée, une quête d'habitant fait jurer, les Vannes ajoutent +25, la trahison ne retire rien,
## Yao entre −30 et −5, Ekwalla qui suit le choix, la peur cachée (deux indices), le Remous.

const QUESTS: Array[String] = ["messager", "mere_akwa", "sel_ndjock", "filets"]
const CHOICES: Array[String] = ["briser_chaine", "racheter_passage"]

var p: ProvinceAllegiance


func before_each() -> void:
	p = ProvinceAllegiance.load_province("grand_fleuve")


func _play(acts: Array[String]) -> Dictionary:
	var flags := {}
	for a in acts:
		assert_true(p.apply_act(flags, a), a)
	return flags


func test_story_alone_is_refused() -> void:
	for choice in CHOICES:
		var flags := _play([choice, "modou_chasse"] as Array[String])
		assert_almost_eq(p.value(flags), 17.5, 0.01, choice)
		assert_false(p.swear(flags))
		assert_eq(p.refusal_line(flags), "Tu as chassé Modou. Le fleuve, lui, a encore peur.")


func test_one_villager_quest_is_enough_to_swear() -> void:
	for choice in CHOICES:
		for quest in QUESTS:
			var flags := _play([choice, "modou_chasse", quest] as Array[String])
			assert_between(p.value(flags), 25.5, 27.5, "%s, %s" % [choice, quest])
			assert_true(p.swear(flags))


func test_the_vannes_add_twenty_five() -> void:
	var without := _play(["briser_chaine", "modou_chasse"] as Array[String])
	var with := _play(["briser_chaine", "modou_chasse", "vannes_reprises"] as Array[String])
	assert_almost_eq(p.value(with) - p.value(without), 25.0, 0.01)
	assert_true(p.swear(with))
	var all := _play(["briser_chaine", "modou_chasse", "vannes_reprises", "messager", "mere_akwa",
		"sel_ndjock", "filets"] as Array[String])
	assert_almost_eq(p.value(all), 78.5, 0.01, "environ +78,5 (dossier 09, 7.7)")


func test_the_betrayal_costs_no_loyalty() -> void:
	for row: Dictionary in p.data.actes:
		for camp: String in row.camps:
			if float(row.camps[camp]) < 0.0:
				assert_has(CHOICES, str(row.id), "seul le choix retire à un camp : %s" % row.id)
	assert_false(JSON.stringify(p.data.actes).contains("trahison"))


func test_yao_ends_between_minus_thirty_and_minus_five() -> void:
	assert_eq(p.close_value({}, "yao"), -20.0)
	var lowest := _play(["briser_chaine", "modou_chasse"] as Array[String])
	var highest := _play(["racheter_passage", "modou_chasse", "gardes_epargnes"] as Array[String])
	assert_eq(p.close_value(lowest, "yao"), -30.0)
	assert_eq(p.close_value(highest, "yao"), -5.0)
	var every: Array[String] = []
	for row: Dictionary in p.data.actes:
		every.append(str(row.id))
	every.erase("briser_chaine")
	for ch12 in ["seconde_chance", "peur_reglee", "yao_ecoute", "yao_presse", "ekwalla_pagaie"]:
		every.erase(ch12)  # actes du chapitre 12 (test_chapter12_rally)
	assert_lt(p.close_value(_play(every), "yao"), 40.0, "jamais à +40 au chapitre 9")


func test_ekwalla_follows_the_choice() -> void:
	assert_eq(p.close_value(_play(["ekwalla_rejoint", "briser_chaine"] as Array[String]), "ekwalla"), 15.0)
	assert_eq(p.close_value(_play(["ekwalla_rejoint", "racheter_passage"] as Array[String]), "ekwalla"), 7.0)
	assert_eq(p.close_value(_play(["ekwalla_rejoint", "ekwalla_ignore"] as Array[String]), "ekwalla"), 5.0)


func test_two_clues_of_the_betrayal_reveal_the_vannes() -> void:
	var flags := {}
	assert_true(p.note_clue(flags, "regard"))
	assert_false(flags.has("peur.grand_fleuve.soupcon"))
	assert_true(p.note_clue(flags, "lanterne"))
	assert_true(flags.get("peur.grand_fleuve.soupcon", false))


func test_remous_grows_when_favourable() -> void:
	var flags := _play(["briser_chaine", "modou_chasse"] as Array[String])
	assert_eq(p.technique_factor(flags, "remous_ekwalla"), 1.0)
	p.apply_act(flags, "filets")
	assert_eq(p.technique_factor(flags, "remous_ekwalla"), 1.25)


func test_every_act_has_its_phrase_and_the_dossier_lines() -> void:
	for row: Dictionary in p.data.actes:
		assert_eq(p.mattered(_play([str(row.id)] as Array[String])), [str(row.phrase)] as Array[String], str(row.id))
	assert_eq(str(p.data.chef), "Mère Étondè")
	assert_has(ProvinceAllegiance.ids(), "grand_fleuve")
	assert_false(JSON.stringify(p.data).contains("Alma"), "aucun « Alma » avant le chapitre 11")
