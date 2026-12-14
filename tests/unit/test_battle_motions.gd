extends GutTest


func test_every_technique_has_a_real_recipe_and_every_weapon_a_family() -> void:
	var techniques := BattleCatalog.shared().techniques.duplicate()
	techniques.merge(PracticeFormation.data().techniques)
	for id: String in techniques:
		assert_true(BattleMotions.data().techniques.has(id), id)
		var value := BattleMotions.usage(id, String(techniques[id].get("arme", "lance")), "melee")
		var spec := BattleMotions.recipe(value)
		assert_false(spec.is_empty(), id)
		assert_gt(BattleMotions.impact(value), 0.0)
		assert_true(CombatClips.source().animations.has(spec.base), id)
	for weapon: String in BattleMotions.data().armes:
		assert_false(CombatClips.clip_of("frappe_" + weapon).is_empty(), weapon)


func test_blade_sequence_and_sling_are_not_the_same_bodily_action() -> void:
	var sequence: Array[String] = []
	for beat in 4:
		sequence.append(BattleMotions.recipe(BattleMotions.usage("danse_des_lames",
			"sabre", "melee", beat)).profil)
	assert_eq(sequence,
		["taille_sabre", "revers_sabre", "taille_montante", "estoc_court"] as Array[String])
	var sling := BattleMotions.recipe(BattleMotions.usage("frapper_fronde", "fronde", "tir"))
	assert_eq(sling.profil, "fronde")
	assert_ne(sling.base, "tir", "la fronde ne bande pas un arc")
