extends GutTest
## Règles des Lacs de Brume (dossier 06) : Brouillé (l'Aile de brume du Héron), Owona qui
## disparaît dans la brume, la chute à l'eau au sommet du Grand Puits, une fois par combat.

const F := preload("res://tests/helpers/battle_fixture.gd")

var events: Array[Dictionary] = []


func before_each() -> void:
	events = []


## Un contre un dont la rencontre se joue (ou non) au bord de l'eau.
func _duel(hero: Dictionary = {}, foe: Dictionary = {}, water: bool = false) -> Battle:
	var c := F.catalog({"heros": F.profile(hero), "ennemi": F.profile(foe)},
		[{"id": "heros"}], [{"id": "ennemi"}])
	if water:
		(c.encounters["test"] as Dictionary)["eau"] = true
	var b := Battle.create(c, "test", 1)
	b.start()
	return b


func test_scrambled_strike_can_miss_and_is_spent_either_way() -> void:
	var misses := 0
	for seed_ in 40:
		var b := _duel()
		b.rng.seed = seed_
		var hero := b.find("heros")
		b.status.apply(b.find("ennemi"), hero, "brouille", 1.0, events)
		var played := F.act(b, "technique", "heros", "frapper_garde", ["ennemi"])
		assert_false(hero.has_effect("brouille"), "Brouillé part avec le coup")
		if not F.of_type(played, "manque").is_empty():
			misses += 1
			assert_eq(b.find("ennemi").hp, 200, "un coup manqué ne blesse pas")
	assert_between(misses, 8, 32, "environ une chance sur deux de manquer")


func test_scrambled_does_not_touch_a_defence() -> void:
	var b := _duel()
	var hero := b.find("heros")
	b.status.apply(b.find("ennemi"), hero, "brouille", 1.0, events)
	F.act(b, "defendre", "heros")
	assert_true(hero.has_effect("brouille"), "se défendre ne consomme pas Brouillé")


func test_the_hunter_vanishes_every_n_turns() -> void:
	var b := _duel({}, {"disparait_tous": 2})
	var foe := b.find("ennemi")
	assert_eq(foe.vanish_every, 2)
	var first := F.act(b, "defendre", "ennemi")
	assert_true(F.of_type(first, "disparait").is_empty())
	assert_false(foe.has_effect("voile"))
	var second := F.act(b, "defendre", "ennemi")
	assert_eq(F.of_type(second, "disparait").size(), 1, "à son deuxième tour, il disparaît")
	assert_true(foe.has_effect("voile"))


func test_a_veiled_foe_is_out_of_reach_but_vision_sees_and_reveals_it() -> void:
	var b := _duel({"techniques": ["vision"]})
	var foe := b.find("ennemi")
	b.status.apply(foe, foe, "voile", 1.0, events)
	var hero := b.find("heros")
	var strike := b.resolver.technique_for(hero, "frapper_garde")
	assert_true(b.targeting.choices(hero, strike).is_empty(), "on ne vise pas un Voilé")
	var vision := b.resolver.technique_for(hero, "vision")
	assert_eq(b.targeting.choices(hero, vision).size(), 1, "la Vision le voit")
	F.act(b, "technique", "heros", "vision", ["ennemi"])
	assert_false(foe.has_effect("voile"), "révélé, il perd son Voile")


func test_ai_without_a_target_looks_or_defends() -> void:
	var b := _duel()
	var foe := b.find("ennemi")
	b.status.apply(foe, foe, "voile", 1.0, events)
	var ai := BattleAI.new(b, 1)
	F.give_turn(b, "heros")
	var action := ai.choose()
	assert_eq(action.kind, "defendre", "sans Vision ni cible, on se défend")


func test_an_overturning_blow_throws_into_the_water() -> void:
	var b := _duel({}, {}, true)
	var foe := b.find("ennemi")
	var before := foe.ready_at
	b.tricks.knock_back(foe, 0.3, true, events)
	assert_eq(F.of_type(events, "a_l_eau").size(), 1)
	assert_almost_eq(foe.ready_at - before, b.queue.delay(foe) * b.catalog.rule_f("eau.retard", 1.0),
		1e-6, "à l'eau : un tour entier perdu")


func test_away_from_water_an_overturn_is_only_a_push() -> void:
	var b := _duel()
	var foe := b.find("ennemi")
	b.tricks.knock_back(foe, 0.3, true, events)
	assert_true(F.of_type(events, "a_l_eau").is_empty())
	assert_eq(F.of_type(events, "recul").size(), 1)


func test_once_per_battle_technique() -> void:
	var b := _duel({"techniques": ["aile_de_brume"]})
	var hero := b.find("heros")
	assert_eq(b.rules.technique_reason(hero, "aile_de_brume"), "")
	F.act(b, "technique", "heros", "aile_de_brume", ["ennemi"])
	hero.energy = 100
	assert_eq(b.rules.technique_reason(hero, "aile_de_brume"), "Une fois par combat.")
