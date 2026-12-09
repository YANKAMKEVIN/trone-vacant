extends GutTest
## Déroulé d'un combat : refus des décisions impossibles, rangs, changement, remplaçant, fuite,
## fin, attaque liée, faiblesses connues, et combat rejoué à l'identique.

const F := preload("res://tests/helpers/battle_fixture.gd")


func test_only_the_current_fighter_may_act() -> void:
	var b := F.duel()
	b.next_turn()
	var other := "ennemi" if b.current.uid == "heros" else "heros"
	var refused := b.perform(BattleAction.make("defendre", other))
	assert_eq(refused[0]["raison"], "Ce n'est pas son tour.")


func test_weapon_decides_strike_and_techniques() -> void:
	var b := F.duel({"armes": ["lance", "sabre"], "techniques": ["percee", "riposte"]})
	assert_eq(F.act(b, "technique", "heros", "frapper_sabre", ["ennemi"])[0]["raison"],
		"Pas avec cette arme.")
	assert_eq(F.act(b, "technique", "heros", "riposte")[0]["raison"], "Pas avec cette arme.")
	var changed := F.act(b, "arme", "heros", "sabre")
	assert_eq(changed[0]["type"], "arme")
	var two := F.act(b, "technique", "heros", "frapper_sabre", ["ennemi"])
	assert_eq(F.of_type(two, "degats").size(), 2, "le sabre frappe deux fois")


func test_back_row_needs_reach_while_the_front_stands() -> void:
	var c := F.catalog({"heros": F.profile({"armes": ["sabre", "lance"]}), "ennemi": F.profile()},
		[{"id": "heros"}], [{"id": "ennemi", "rang": "avant"}, {"id": "ennemi", "rang": "arriere"}])
	var b := Battle.create(c, "test", 1)
	b.start()
	assert_eq(F.act(b, "technique", "heros", "frapper_sabre", ["ennemi#2"])[0]["raison"],
		"Cible hors d'atteinte.")
	b.find("heros").weapon = "lance"
	assert_ne(F.act(b, "technique", "heros", "frapper_lance", ["ennemi#2"])[0]["type"], "refus",
		"la lance atteint le second rang")
	b.find("ennemi#1").hp = 0
	b.find("heros").weapon = "sabre"
	assert_ne(F.act(b, "technique", "heros", "frapper_sabre", ["ennemi#2"])[0]["type"], "refus",
		"plus de premier rang")


func test_duplicate_enemies_get_letters() -> void:
	var c := F.catalog({"heros": F.profile(), "ennemi": F.profile({"nom": "Garde"})},
		[{"id": "heros"}], [{"id": "ennemi"}, {"id": "ennemi"}])
	var b := Battle.create(c, "test", 1)
	assert_eq(b.find("ennemi#1").display_name, "Garde A")
	assert_eq(b.find("ennemi#2").display_name, "Garde B")


func test_victory_raises_the_fallen_to_one_hp() -> void:
	var c := F.catalog({"heros": F.profile({"armes": ["masse"]}), "ami": F.profile(),
		"ennemi": F.profile({"stats": {"pv": 1}})}, [{"id": "heros"}, {"id": "ami"}],
		[{"id": "ennemi"}])
	var b := Battle.create(c, "test", 1)
	b.start()
	b.find("ami").hp = 0
	var events := F.act(b, "technique", "heros", "frapper_masse", ["ennemi"])
	assert_eq(b.outcome, "victoire")
	assert_eq(events[-1], {"type": "fin", "resultat": "victoire"})
	var party: Array = b.results()["equipe"]
	assert_eq(party[1]["pv"], 1, "le tombé se relève à 1 PV")


func test_reserve_steps_in_and_swap_keeps_the_place() -> void:
	var c := F.catalog({"a": F.profile(), "b": F.profile(), "c": F.profile(), "d": F.profile(),
		"remplacant": F.profile({"stats": {"vitesse": 5}}), "ennemi": F.profile()},
		[{"id": "a"}, {"id": "b"}, {"id": "c"}, {"id": "d"}, {"id": "remplacant"}],
		[{"id": "ennemi"}])
	var b := Battle.create(c, "test", 1)
	b.start()
	assert_false(b.find("remplacant").active, "quatre actifs au plus")
	F.give_turn(b, "a")
	b.queue.now = 100.0
	var events := b.perform(BattleAction.make("changer", "a", "", ["remplacant"]))
	assert_eq(events[0]["type"], "changement")
	assert_almost_eq(b.find("remplacant").ready_at, 150.0, 1e-6, "à la place de « a » dans la file")
	assert_false(b.find("a").active)
	for id in ["b", "c", "d", "remplacant"]:
		b.find(id).hp = 0
	var fin: Array[Dictionary] = []
	b._check_end(fin)
	assert_eq(F.of_type(fin, "changement").size(), 1, "le dernier debout entre")
	assert_eq(b.outcome, "")
	b.find("a").hp = 0
	b._check_end(fin)
	assert_eq(b.outcome, "defaite")


