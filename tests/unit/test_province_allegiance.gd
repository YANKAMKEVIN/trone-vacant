extends GutTest
## L'Allégeance chiffrée des Hautes Savanes (dossier 05) : le tableau des parcours (mêmes choix,
## même résultat), chaque phrase de « Ce qui a compté », le refus quand seule l'histoire est
## jouée, la promesse trahie, Koffi entre −35 et +22, Nafi, la peur cachée, la technique.

const STORY_JUSTICE: Array[String] = ["justice", "massamba_vaincu"]
const QUESTS: Array[String] = ["tour_de_guet", "fils_potiere", "puits_muet", "la_borgne"]

var p: ProvinceAllegiance


func before_each() -> void:
	p = ProvinceAllegiance.load_province("hautes_savanes")


func _play(acts: Array[String]) -> Dictionary:
	var flags := {}
	for a in acts:
		assert_true(p.apply_act(flags, a), a)
	return flags


func test_story_alone_is_refused_politely() -> void:
	for choice in ["justice", "pardon"]:
		var flags := _play([choice, "massamba_vaincu"] as Array[String])
		assert_almost_eq(p.value(flags), 17.5, 0.01, choice)
		assert_eq(str(p.tier(flags).id), "neutre")
		assert_false(p.swear(flags))
		assert_eq(flags["serment.hautes_savanes"], "refuse")
		assert_eq(flags["serment.hautes_savanes.refus"], "poli")
		assert_eq(p.refusal_line(flags), "Tu as gagné un combat, prince. Pas encore un peuple.")


func test_story_and_one_quest_is_sworn() -> void:
	for quest in QUESTS:
		var flags := _play(STORY_JUSTICE + ([quest] as Array[String]))
		var v := p.value(flags)
		assert_between(v, 25.5, 29.5, quest)
		assert_eq(str(p.tier(flags).id), "favorable", quest)
		assert_true(p.swear(flags), quest)
		assert_eq(str(p.tier(flags).id), "jure")


func test_potter_and_mother_judgement() -> void:
	var flags := _play(["fils_potiere", "jugement_mere", "massamba_vaincu"] as Array[String])
	assert_almost_eq(p.value(flags), 29.5, 0.01)
	assert_true(p.swear(flags))


func test_everything_with_issa_is_about_eighty() -> void:
	var flags := _play(QUESTS + (["jugement_mere", "massamba_vaincu", "massamba_epargne", "issa_delivre"] as Array[String]))
	assert_between(p.value(flags), 75.0, 90.0)
	assert_true(p.swear(flags))


func test_broken_promise_is_refused_coldly() -> void:
	var flags := _play(STORY_JUSTICE + (["promesse_trahie"] as Array[String]))
	assert_almost_eq(p.value(flags), -7.5, 0.01)
	assert_eq(str(p.tier(flags).id), "neutre")
	assert_false(p.swear(flags))
	assert_eq(flags["serment.hautes_savanes.refus"], "froid")


func test_koffi_ends_between_minus_35_and_22() -> void:
	assert_eq(p.close_value({}, "koffi"), -20.0)
	var worst := _play(["pardon", "massamba_vaincu"] as Array[String])
	assert_eq(p.close_value(worst, "koffi"), -35.0)
	var best := _play(QUESTS + (["justice", "massamba_vaincu", "massamba_epargne", "issa_delivre"] as Array[String]))
	assert_eq(p.close_value(best, "koffi"), 22.0)
	assert_lt(p.close_value(best, "koffi"), 40.0, "Koffi ne se gagne pas ici")


func test_nafi_hates_the_tribute_more_than_the_deserters() -> void:
	assert_eq(p.close_value(_play(["justice"] as Array[String]), "nafi"), 20.0)
	assert_eq(p.close_value(_play(["pardon"] as Array[String]), "nafi"), 35.0)


func test_an_act_counts_once() -> void:
	var flags := _play(["tour_de_guet"] as Array[String])
	assert_false(p.apply_act(flags, "tour_de_guet"))
	assert_false(p.apply_act(flags, "inconnu"))
	assert_eq(p.camp_value(flags, "anciens"), 8.0)


