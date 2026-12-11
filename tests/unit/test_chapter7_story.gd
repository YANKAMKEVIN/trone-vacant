extends GutTest
## Le récit du chapitre 7 (dossier 07, section 4) : la province des Collines de Fer jure à +20 ;
## l'histoire seule (choix et Colosse) ne suffit pas (refus poli), une quête d'habitant en plus
## suffit, un forgeron pendu rend le refus froid ; deux indices sur trois éveillent le soupçon de
## la dette ; le chapitre suit la province et se termine par `chapitre7.fini`.

const P: String = "collines_de_fer"


func _province() -> ProvinceAllegiance:
	return ProvinceAllegiance.load_province(P)


func test_the_story_alone_is_not_enough() -> void:
	var province := _province()
	for choice in ["lame_felee", "fourneau_eteint"]:
		var flags := {}
		province.apply_act(flags, choice)
		province.apply_act(flags, "colosse_vaincu")
		assert_almost_eq(province.value(flags), 17.5, 0.01, choice)
		province.swear(flags)
		assert_eq(flags["serment.%s" % P], "refuse", choice)
		assert_eq(flags["serment.%s.refus" % P], "poli", choice)


func test_a_villager_quest_brings_the_oath() -> void:
	var province := _province()
	var flags := {}
	for act in ["lame_felee", "colosse_vaincu", "mineurs_sauves"]:
		province.apply_act(flags, act)
	assert_almost_eq(province.value(flags), 27.5, 0.01)
	assert_true(province.swear(flags))
	assert_eq(flags["serment.%s" % P], "jure")


func test_the_burnt_ledger_counts_for_both_camps() -> void:
	var province := _province()
	var flags := {}
	province.apply_act(flags, "registre_brule")
	assert_eq(province.camp_value(flags, "forgerons"), 25.0)
	assert_eq(province.camp_value(flags, "mineurs"), 25.0)


func test_a_hanged_smith_makes_the_refusal_cold() -> void:
	var province := _province()
	var flags := {}
	for act in ["fourneau_eteint", "colosse_vaincu", "forgeron_pendu"]:
		province.apply_act(flags, act)
	province.swear(flags)
	assert_eq(flags["serment.%s.refus" % P], "froid")


func test_abena_trusts_the_extinguished_furnace_more() -> void:
	var province := _province()
	var cold := {}
	province.apply_act(cold, "abena_recrutee")
	province.apply_act(cold, "lame_felee")
	var warm := {}
	province.apply_act(warm, "abena_recrutee")
	province.apply_act(warm, "fourneau_eteint")
	assert_eq(province.close_value(cold, "abena"), 7.0)
	assert_eq(province.close_value(warm, "abena"), 15.0)


func test_two_clues_of_three_wake_the_suspicion() -> void:
	var province := _province()
	var flags := {}
	province.note_clue(flags, "fenetre")
	assert_false(flags.has("peur.%s.soupcon" % P))
	province.note_clue(flags, "sacs_scelles")
	assert_true(flags.get("peur.%s.soupcon" % P, false))


func test_the_chapter_is_listed_and_ends() -> void:
	var chapters: Array = DataFile.load_dict("res://data/recit/chapitres.json").chapitres
	var found := chapters.filter(func(c: Dictionary) -> bool: return c.id == "chapitre7")
	assert_eq(found.size(), 1)
	assert_eq(int(found[0].numero), 7, "le climat des Collines au chapitre 7")
	var last: Array = DataFile.load_dict(StoryCatalog.scene_path("ch7_12_serment")).etapes
	assert_true(last.any(func(s: Dictionary) -> bool:
		return (s.get("pose", {}) as Dictionary).get("chapitre7.fini", false)))


## Les combats que le bot livre en suivant l'histoire sont gagnés par sa graine (les quêtes
## et le nid de braise, hors de son chemin, restent à la simulation).
func test_every_story_fight_is_won_by_the_bot_seed() -> void:
	for id: String in BattleCatalog.shared().encounters:
		if not id.begins_with("ch7_") or id in ["ch7_lezards_2", "ch7_soufflet", "ch7_patrouille_nuit"]:
			continue
		var b := BattleSim.play(BattleCatalog.shared(), id, 1, "normal")
		assert_eq(b.outcome, "victoire", id)
