extends GutTest
## Les combats du chapitre 7 (dossier 07) : le Colosse de fer s'agenouille devant la demi-clé
## (le combat se gagne sans le détruire), Bilé abattu coupe sa commande un tour, la masse et le
## marteau brisent net un Bouclier, la Trempe d'Abena retire l'Armure brisée.


func _battle(id: String, seed_: int = 3) -> Battle:
	var b := Battle.create(BattleCatalog.shared(), id, seed_)
	b.start()
	return b


func _first(b: Battle, base_id: String) -> Combatant:
	for c in b.fighters:
		if c.base_id == base_id:
			return c
	return null


func _of_type(events: Array[Dictionary], type: String) -> Array[Dictionary]:
	return events.filter(func(e: Dictionary) -> bool: return e["type"] == type)


func test_the_colossus_kneels_to_the_half_key_instead_of_breaking() -> void:
	var b := _battle("ch7_colosse")
	b.next_turn()
	var colosse := _first(b, "colosse_fer")
	assert_eq(colosse.min_hp, 1, "inabattable")
	var events: Array[Dictionary] = []
	b.resolver.hurt(colosse, colosse.max_hp * 2, b.find("kame"), events)
	assert_eq(colosse.hp, 1, "à terre, pas détruit")
	b._check_end(events)
	assert_eq(b.outcome, "victoire")
	var moment := _of_type(events, "scripte")
	assert_eq(moment.size(), 1)
	assert_eq(moment[0]["id"], "demi_cle")
	assert_true(_first(b, "bile").is_up(), "Bilé est pris, pas abattu")
	assert_gt(b.experience(), 0, "le Colosse à genoux compte comme vaincu")


func test_shooting_bile_cuts_the_command_for_a_turn() -> void:
	var b := _battle("ch7_colosse")
	b.next_turn()
	var bile := _first(b, "bile")
	var colosse := _first(b, "colosse_fer")
	var events: Array[Dictionary] = []
	b.resolver.hurt(bile, bile.max_hp, b.find("kame"), events)
	b._check_end(events)
	assert_eq(b.outcome, "", "le combat continue")
	assert_eq(_of_type(events, "scripte")[0]["id"], "commande_coupee")
	assert_true(colosse.has_effect("paralysie"), "le Colosse perd un tour")
	b._check_end(events)
	assert_eq(_of_type(events, "scripte").size(), 1, "une seule fois")


func test_hammer_and_mace_break_a_shield_outright() -> void:
	var b := _battle("ch7_gardes_mines")
	b.next_turn()
	var garde := _first(b, "garde_forge")
	var kame := b.find("kame")
	var events: Array[Dictionary] = []
	b.status.apply(garde, garde, "bouclier", 1.0, events, {"amount": 9999})
	assert_true(garde.has_effect("bouclier"))
	b.resolver.hurt(garde, 10, kame, events, {"brise": true})
	assert_false(garde.has_effect("bouclier"), "la masse brise les plaques")
	b.status.apply(garde, garde, "bouclier", 1.0, events, {"amount": 9999})
	b.resolver.hurt(garde, 10, kame, events)
	assert_true(garde.has_effect("bouclier"), "un coup ordinaire est absorbé")
	for id in ["frapper_masse", "fracas", "mur_brise", "frapper_marteau"]:
		assert_true(bool(BattleCatalog.shared().techniques[id].get("brise_bouclier", false)), id)


func test_abena_tempers_an_ally() -> void:
	var b := _battle("ch7_crete_retour")
	var abena := _first(b, "abena")
	var kame := b.find("kame")
	var events: Array[Dictionary] = []
	b.status.apply(null, kame, "armure_brisee", 1.0, events)
	assert_true(kame.has_effect("armure_brisee"))
	b.current = abena
	abena.energy = 100
	var ai := BattleAI.new(b, 1)
	var action := ai.choose()
	assert_eq(action.id, "trempe", "l'équipe moyenne retrempe l'armure brisée")
	b.perform(action)
	assert_false(kame.has_effect("armure_brisee"))
	assert_true(kame.has_effect("bouclier"), "et pose un Bouclier léger")


func test_foudre_is_locked_before_the_crest() -> void:
	var encounters := BattleCatalog.shared().encounters
	for id in ["ch7_hyenes_1", "ch7_mere_galeries", "ch7_crete_2"]:
		assert_has(encounters[id].get("verrous", []), "impregnation.foudre", id)
		assert_eq(encounters[id]["equipe"][0]["impregnation"], "feu", id)
	for id in ["ch7_crete_retour", "ch7_colosse"]:
		assert_false(encounters[id].has("verrous"), id)
		assert_eq(encounters[id]["equipe"][0]["impregnation"], "foudre", id)


func test_the_colossus_fight_is_won_by_the_half_key_in_the_simulation() -> void:
	for seed_ in 20:
		var b := BattleSim.play(BattleCatalog.shared(), "ch7_colosse", seed_)
		if b.outcome == "victoire":
			assert_true("demi_cle" in b.moments.played, "graine %d" % seed_)
			assert_eq(_first(b, "colosse_fer").hp, 1)
