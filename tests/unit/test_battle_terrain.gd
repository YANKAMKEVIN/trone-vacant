extends GutTest
## États de terrain en combat (« Climats et milieux » v1, section 7) : chaque état applique
## exactement ses nombres, touche les deux camps, et rien ne change sans état.

const F := preload("res://tests/helpers/battle_fixture.gd")
const TIR := {"nom": "Tir", "categorie": "technique", "cout": 0, "poids": "normal",
	"stat": "force", "puissance": 100, "cible": "ennemi", "portee": true, "tir": true}

var events: Array[Dictionary] = []


func before_each() -> void:
	events = []


## Combat « test » sous l'état [param state] (« » = aucun), déjà commencé.
func _battle(state: String, team: Array = [{"id": "heros"}], foes: Array = [{"id": "ennemi"}],
		foe: Dictionary = {}, near_fire: bool = false, seed_: int = 3) -> Battle:
	var fighters := {"heros": F.profile(), "allie": F.profile(), "ennemi": F.profile(foe),
		"archer": F.profile()}
	var c := F.catalog(fighters, team, foes)
	c.techniques["tir"] = TIR
	var b := Battle.create(c, "test", seed_)
	if not state.is_empty():
		b.set_terrain(BattleTerrain.make(ClimateCatalog.shared(), state, near_fire))
	events = b.start()
	return b


## Dégâts de [param tech] du héros sur l'ennemi (même graine pour comparer).
func _hit(state: String, tech: String) -> int:
	var b := _battle(state)
	var out: Array[Dictionary] = []
	b.resolver.use(b.find("heros"), tech, ["ennemi"] as Array[String], out)
	return int(F.of_type(out, "degats")[0]["montant"])


func test_no_state_changes_nothing() -> void:
	var b := _battle("")
	assert_false(b.terrain.is_active())
	assert_eq(b.find("heros").energy, 40)
	assert_eq(F.of_type(events, "terrain").size(), 0)


func test_cold_starts_everyone_at_30_unless_a_fire_is_near() -> void:
	var b := _battle("froid")
	assert_eq(b.find("heros").energy, 30)
	assert_eq(b.find("ennemi").energy, 30, "les deux camps")
	assert_eq(F.of_type(events, "terrain")[0]["etat"], "froid", "annoncé à l'entrée")
	var warm := _battle("froid", [{"id": "heros"}], [{"id": "ennemi"}], {}, true)
	assert_false(warm.terrain.is_active(), "un feu à 8 m l'annule")
	assert_eq(warm.find("heros").energy, 40)


func test_mist_ridge_wind_and_smoke_cut_shots_by_a_quarter() -> void:
	var base := float(_hit("", "tir"))
	for state in ["brume", "vent_cretes", "fumee"]:
		assert_almost_eq(_hit(state, "tir") / base, 0.75, 0.02, state)
	assert_eq(_hit("brume", "frapper_garde"), _hit("", "frapper_garde"),
		"le corps à corps n'est pas touché")


func test_mist_hides_the_back_row_from_shots_until_revealed() -> void:
	var b := _battle("brume", [{"id": "heros"}],
		[{"id": "ennemi"}, {"id": "archer", "rang": "arriere"}])
	var reach := b.targeting.reachable(b.find("heros"), TIR)
	assert_eq(reach.map(func(c: Combatant) -> String: return c.uid), ["ennemi"])
	b.bestiary["archer"] = []
	reach = b.targeting.reachable(b.find("heros"), TIR)
	assert_eq(reach.size(), 2, "une cible révélée redevient visable")


func test_mist_keeps_veil_one_more_action() -> void:
	var b := _battle("brume")
	var hero := b.find("heros")
	b.status.apply(hero, hero, "voile", 1.0, events)
	F.act(b, "technique", "heros", "frapper_garde", ["ennemi"])
	assert_true(hero.has_effect("voile"), "la première action ne le consomme pas")
	F.act(b, "technique", "heros", "frapper_garde", ["ennemi"])
	assert_false(hero.has_effect("voile"))


