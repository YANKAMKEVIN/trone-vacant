extends GutTest
## Réussir l'épreuve de Bakary ne signifie pas l'avoir battu : il est toujours debout.


func after_each() -> void:
	I18n.set_language("fr")


func _texts(results: Dictionary) -> Array:
	var panel := ResultsPanel.create(results, BattleCatalog.shared(), [])
	add_child_autofree(panel)
	assert_eq(panel.button.text, I18n.t("Continuer").to_upper())
	return panel.find_children("*", "Label", true, false).map(
		func(label: Label) -> String: return label.text)


func test_surviving_the_actual_bakary_objective_does_not_claim_he_was_beaten() -> void:
	var battle := Battle.create(BattleCatalog.shared(), "ch8_bakary", 5)
	battle.start()
	battle.turn_count = battle.moments.hold_turns
	battle._check_end([] as Array[Dictionary])
	assert_eq(battle.outcome, "victoire", "le contrat de progression reste gagné")
	assert_true(battle.side_of(Combatant.ENEMY)[0].is_up(), "Bakary reste debout")
	var report := battle.results()
	assert_true(bool(report.get("objectif_tenu", false)))
	var texts := _texts(report)
	assert_has(texts, "OBJECTIF TENU")
	assert_does_not_have(texts, "VICTOIRE")
	assert_has(texts, battle.moments.hold_label)
	I18n.set_language("en")
	assert_has(_texts(report), "OBJECTIVE HELD")


func test_beating_the_enemies_before_the_hold_limit_remains_a_victory() -> void:
	var battle := Battle.create(BattleCatalog.shared(), "ch9_gue_epreuve", 5)
	battle.start()
	for enemy: Combatant in battle.side_of(Combatant.ENEMY):
		enemy.hp = 0
	battle._check_end([] as Array[Dictionary])
	var report := battle.results()
	assert_false(bool(report.get("objectif_tenu", false)))
	assert_has(_texts(report), "VICTOIRE")


func test_falling_in_training_keeps_the_story_continuation() -> void:
	var battle := Battle.create(BattleCatalog.shared(), "ch8_bakary", 5)
	battle.start()
	for ally: Combatant in battle.side_of(Combatant.ALLY):
		ally.hp = 0
	battle._check_end([] as Array[Dictionary])
	var report := battle.results()
	assert_false(bool(report.get("objectif_tenu", false)))
	assert_has(_texts(report), "À TERRE")
