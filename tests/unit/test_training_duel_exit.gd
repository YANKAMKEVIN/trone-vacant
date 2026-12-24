extends GutTest
## Un joueur qui défend parfaitement doit pouvoir terminer la leçon prévue pour être perdue.


func _defense(b: Battle, action: BattleAction, result: String) -> String:
	return result if bool(BattleDefense.preview(b, action).get("defendable", false)) else ""


func test_the_first_duel_ends_even_when_every_incoming_hit_is_defended() -> void:
	for grade in ["esquive", "parade_parfaite"]:
		var b := Battle.create(BattleCatalog.shared(), "ch1_tidiane_1", 1)
		b.locked = Unlocks.locked({"prologue.fini": true, "deblocage.lance": true})
		var ai := BattleAI.new(b, 47)
		b.start()
		while b.outcome.is_empty() and b.turn_count < 100:
			b.next_turn()
			if b.current == null: continue
			var c := b.current
			var action := BattleAction.make("technique", c.uid, c.strike_technique(),
				[b.find("tidiane_eleve").uid]) if c.is_ally() else ai.choose()
			b.perform(action, _defense(b, action, grade))
		assert_eq(b.outcome, "defaite", "la leçon se termine sans demander de rater une défense : " + grade)
		assert_lte(b.turn_count, 18, "le maître arrête la leçon au plus tard au tour prévu")
		assert_true(b.find("kame").is_up(), "aucun KO artificiel pour un joueur resté debout")
		assert_true(b.results().get("entrainement_arrete", false))


func test_almas_scripted_rescue_ends_before_requesting_another_action() -> void:
	var b := Battle.create(BattleCatalog.shared(), "prologue_jardins", 1)
	var ai := BattleAI.new(b, 47)
	b.start()
	while b.outcome.is_empty() and b.turn_count < 10:
		b.next_turn()
		if b.turn_count == 10: break
		if b.current != null:
			var action := ai.choose()
			b.perform(action, _defense(b, action, "esquive"))
	assert_has(b.moments.played, "etincelle_alma")
	assert_eq(b.outcome, "victoire", "le sauvetage clôt le combat dès son événement")
	assert_null(b.current, "aucune commande de plus après le sauvetage")
