extends GutTest


func test_all_drills_are_isolated_and_have_expected_real_attacks() -> void:
	var shared := BattleCatalog.shared()
	var before := shared.fighters.duplicate(true)
	var attacks := shared.techniques.duplicate(true)
	for id: String in PracticeCatalog.data().scenarios:
		var catalog := PracticeCatalog.make(id)
		var b := Battle.create(catalog, "pratique", 33)
		assert_true(b.moments.training)
		assert_eq(b.side_of(Combatant.ENEMY).size(), 3 if id in ["formation", "lance"] else 1)
		assert_eq(b.side_of(Combatant.ALLY).size(), 2)
		var enemy := b.side_of(Combatant.ENEMY)[0]
		assert_eq(enemy.inert, id == "attaque")
		assert_eq(b.rules.technique_reason(enemy, enemy.strike_technique()), "",
			"l’attaque de l’exercice doit être autorisée")
		if id == "saut":
			assert_eq(BattleDefense.strikes(enemy.strike_technique()), ["sol"] as Array[String])
		if id == "boss":
			assert_eq(enemy.phases.size(), 2)
		else:
			assert_eq(catalog.technique(enemy.strike_technique()).cout, 0)
	assert_eq(shared.fighters, before)
	assert_eq(shared.techniques, attacks)


func test_three_opponents_have_distinct_real_patterns() -> void:
	var fast := Battle.create(PracticeCatalog.make("rapide"), "pratique", 33)
	var heavy := Battle.create(PracticeCatalog.make("lourd"), "pratique", 33)
	var ranged := Battle.create(PracticeCatalog.make("distance"), "pratique", 33)
	var a := fast.side_of(Combatant.ENEMY)[0]
	var b := heavy.side_of(Combatant.ENEMY)[0]
	var c := ranged.side_of(Combatant.ENEMY)[0]
	assert_gt(a.stat("vitesse"), b.stat("vitesse"))
	assert_eq(BattleDefense.strikes(a.strike_technique()).size(), 2)
	assert_true(BattleDefense.beats(b.strike_technique()).any(
		func(beat: Dictionary) -> bool: return beat.geste == "feinte"))
	var plan := BattleStaging.shared().plan_for(c.strike_technique(),
		ranged.catalog.technique(c.strike_technique()))
	assert_false(String(plan.trajet).is_empty())


func test_lance_drill_keeps_the_three_real_techniques_and_neighbours() -> void:
	var catalog := PracticeCatalog.make("lance")
	var b := Battle.create(catalog, "pratique", 33)
	var kame := b.side_of(Combatant.ALLY)[0]
	var enemies := b.side_of(Combatant.ENEMY)
	assert_eq(enemies.size(), 3)
	for id in ["frapper_lance", "percee", "balayage"]:
		assert_eq(catalog.technique(id), BattleCatalog.shared().technique(id))
		assert_eq(b.rules.technique_reason(kame, id), "")
	var targets := b.targeting.resolve(kame, catalog.technique("balayage"), [enemies[1].uid])
	assert_eq(targets.size(), 2)
	assert_gt(catalog.technique("percee").ignore_defense, 0.0)
	assert_eq(catalog.technique("frapper_lance").cout, 0)
	assert_true(b.moments.training)
