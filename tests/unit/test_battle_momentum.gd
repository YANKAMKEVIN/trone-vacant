extends GutTest
## Ouverture, interventions et phases : état transitoire et simulation de base inchangée.


func test_break_opens_once_and_next_ally_hit_consumes_it() -> void:
	var b := Battle.create(BattleCatalog.shared(), "essai_gardes", 33)
	var enemy := b.find("garde_essomba#1")
	var events: Array[Dictionary] = []
	b.momentum.add(enemy, 500, events)
	assert_eq(b.momentum.ratio(enemy), 0.0, "simulation historique sans nouveauté")
	b.momentum.configure({}, true)
	b.momentum.add(enemy, 100, events)
	b.momentum.add(enemy, 100, events)
	assert_eq(events.size(), 1)
	assert_eq(b.momentum.consume(enemy, b.find("kame"), events), 1.0)
	assert_almost_eq(b.momentum.consume(b.find("kame"), enemy, events), 1.3, 0.001)
	assert_eq(b.momentum.consume(b.find("kame"), enemy, events), 1.0)
	assert_eq(b.momentum.ratio(enemy), 0.0)


func test_companion_only_protects_once_when_present_alive_and_loyal() -> void:
	var b := Battle.create(BattleCatalog.shared(), "essai_gardes", 33)
	var hero := b.find("kame")
	var friend := b.find("alma")
	var enemy := b.find("garde_essomba#1")
	var flags := {"allegeance.alma": 50}
	b.momentum.configure(flags, true)
	flags["allegeance.alma"] = 0
	var events: Array[Dictionary] = []
	hero.hp = 100
	friend.active = false
	assert_eq(b.momentum.protect(hero, 120, enemy, events), 120)
	friend.active = true
	friend.hp = 0
	assert_eq(b.momentum.protect(hero, 120, enemy, events), 120)
	friend.hp = friend.max_hp
	b.resolver.hurt(hero, 120, enemy, events)
	assert_eq(hero.hp, 40)
	assert_eq(events[0].type, "intervention")
	assert_eq(b.momentum.protect(hero, 120, enemy, events), 120)
	assert_eq(flags["allegeance.alma"], 0, "jamais de mutation des drapeaux")


func test_perfect_sequence_builds_break_and_prepares_link_once() -> void:
	var b := Battle.create(BattleCatalog.shared(), "essai_gardes", 33)
	b.momentum.configure({"allegeance.alma": 50}, true)
	var hero := b.find("kame")
	var friend := b.find("alma")
	var enemy := b.find("garde_essomba#1")
	hero.energy = 0
	friend.energy = 0
	var events: Array[Dictionary] = []
	b.momentum.parry(hero, enemy, events)
	b.momentum.parry(hero, enemy, events)
	assert_eq(hero.energy, 10)
	assert_eq(friend.energy, 10)
	assert_eq(b.momentum.ratio(enemy), 0.5)
	assert_eq(events.filter(func(e: Dictionary) -> bool: return e.type == "appui_lie").size(), 1)


func test_captain_phases_change_ai_without_mutating_shared_profile() -> void:
	var catalog := BattleCatalog.shared()
	var original := (catalog.fighters.capitaine_essomba as Dictionary).duplicate(true)
	var b := Battle.create(catalog, "essai_capitaine", 33)
	b.momentum.configure({}, true)
	var enemy := b.find("capitaine_essomba")
	assert_true(enemy.techniques.is_empty(), "première garde : coup simple seulement")
	var events: Array[Dictionary] = []
	enemy.hp = roundi(enemy.max_hp * 0.6)
	b.boss.check(events)
	assert_eq(enemy.phase, 1)
	assert_eq(enemy.techniques, ["taillade"] as Array[String])
	assert_eq(enemy.cycle.technique, "taillade")
	enemy.hp = roundi(enemy.max_hp * 0.25)
	b.boss.check(events)
	assert_eq(enemy.phase, 2)
	assert_eq(enemy.techniques, ["crochet_du_traqueur"] as Array[String])
	assert_eq(catalog.fighters.capitaine_essomba, original)
	b.current = enemy
	enemy.turns_played = 1
	enemy.energy = 100
	assert_eq(BattleAI.new(b, 5).choose().id, "crochet_du_traqueur")


func test_cues_distinguish_sweep_chain_and_feint() -> void:
	assert_ne(BattleMomentum.cue("taillade", "coup", false),
		BattleMomentum.cue("taillade", "sol", false))
	assert_ne(BattleMomentum.cue("taillade", "coup", false),
		BattleMomentum.cue("taillade", "coup", true))


func test_enabled_rules_and_recorded_defenses_replay_identically() -> void:
	var catalog := PracticeCatalog.make("boss")
	var b := Battle.create(catalog, "pratique", 33)
	b.momentum.configure({"allegeance.alma": 50}, true)
	var ai := BattleAI.new(b, 91)
	b.start()
	for i in 200:
		b.next_turn()
		if b.current == null:
			break
		var action := ai.choose()
		action.timing = "parfait" if b.current.is_ally() else ""
		b.perform(action, "parade_parfaite" if not b.current.is_ally() else "")
	assert_false(b.outcome.is_empty())
	var replay := Battle.create(catalog, "pratique", 33)
	replay.momentum.configure({"allegeance.alma": 50}, true)
	replay.start()
	for decision in b.log:
		replay.next_turn()
		replay.perform(BattleAction.from_dict(decision), String(decision.get("defense", "")))
	replay.next_turn()
	assert_eq(replay.results(), b.results())
	assert_eq(replay.momentum.gauges, b.momentum.gauges)


func test_story_keeps_break_off_until_kevin_turns_it_on() -> void:
	# Choix de Kevin du 12 décembre : le Déséquilibre reste coupé dans le récit (elan.json).
	assert_false(BattleMomentum.active_by_default())
	var b := Battle.create(BattleCatalog.shared(), "essai_gardes", 33)
	var enemy := b.find("garde_essomba#1")
	var hero := b.find("kame")
	b.momentum.configure({"allegeance.alma": 99})
	assert_false(b.momentum.enabled)
	var events: Array[Dictionary] = []
	b.momentum.add(enemy, 500, events)
	assert_eq(b.momentum.ratio(enemy), 0.0)
	hero.hp = 10
	assert_eq(b.momentum.protect(hero, 50, enemy, events), 50, "aucune protection offerte")
	assert_true(events.is_empty())
