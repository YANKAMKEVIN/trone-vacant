extends GutTest
## L'Allégeance de la Forêt des Racines (dossier 08, sections 4.2 et 7.7) : le tableau des
## parcours (histoire seule 17,5 refusée, une quête suffit, la source libérée), les deux choix
## qui se valent, le refus froid après un village brûlé, Yandé, la peur de l'eau (trois indices
## sur quatre), l'Ombre du couvert, les phrases du dossier.

const QUESTS: Array[String] = ["oreille_de_zoa", "grand_calao", "racines_qui_parlent", "blesses_du_camp"]
const CHOICES: Array[String] = ["bois_sacre", "paix_des_armes"]

var p: ProvinceAllegiance


func before_each() -> void:
	p = ProvinceAllegiance.load_province("foret_racines")


func _play(acts: Array[String]) -> Dictionary:
	var flags := {}
	for a in acts:
		assert_true(p.apply_act(flags, a), a)
	return flags


func test_story_alone_is_refused_politely() -> void:
	for choice in CHOICES:
		var flags := _play([choice, "zoa_vaincu"] as Array[String])
		assert_almost_eq(p.value(flags), 17.5, 0.01, choice)
		assert_eq(str(p.tier(flags).id), "neutre")
		assert_false(p.swear(flags))
		assert_eq(flags["serment.foret_racines.refus"], "poli")
		assert_eq(p.refusal_line(flags), "Tu as perdu contre le grand guerrier. Nous, nous ne pouvons pas perdre.")


func test_story_and_one_quest_is_sworn() -> void:
	for choice in CHOICES:
		for quest in QUESTS:
			var flags := _play([choice, "zoa_vaincu", quest] as Array[String])
			assert_almost_eq(p.value(flags), 27.5, 0.01, "%s, %s" % [choice, quest])
			assert_eq(str(p.tier(flags).id), "favorable")
			assert_true(p.swear(flags))
			assert_eq(flags["serment.foret_racines"], "jure")


func test_two_quests_and_the_spring_is_sixty_two_and_a_half() -> void:
	var flags := _play(["bois_sacre", "zoa_vaincu", "grand_calao", "blesses_du_camp", "source_liberee"] as Array[String])
	assert_almost_eq(p.value(flags), 62.5, 0.01)
	assert_true(p.swear(flags))


func test_the_spring_adds_twenty_five_to_both_camps() -> void:
	var flags := _play(["source_liberee"] as Array[String])
	assert_eq(p.camp_value(flags, "villages"), 25.0)
	assert_eq(p.camp_value(flags, "rebelles"), 25.0)


func test_the_choices_favour_opposite_camps_by_the_same_amount() -> void:
	var sacred := _play(["bois_sacre"] as Array[String])
	var peace := _play(["paix_des_armes"] as Array[String])
	assert_eq(p.camp_value(sacred, "rebelles"), 20.0)
	assert_eq(p.camp_value(sacred, "villages"), -15.0)
	assert_eq(p.camp_value(peace, "villages"), 20.0)
	assert_eq(p.camp_value(peace, "rebelles"), -15.0)
	assert_eq(p.value(sacred), p.value(peace))


func test_a_burnt_village_makes_the_oath_harder_never_impossible() -> void:
	var flags := _play(["paix_des_armes", "zoa_vaincu", "village_brule"] as Array[String])
	assert_almost_eq(p.value(flags), 7.5, 0.01)
	assert_false(p.swear(flags))
	assert_eq(flags["serment.foret_racines.refus"], "froid")
	var redeemed := _play(["paix_des_armes", "zoa_vaincu", "village_brule", "grand_calao", "source_liberee"] as Array[String])
	assert_true(p.swear(redeemed))


func test_yande_follows_the_choice() -> void:
	assert_eq(p.close_value(_play(["yande_recrutee", "bois_sacre"] as Array[String]), "yande"), 15.0)
	assert_eq(p.close_value(_play(["yande_recrutee", "paix_des_armes"] as Array[String]), "yande"), 7.0)


func test_three_clues_of_four_reveal_the_fear_of_water() -> void:
	var flags := {}
	assert_true(p.note_clue(flags, "gue_a_sec"))
	assert_true(p.note_clue(flags, "jarres_gardees"))
	assert_false(flags.has("peur.foret_racines.soupcon"))
	assert_true(p.note_clue(flags, "vision_barrage"))
	assert_true(flags.get("peur.foret_racines.soupcon", false))


func test_shadow_of_the_canopy_grows_when_favourable() -> void:
	var flags := _play(["bois_sacre", "zoa_vaincu"] as Array[String])
	assert_eq(p.technique_factor(flags, "ombre_du_couvert"), 1.0)
	p.apply_act(flags, "grand_calao")
	assert_eq(p.technique_factor(flags, "ombre_du_couvert"), 1.25)


func test_every_act_has_its_phrase_and_the_dossier_lines() -> void:
	for row: Dictionary in p.data.actes:
		assert_eq(p.mattered(_play([str(row.id)] as Array[String])), [str(row.phrase)] as Array[String], str(row.id))
	assert_eq(str(p.data.chef), "Mâ Ekobo")
	assert_has(ProvinceAllegiance.ids(), "foret_racines")
	assert_false(JSON.stringify(p.data).contains("Alma"), "aucun « Alma » avant le chapitre 11")