func test_flee_only_from_ordinary_fights() -> void:
	var b := F.duel()
	F.act(b, "fuir", "heros")
	assert_eq(b.outcome, "fuite")
	var c := F.catalog({"heros": F.profile(), "ennemi": F.profile()}, [{"id": "heros"}],
		[{"id": "ennemi"}], true)
	var story := Battle.create(c, "test", 1)
	story.start()
	assert_eq(F.act(story, "fuir", "heros")[0]["raison"], "Impossible de fuir ce combat.")


func test_linked_attack_needs_both_and_costs_both() -> void:
	var c := F.catalog({"kame": F.profile({"armes": ["lance"], "impregnations": ["foudre"]}),
		"alma": F.profile({"techniques": ["foudre"]}), "ennemi": F.profile()},
		[{"id": "kame"}, {"id": "alma"}], [{"id": "ennemi"}, {"id": "ennemi"}, {"id": "ennemi"}])
	var b := Battle.create(c, "test", 1)
	b.start()
	assert_eq(F.act(b, "technique", "kame", "lance_d_orage", ["ennemi#1"])[0]["raison"],
		"Il manque l'imprégnation ou la voie.")
	b.find("kame").imprint = "foudre"
	b.find("kame").energy = 50
	b.find("alma").energy = 45
	var events := F.act(b, "technique", "kame", "lance_d_orage", ["ennemi#1"])
	var hit: Array = F.of_type(events, "degats").map(func(e: Dictionary) -> String: return e["uid"])
	hit.sort()
	assert_eq(hit, ["ennemi#1", "ennemi#2", "ennemi#3"], "rebondit sur trois ennemis")
	assert_eq(b.find("kame").energy, 10)
	assert_eq(b.find("alma").energy, 5, "l'autre paie aussi")
	assert_eq(F.of_type(events, "liee").size(), 1, "et recule dans la file")
	b.find("kame").energy = 100
	b.find("alma").energy = 100
	assert_eq(F.act(b, "technique", "kame", "lance_d_orage", ["ennemi#1"])[0]["raison"],
		"Encore 4 tours.")


func test_weaknesses_are_learned_then_remembered() -> void:
	var b := F.duel({"techniques": ["vision", "foudre"]}, {"faiblesses": ["foudre", "eau"]})
	var events := F.act(b, "technique", "heros", "foudre", ["ennemi"])
	assert_eq(F.of_type(events, "faiblesse")[0]["element"], "foudre")
	assert_eq(b.known_weaknesses(b.find("ennemi")), ["foudre"])
	b.find("heros").energy = 100
	F.act(b, "technique", "heros", "vision", ["ennemi"])
	assert_eq(b.known_weaknesses(b.find("ennemi")), ["foudre", "eau"], "Vision révèle tout")
	var c := F.catalog({"heros": F.profile(), "ennemi": F.profile({"faiblesses": ["eau"]})},
		[{"id": "heros"}], [{"id": "ennemi"}])
	var next := Battle.create(c, "test", 2, "normal", b.bestiary)
	assert_eq(next.known_weaknesses(next.find("ennemi")), ["foudre", "eau"], "le jeu s'en souvient")


func test_same_seed_and_choices_replay_identically() -> void:
	var catalog := BattleCatalog.shared()
	var first := BattleSim.play(catalog, "essai_gardes", 42)
	var second := BattleSim.play(catalog, "essai_gardes", 42)
	assert_eq(second.log, first.log)
	assert_eq(second.results(), first.results())
	var replay := Battle.create(catalog, "essai_gardes", 42)
	replay.start()
	for decision in first.log:
		replay.next_turn()
		assert_eq(replay.current.uid, decision["actor"])
		replay.perform(BattleAction.from_dict(decision))
	replay.next_turn()
	assert_eq(replay.results(), first.results(), "les décisions enregistrées suffisent")


func test_every_encounter_ends() -> void:
	var catalog := BattleCatalog.shared()
	for id: String in catalog.encounters:
		for opening in ["normal", "avantage", "embuscade"]:
			var b := BattleSim.play(catalog, id, 7, opening)
			assert_true(b.outcome in ["victoire", "defaite"], "%s %s" % [id, opening])


func test_posture_takes_the_turn_by_default_as_a_quick_action() -> void:
	var b := F.duel({"postures": ["assaut", "garde"]})
	var hero := b.find("heros")
	hero.posture = "assaut"
	F.act(b, "posture", "heros", "garde")
	assert_null(b.current, "le tour est fini")
	assert_almost_eq(hero.ready_at - b.queue.now, 37.5, 1e-6, "action rapide : 50 × 0,75")


func test_posture_can_become_a_free_change_once_per_turn() -> void:
	var b := F.duel({"postures": ["assaut", "garde", "commandement"]})
	b.catalog.rules["changements"]["posture"]["prend_le_tour"] = false
	var hero := b.find("heros")
	hero.posture = "assaut"
	F.act(b, "posture", "heros", "garde")
	assert_eq(b.current, hero, "il peut encore agir")
	var again := b.perform(BattleAction.make("posture", "heros", "commandement"))
	assert_eq(again[0]["raison"], "Une fois par tour.")
	b.perform(BattleAction.make("defendre", "heros"))
	assert_null(b.current)