func test_storm_lightning_hits_harder_and_paralyses_more() -> void:
	assert_almost_eq(_hit("orage", "foudre") / float(_hit("", "foudre")), 1.25, 0.02)
	var t := BattleTerrain.make(ClimateCatalog.shared(), "orage")
	assert_almost_eq(t.effect_chance("paralysie", 0.2), 0.3, 0.0001)
	assert_almost_eq(t.effect_chance("brulure", 0.3), 0.3, 0.0001)


func test_spring_heals_more_and_freezing_night_less_with_stronger_shields() -> void:
	var cat := ClimateCatalog.shared()
	var soin := {"voie": "soin"}
	assert_almost_eq(BattleTerrain.make(cat, "source").heal_mult(soin), 1.15, 0.0001)
	assert_almost_eq(BattleTerrain.make(cat, "source").heal_mult({}), 1.0, 0.0001,
		"un objet de soin n'est pas une voie")
	var night := BattleTerrain.make(cat, "nuit_glacee")
	assert_almost_eq(night.heal_mult(soin), 0.8, 0.0001)
	assert_almost_eq(night.shield_mult(), 1.2, 0.0001)
	assert_false(BattleTerrain.make(cat, "nuit_glacee", true).is_active(), "le feu l'annule")


func test_marsh_slows_everyone_for_one_turn() -> void:
	var b := _battle("marais")
	for uid in ["heros", "ennemi"]:
		assert_true(b.find(uid).has_effect("ralenti"), uid)
		assert_eq(int(b.find(uid).effects["ralenti"]["turns"]), 1)


func test_harmattan_gust_every_three_table_rounds() -> void:
	var b := _battle("harmattan", [{"id": "heros", "impregnation": "vent"}, {"id": "allie"}])
	assert_eq(b.terrain.round_length, 3)
	var pulses := 0
	var played := 0
	while played < 9:
		var ev := b.next_turn()
		pulses += F.of_type(ev, "terrain_pulsation").size()
		if F.of_type(ev, "terrain_pulsation").size() > 0:
			assert_eq(played + 1, 9, "la rafale tombe au neuvième tour (3 tours de table)")
			assert_true(b.find("allie").has_effect("ralenti") or b.current.uid == "allie")
			assert_false(b.find("heros").has_effect("ralenti"), "le Vent ne ralentit pas")
		played += 1
		b.perform(BattleAction.make("defendre", b.current.uid))
	assert_eq(pulses, 1)


func test_flood_slows_the_front_row_except_water_bearers() -> void:
	var b := _battle("crue", [{"id": "heros", "impregnation": "eau"}],
		[{"id": "ennemi"}, {"id": "archer", "rang": "arriere"}])
	b.terrain.turns = b.terrain.round_length * 3 - 1
	var ev: Array[Dictionary] = []
	b.terrain.on_turn(b, b.find("heros"), ev)
	assert_eq(F.of_type(ev, "terrain_pulsation").size(), 1)
	assert_true(b.find("ennemi").has_effect("ralenti"), "rang avant")
	assert_false(b.find("archer").has_effect("ralenti"), "rang arrière")
	assert_false(b.find("heros").has_effect("ralenti"), "porteur de l'Eau")
	assert_eq(b.terrain.turns_to_pulse(), b.terrain.round_length * 3)


func test_gloom_reveals_a_weakness_only_on_the_second_hit() -> void:
	var b := _battle("penombre", [{"id": "heros"}], [{"id": "ennemi"}], {"faiblesses": ["feu"]})
	var hero := b.find("heros")
	var out: Array[Dictionary] = []
	b.resolver.use(hero, "brandon", ["ennemi"] as Array[String], out)
	assert_eq(b.known_weaknesses(b.find("ennemi")), [], "caché au premier coup")
	b.resolver.use(hero, "brandon", ["ennemi"] as Array[String], out)
	assert_eq(b.known_weaknesses(b.find("ennemi")), ["feu"], "révélé au deuxième")


func test_smoke_makes_burn_last_one_more_turn() -> void:
	var b := _battle("fumee")
	b.status.apply(b.find("heros"), b.find("ennemi"), "brulure", 1.0, events)
	assert_eq(int(b.find("ennemi").effects["brulure"]["turns"]), 4)
