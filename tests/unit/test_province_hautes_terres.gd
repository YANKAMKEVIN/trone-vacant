extends GutTest
## L'Allégeance des Hautes Terres (dossier 10, sections 4, 5 et 7) : l'histoire seule (+17,5)
## refusée, une quête d'habitant fait jurer Mvondo, la parole double ajoute +25 et fait jurer
## Ayissi, Mvondo part de −20, Tamo suit le choix, la peur cachée (deux indices sur quatre), le Feu
## de berger.

const QUESTS: Array[String] = ["frere_collecteur", "feux_eteints", "laine_veuves", "chant_pierre"]
const CHOICES: Array[String] = ["hospitalite", "renvoi"]

var p: ProvinceAllegiance


func before_each() -> void:
	p = ProvinceAllegiance.load_province("hautes_terres")


func _play(acts: Array[String]) -> Dictionary:
	var flags := {}
	for a in acts:
		assert_true(p.apply_act(flags, a), a)
	return flags


func test_story_alone_is_refused() -> void:
	for choice in CHOICES:
		var flags := _play([choice, "ngambi_vaincue"] as Array[String])
		assert_almost_eq(p.value(flags), 17.5, 0.01, choice)
		assert_false(p.swear(flags))
		assert_eq(p.refusal_line(flags), "Le clan ne suit pas une guérisseuse. Pas encore. Reviens quand tu auras une armée.")


func test_one_villager_quest_is_enough_to_swear() -> void:
	for choice in CHOICES:
		for quest in QUESTS:
			var flags := _play([choice, "ngambi_vaincue", quest] as Array[String])
			assert_between(p.value(flags), 25.5, 27.5, "%s, %s" % [choice, quest])
			assert_true(p.swear(flags))


func test_the_double_word_adds_twenty_five() -> void:
	var without := _play(["hospitalite", "ngambi_vaincue"] as Array[String])
	var with := _play(["hospitalite", "ngambi_vaincue", "parole_double"] as Array[String])
	assert_almost_eq(p.value(with) - p.value(without), 25.0, 0.01)
	assert_true(p.swear(with), "la trahison déjouée suffit au serment (Ayissi)")
	var all := _play(["hospitalite", "ngambi_vaincue", "parole_double", "frere_collecteur", "feux_eteints",
		"laine_veuves", "chant_pierre"] as Array[String])
	assert_almost_eq(p.value(all), 78.5, 0.01, "environ +78,5 (dossier 10, 7.7)")


func test_mvondo_starts_ambitious_but_the_province_decides() -> void:
	assert_eq(p.close_value({}, "mvondo"), -20.0)
	var flags := _play(["renvoi", "ngambi_vaincue", "chant_pierre"] as Array[String])
	assert_eq(p.close_value(flags, "mvondo"), -20.0, "aucun acte ne le touche")
	assert_true(p.swear(flags), "il jure dès que la province atteint +20 : le serment sert son plan")


func test_tamo_follows_the_choice_and_the_betrayal() -> void:
	assert_eq(p.close_value(_play(["tamo_rejoint", "renvoi"] as Array[String]), "tamo"), 15.0)
	assert_eq(p.close_value(_play(["tamo_rejoint", "hospitalite"] as Array[String]), "tamo"), 7.0)
	assert_eq(p.close_value(_play(["tamo_rejoint", "renvoi", "parole_double"] as Array[String]), "tamo"), 20.0)


func test_only_the_choice_costs_a_camp() -> void:
	for row: Dictionary in p.data.actes:
		for camp: String in row.camps:
			if float(row.camps[camp]) < 0.0:
				assert_has(CHOICES, str(row.id), "seul le choix retire à un camp : %s" % row.id)


func test_two_clues_reveal_the_ambitious_chief() -> void:
	var flags := {}
	assert_true(p.note_clue(flags, "tribut_double"))
	assert_false(flags.has("peur.hautes_terres.soupcon"))
	assert_true(p.note_clue(flags, "vision_anneau"))
	assert_true(flags.get("peur.hautes_terres.soupcon", false))
	assert_eq(p.data.peur.indices, ["tribut_double", "cavalier", "jurer_tot", "vision_anneau"])


func test_shepherd_fire_grows_when_favourable() -> void:
	var flags := _play(["hospitalite", "ngambi_vaincue"] as Array[String])
	assert_eq(p.technique_factor(flags, "feu_de_berger"), 1.0)
	p.apply_act(flags, "laine_veuves")
	assert_eq(p.technique_factor(flags, "feu_de_berger"), 1.25)


func test_every_act_has_its_phrase_and_the_dossier_lines() -> void:
	for row: Dictionary in p.data.actes:
		assert_eq(p.mattered(_play([str(row.id)] as Array[String])), [str(row.phrase)] as Array[String], str(row.id))
	assert_eq(str(p.data.chef), "Mvondo")
	assert_eq(int(p.data.chapitre), 10)
	assert_has(ProvinceAllegiance.ids(), "hautes_terres")
	assert_false(JSON.stringify(p.data).contains("Alma"), "aucun « Alma » avant le chapitre 11")
