extends GutTest


func test_all_drills_are_isolated_and_have_expected_real_attacks() -> void:
	var shared := BattleCatalog.shared()
	var before := shared.fighters.duplicate(true)
	var attacks := shared.techniques.duplicate(true)
	for id: String in PracticeCatalog.data().scenarios:
		var catalog := PracticeCatalog.make(id)
		var b := Battle.create(catalog, "pratique", 33)
		assert_true(b.moments.training)
		assert_eq(b.side_of(Combatant.ENEMY).size(), 1)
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
