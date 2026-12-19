extends GutTest


func _battle() -> Battle:
	var b := Battle.create(PracticeCatalog.make("conduit"), "pratique", 33)
	b.start()
	return b


func _act(b: Battle, c: Combatant, action: BattleAction) -> Array[Dictionary]:
	b.current = c
	var events := b.perform(action)
	assert_false(events.any(func(e: Dictionary) -> bool: return e.type == "refus"), str(events))
	return events


func _charge(b: Battle) -> void:
	var c := b.find("pilote_porte_conduit")
	_act(b, c, b.tactics.choose(c))
	_act(b, c, b.tactics.choose(c))


func test_charge_locks_target_and_waits_for_an_ally_action() -> void:
	var b := _battle()
	var c := b.find("pilote_porte_conduit")
	_charge(b)
	var cycle := b.tactics.conduit
	assert_eq(cycle.phase, "charge")
	assert_eq(cycle.target, "kame")
	assert_eq(b.tactics.choose(c).kind, "defendre")
	_act(b, b.find("alma"), BattleAction.make("defendre", "alma"))
	var attack := b.tactics.choose(c)
	assert_eq(attack.id, "conduit_frappe")
	assert_eq(attack.targets, ["kame"] as Array[String])
	_act(b, c, attack)
	assert_eq(cycle.phase, "purge")
	assert_eq(b.tactics.choose(c).id, "conduit_purge")
	_act(b, c, b.tactics.choose(c))
	assert_eq(cycle.phase, "pointe")


func test_dead_target_is_never_replaced() -> void:
	var b := _battle()
	_charge(b)
	b.find("kame").hp = 0
	assert_eq(b.tactics.choose(b.find("pilote_porte_conduit")).id, "conduit_purge")
	assert_eq(b.tactics.conduit.target, "kame")


func test_ordinary_hit_keeps_charge_but_breaking_hit_cancels() -> void:
	var b := _battle()
	_charge(b)
	var c := b.find("kame")
	_act(b, c, BattleAction.make("technique", "kame", "frapper_lance", ["pilote_porte_conduit"]))
	assert_eq(b.tactics.conduit.phase, "charge")
	c.weapon = "masse"
	c.energy = 100
	var events := _act(b, c, BattleAction.make("technique", "kame", "fracas", ["pilote_porte_conduit"]))
	assert_false(events.any(func(e: Dictionary) -> bool: return e.type == "refus"))
	assert_eq(b.tactics.conduit.phase, "purge")


func test_pilot_catalog_is_isolated_and_not_inserted_in_the_story() -> void:
	var shared := BattleCatalog.shared()
	assert_false(shared.fighters.has("pilote_porte_conduit"))
	var b := _battle()
	assert_true(b.moments.training)
	assert_eq(b.side_of(Combatant.ENEMY).size(), 1)
	assert_false(shared.techniques.has("conduit_frappe"))


func test_hidden_target_cancels_without_retargeting() -> void:
	var b := _battle()
	_charge(b)
	b.find("kame").effects["voile"] = {"duree": 2}
	assert_eq(b.tactics.choose(b.find("pilote_porte_conduit")).id, "conduit_purge")
	assert_eq(b.tactics.conduit.target, "kame")


func test_paralysis_cancels_charge_and_purge_does_not_hurt_anyone() -> void:
	var b := _battle()
	_charge(b)
	var actor := b.find("pilote_porte_conduit")
	actor.effects["paralysie"] = {"duree": 1}
	assert_eq(b.tactics.choose(actor).id, "conduit_purge")
	actor.effects.clear()
	var events := _act(b, actor, b.tactics.choose(actor))
	assert_false(events.any(func(e: Dictionary) -> bool: return e.type == "degats"))


func test_pilot_staging_uses_its_catalog_and_shared_staging_stays_unchanged() -> void:
	var b := _battle()
	var staging := BattleStaging.shared()
	var before := staging.data.duplicate(true)
	var plan := staging.plan_for("conduit_charge", b.catalog.technique("conduit_charge"))
	assert_eq(plan.geste, "soi")
	assert_true(plan.impact.is_empty())
	assert_eq(staging.data, before)


func test_turn_start_cancels_paralysis_before_the_status_is_removed() -> void:
	var b := _battle()
	_charge(b)
	var actor := b.find("pilote_porte_conduit")
	actor.effects["paralysie"] = {"turns": 1}
	var events: Array[Dictionary] = []
	b.tactics.on_turn(actor, events)
	b.status.remove(actor, "paralysie", events)
	assert_eq(b.tactics.choose(actor).id, "conduit_purge")
	assert_eq(b.tactics.report().interruptions, 1)


func test_fast_bearer_cannot_restart_before_an_ally_exploits_recovery() -> void:
	var b := _battle()
	_charge(b)
	var actor := b.find("pilote_porte_conduit")
	_act(b, b.find("alma"), BattleAction.make("defendre", "alma"))
	_act(b, actor, b.tactics.choose(actor))
	_act(b, actor, b.tactics.choose(actor))
	assert_eq(b.tactics.choose(actor).id, "conduit_purge")
	_act(b, b.find("alma"), BattleAction.make("defendre", "alma"))
	assert_eq(b.tactics.choose(actor).id, "conduit_pointe")
