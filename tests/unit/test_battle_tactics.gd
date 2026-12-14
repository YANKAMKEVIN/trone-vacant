extends GutTest


func _battle(seed_: int = 17) -> Battle:
	var b := Battle.create(PracticeCatalog.make("formation"), "pratique", seed_)
	b.start()
	return b


func _act(b: Battle, actor: String, technique: String,
		targets: Array[String] = []) -> Array[Dictionary]:
	b.current = b.find(actor)
	return b.perform(BattleAction.make("technique", actor, technique, targets))


func test_guard_intercepts_the_shooter_and_falls_remove_protection() -> void:
	var b := _battle()
	var guard := b.find("pratique_gardien")
	var shooter := b.find("pratique_tireur")
	assert_true(shooter.has_effect("protege"))
	var events := _act(b, "kame", "frapper_lance", [shooter.uid])
	assert_eq(shooter.hp, shooter.max_hp)
	assert_lt(guard.hp, guard.max_hp)
	assert_eq(events.filter(func(e: Dictionary) -> bool: return e.type == "protection").size(), 1)
	guard.hp = 0
	b.status.sync_protection([] as Array[Dictionary])
	assert_false(shooter.has_effect("protege"))
	_act(b, "kame", "frapper_lance", [shooter.uid])
	assert_lt(shooter.hp, shooter.max_hp)


func test_area_attack_can_hit_the_shooter_despite_the_guard() -> void:
	var b := _battle()
	b.find("kame").energy = 100
	_act(b, "kame", "cercle_de_lance")
	for c in b.side_of(Combatant.ENEMY):
		assert_lt(c.hp, c.max_hp, c.uid)


func test_leader_announces_then_fires_and_loses_the_contribution_of_fallen_members() -> void:
	var b := _battle()
	var leader := b.find("pratique_meneur")
	_act(b, leader.uid, "pratique_rallier")
	assert_true(b.tactics.prepared.has(leader.uid))
	assert_true(leader.has_effect("pratique_preparation"))
	b.current = leader
	var ai := BattleAI.new(b, 5)
	assert_eq(ai.choose().id, "pratique_salve")
	var full := b.resolver.technique_for(leader, "pratique_salve")
	b.find("pratique_tireur").hp = 0
	var weakened := b.resolver.technique_for(leader, "pratique_salve")
	assert_lt(int(weakened.puissance), int(full.puissance))
	_act(b, leader.uid, "pratique_salve")
	assert_false(b.tactics.prepared.has(leader.uid))
	assert_eq(b.tactics.volleys, 1)


func test_a_real_hit_interrupts_the_preparation_but_absorption_does_not() -> void:
	var b := _battle()
	var leader := b.find("pratique_meneur")
	_act(b, leader.uid, "pratique_rallier")
	b.find("kame").imprint = ""
	leader.effects["bouclier"] = {"turns": 0, "amount": 9999}
	_act(b, "kame", "frapper_lance", [leader.uid])
	assert_true(b.tactics.prepared.has(leader.uid), "bouclier : aucun PV perdu")
	leader.effects.erase("bouclier")
	var events := _act(b, "kame", "frapper_lance", [leader.uid])
	assert_false(b.tactics.prepared.has(leader.uid))
	assert_eq(b.tactics.interruptions, 1)
	assert_true(events.any(func(e: Dictionary) -> bool: return e.type == "tactique_interrompue"))
	b.current = leader
	assert_eq(BattleAI.new(b, 5).choose().id, "pratique_rallier")


func test_formation_does_not_mutate_shared_data_or_other_encounters() -> void:
	var catalog := BattleCatalog.shared()
	var fighters := catalog.fighters.duplicate(true)
	var techniques := catalog.techniques.duplicate(true)
	var effects := catalog.effects.duplicate(true)
	var b := _battle()
	assert_eq(b.side_of(Combatant.ENEMY).size(), 3)
	assert_true(b.moments.training)
	assert_true("cercle_de_lance" in b.find("kame").techniques)
	assert_eq(catalog.fighters, fighters)
	assert_eq(catalog.techniques, techniques)
	assert_eq(catalog.effects, effects)
	var normal := Battle.create(catalog, "essai_gardes", 17)
	normal.start()
	assert_false(normal.tactics.active())
	assert_eq(normal.tactics.power_mult(normal.find("kame"), ""), 1.0)
	assert_false(normal.results().has("tactique"))


func test_three_approaches_can_win_without_timing_or_active_defense() -> void:
	var sim := load("res://tests/helpers/formation_sim.gd")
	for strategy in ["gardien", "zone", "meneur"]:
		var wins := 0
		var turns := 0
		for seed_ in range(1, 11):
			var b: Battle = sim.play(strategy, seed_)
			assert_false(b.outcome.is_empty(), "la rencontre doit finir")
			wins += 1 if b.outcome == "victoire" else 0
			turns += b.turn_count
		print("FORMATION ", strategy, " victoires=", wins, "/10 tours_moyens=", turns / 10.0)
		assert_gte(wins, 7, strategy + " : plusieurs chemins doivent rester viables")


func test_recorded_decisions_replay_tactics_and_health_identically() -> void:
	var sim := load("res://tests/helpers/formation_sim.gd")
	var first: Battle = sim.play("meneur", 9)
	var replay := Battle.create(PracticeCatalog.make("formation"), "pratique", 9)
	replay.momentum.configure()
	replay.start()
	for decision in first.log:
		replay.next_turn()
		replay.perform(BattleAction.from_dict(decision), String(decision.get("defense", "")))
	replay.next_turn()
	assert_eq(replay.results(), first.results())


func test_intercepted_hits_keep_the_offensive_timing_bonus() -> void:
	var losses: Array[int] = []
	for timing in ["", "parfait"]:
		var b := _battle(17)
		b.current = b.find("kame")
		var action := BattleAction.make("technique", "kame", "frapper_lance", ["pratique_tireur"])
		action.timing = timing
		b.perform(action)
		var guard := b.find("pratique_gardien")
		losses.append(guard.max_hp - guard.hp)
	assert_gt(losses[1], losses[0], "l'interception ne doit pas effacer un timing parfait")