func test_what_mattered_is_in_order_with_every_phrase() -> void:
	var flags := _play(["massamba_vaincu", "justice"] as Array[String])
	assert_eq(p.mattered(flags), ["Tu as vaincu le percepteur sur le toit de la tour.",
		"Tu as livré les déserteurs à Koffi."] as Array[String])
	for row: Dictionary in p.data.actes:
		var one := _play([str(row.id)] as Array[String])
		assert_eq(p.mattered(one), [str(row.phrase)] as Array[String], str(row.id))
	var dossier := {"justice": "Tu as livré les déserteurs à Koffi.",
		"pardon": "Tu as gardé les déserteurs sous ta protection.",
		"jugement_mere": "Tu as confié Bouba au jugement de Kadi, sous le regard du village."}
	for act: String in dossier:
		assert_eq(str(p._act(act).phrase), dossier[act], "phrase du dossier 05")


func test_two_clues_raise_the_suspicion() -> void:
	var flags := {}
	assert_true(p.note_clue(flags, "fronde_seuil"))
	assert_false(p.note_clue(flags, "fronde_seuil"))
	assert_false(flags.has("peur.hautes_savanes.soupcon"))
	assert_false(p.note_clue(flags, "inconnu"))
	assert_true(p.note_clue(flags, "enfant"))
	assert_true(flags.get("peur.hautes_savanes.soupcon", false))
	assert_eq(p.clues(flags), 2)


func test_province_technique_grows_when_favourable_or_sworn() -> void:
	var flags := _play(["justice"] as Array[String])
	assert_eq(p.technique_factor(flags, "poussiere_harmattan"), 1.0)
	p.apply_act(flags, "massamba_vaincu")
	p.apply_act(flags, "puits_muet")
	assert_eq(p.technique_factor(flags, "poussiere_harmattan"), 1.25)
	assert_eq(p.technique_factor(flags, "autre"), 1.0)
	p.swear(flags)
	assert_eq(p.technique_factor(flags, "poussiere_harmattan"), 1.25)


func test_tiers_follow_the_systems_file() -> void:
	var cases := {-100.0: "hostile", -40.0: "hostile", -39.0: "mefiant", -10.0: "mefiant",
		-9.0: "neutre", 19.0: "neutre", 20.0: "favorable", 100.0: "favorable"}
	for v: float in cases:
		var flags := {"allegeance.hautes_savanes.anciens": v, "allegeance.hautes_savanes.jeunes": v}
		assert_eq(str(p.tier(flags).id), cases[v], str(v))


func test_values_stay_within_bounds() -> void:
	var flags := {"allegeance.hautes_savanes.anciens": 95}
	p.apply_act(flags, "issa_delivre")
	assert_eq(p.camp_value(flags, "anciens"), 100.0)


func test_story_events_apply_through_the_director_hook() -> void:
	var flags := {}
	assert_true(ProvinceEvents.handles("acte"))
	assert_true(ProvinceEvents.apply(flags, "acte", {"province": "hautes_savanes", "acte": "pardon"}))
	assert_true(ProvinceEvents.apply(flags, "indice", {"province": "hautes_savanes", "indice": "enfant"}))
	assert_true(ProvinceEvents.apply(flags, "serment", {"province": "hautes_savanes"}))
	assert_eq(flags["serment.hautes_savanes"], "refuse")
	assert_true(StoryScene.holds("serment.hautes_savanes=refuse", flags))
	assert_has(ProvinceAllegiance.ids(), "hautes_savanes")


func test_no_council_choice_dominates_both_other_camps() -> void:
	var ids: Array[String] = ["justice", "pardon", "jugement_mere"]
	for a in ids:
		for b in ids:
			if a == b:
				continue
			var first := _play([a] as Array[String])
			var second := _play([b] as Array[String])
			var better_for_everyone := p.camp_value(first, "anciens") >= p.camp_value(second, "anciens") and p.camp_value(first, "jeunes") >= p.camp_value(second, "jeunes")
			assert_false(better_for_everyone, "%s ne surclasse pas %s auprès des deux camps" % [a, b])
