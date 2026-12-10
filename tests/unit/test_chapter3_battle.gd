extends GutTest
## Les combats du chapitre 3 (dossier 02) : le Traqueur Owona prépare un coup lourd tous les trois
## tours, Vision le lit ; les combats ferment les voies que Sika n'a pas encore retrouvées ; la
## simulation respecte ces verrous.


func _owona_battle() -> Battle:
	var b := Battle.create(BattleCatalog.shared(), "ch3_owona", 5)
	b.start()
	return b


func _first(b: Battle, base_id: String) -> Combatant:
	for c in b.fighters:
		if c.base_id == base_id:
			return c
	return null


func test_owona_prepares_his_blow_every_third_turn() -> void:
	var owona := _first(_owona_battle(), "owona")
	assert_eq(owona.cycle.get("technique"), "coup_du_traqueur")
	assert_eq(owona.turns_to_cycle(), 3)
	assert_false(owona.cycle_due())
	owona.turns_played = 2
	assert_true(owona.cycle_due())
	assert_eq(owona.turns_to_cycle(), 1)
	owona.turns_played = 3
	assert_eq(owona.turns_to_cycle(), 3, "puis le cycle repart")


func test_the_ai_strikes_with_the_prepared_blow_only_when_due() -> void:
	var b := _owona_battle()
	var owona := _first(b, "owona")
	var ai := BattleAI.new(b, 11)
	b.current = owona
	for turn in 9:
		owona.turns_played = turn
		owona.energy = 100
		var action := ai.choose()
		if owona.cycle_due():
			assert_eq(action.id, "coup_du_traqueur", "tour %d" % (turn + 1))
		else:
			assert_ne(action.id, "coup_du_traqueur", "tour %d" % (turn + 1))


func test_vision_reveals_the_prepared_blow() -> void:
	var b := _owona_battle()
	var owona := _first(b, "owona")
	owona.turns_played = 1
	var events: Array[Dictionary] = []
	b.reveal(owona, events)
	assert_eq(events[0]["prochaine"], "Coup du Traqueur")
	assert_eq(int(events[0]["dans"]), 2)


func test_an_ordinary_enemy_reveals_no_blow() -> void:
	var b := _owona_battle()
	var events: Array[Dictionary] = []
	b.reveal(_first(b, "chercheur_lance"), events)
	assert_false(events[0].has("prochaine"))


func test_chapter_three_fights_close_the_voies_not_yet_found() -> void:
	var encounters := BattleCatalog.shared().encounters
	assert_has(encounters["ch3_meute_1"]["verrous"], "voie.soin", "avant le premier Soin")
	assert_does_not_have(encounters["ch3_meute_2"]["verrous"], "voie.soin", "après le premier Soin")
	assert_does_not_have(encounters["ch3_owona"]["verrous"], "voie.vision", "Vision s'ouvre à l'autel")
	for id: String in encounters:
		if id.begins_with("ch3_"):
			assert_has(encounters[id]["verrous"], "voie.foudre", "%s : la Foudre attend le chapitre 11" % id)


func test_the_simulation_applies_the_locks() -> void:
	var b := BattleSim.play(BattleCatalog.shared(), "ch3_meute_1", 1)
	assert_has(b.locked, "voie.soin")


func test_showing_herself_makes_the_fight_harder() -> void:
	var encounters := BattleCatalog.shared().encounters
	assert_gt(encounters["ch3_owona_montree"]["ennemis"].size(), encounters["ch3_owona"]["ennemis"].size())
