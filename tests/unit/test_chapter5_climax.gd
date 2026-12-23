extends GutTest
## Le sommet des Savanes : Vent appris avant son épreuve, phases annoncées du percepteur,
## puis un retour qui reconnaît le refus du serment et l'absence d'Issa.


func test_massamba_changes_his_cycle_at_two_health_thresholds_once() -> void:
	var battle := Battle.create(BattleCatalog.shared(), "ch5_massamba", 19)
	battle.start()
	var boss := battle.find("massamba")
	assert_false("vent_vole" in boss.techniques, "d'abord le commandement de ses gardes")
	var events: Array[Dictionary] = []
	boss.hp = roundi(boss.max_hp * 0.65)
	battle.boss.check(events)
	assert_eq(boss.phase, 1)
	assert_has(boss.techniques, "vent_vole")
	assert_eq(str(boss.cycle.technique), "vent_vole")
	assert_eq(int(boss.cycle.tous), 3)
	battle.boss.check(events)
	assert_eq(events.filter(func(e: Dictionary) -> bool: return e.type == "phase").size(), 1)
	boss.hp = roundi(boss.max_hp * 0.25)
	battle.boss.check(events)
	assert_eq(boss.phase, 2)
	assert_eq(int(boss.cycle.tous), 2)
	assert_eq(events.filter(func(e: Dictionary) -> bool: return e.type == "phase").size(), 2)
	assert_eq(boss.focus_weakest, false, "aucune priorité supplémentaire cachée sur le plus faible")


func test_the_trial_unlocks_wind_before_the_first_fight_that_teaches_it() -> void:
	var flags := {}
	var runner := StoryRunner.new(StoryCatalog.shared().scene("ch5_06_epreuve"), flags)
	var step := runner.start()
	for i in 30:
		if str(step.get("evenement", "")) == "combat":
			assert_true(flags.get("deblocage.vent", false), "le joueur peut utiliser ce qu'il vient d'apprendre")
			return
		step = runner.advance()
	fail_test("le combat de l'épreuve n'a pas été atteint")


func test_the_refused_oath_does_not_claim_kame_has_won_the_province() -> void:
	var lines := _lines({"serment.hautes_savanes": "refuse", "ch5.issa": "capitale"})
	assert_true(lines.any(func(t: String) -> bool: return "Mon petit-fils est toujours" in t))
	assert_false(lines.any(func(t: String) -> bool: return "Tu as gagné une province" in t))
	assert_true(lines.any(func(t: String) -> bool: return "Les Savanes, pas encore" in t))


func test_the_saved_child_and_sworn_province_have_their_own_return() -> void:
	var lines := _lines({"serment.hautes_savanes": "jure", "ch5.issa": "delivre"})
	assert_true(lines.any(func(t: String) -> bool: return "Tu me l’as ramené" in t))
	assert_false(lines.any(func(t: String) -> bool: return "Mon petit-fils est toujours" in t))
	assert_true(lines.any(func(t: String) -> bool: return "Tu as gagné une province" in t))


func _lines(flags: Dictionary) -> Array[String]:
	var lines: Array[String] = []
	var runner := StoryRunner.new(StoryCatalog.shared().scene("ch5_12_serment"), flags)
	var step := runner.start()
	for i in 60:
		if runner.finished:
			return lines
		if step.has("dit"):
			lines.append(str(step.texte))
		step = runner.advance()
	fail_test("la scène ne termine pas")
	return lines


func test_nafis_sling_throws_stones_and_stolen_wind_has_its_own_signature() -> void:
	var staging := BattleStaging.shared()
	var catalog := BattleCatalog.shared()
	for id: String in ["pierre_aveuglante", "double_jet", "volee_de_fronde"]:
		assert_eq(str(staging.plan_for(id, catalog.technique(id)).trajet), "pierre", id)
	var stolen := staging.plan_for("vent_vole", catalog.technique("vent_vole"))
	var dust := staging.plan_for("poussiere_harmattan", catalog.technique("poussiere_harmattan"))
	assert_ne(str(stolen.couleur), str(dust.couleur))
	assert_has(stolen.lancer, "anneaux", "la préparation du Vent volé se reconnaît")
