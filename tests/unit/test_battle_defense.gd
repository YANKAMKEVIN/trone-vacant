extends GutTest
## Esquive et parade du tour ennemi (`data/battle/defense.json`, [BattleDefense]) : jugement du
## toucher, effet sur le coup, Énergie, contre-attaque, journal rejoué, et équilibrage qui reste
## celui des chapitres sans aucune défense.

const F := preload("res://tests/helpers/battle_fixture.gd")


func _foe_strikes(b: Battle, defense: String) -> Array[Dictionary]:
	F.give_turn(b, "ennemi")
	return b.perform(BattleAction.make("technique", "ennemi", "frapper_garde", ["heros"]), defense)


func test_judge_reads_the_offset_to_the_impact() -> void:
	var lat := float(BattleDefense.data()["latence_s"])
	assert_eq(BattleDefense.judge("parade", lat), "parade_parfaite", "pile à l'impact")
	assert_eq(BattleDefense.judge("parade", lat - 0.08), "parade", "un peu tôt")
	assert_eq(BattleDefense.judge("parade", lat + 0.08), "parade", "un peu tard")
	assert_eq(BattleDefense.judge("parade", lat - 0.3), "rate", "bien trop tôt")
	assert_eq(BattleDefense.judge("esquive", lat - 0.14), "esquive", "l'esquive pardonne plus")
	assert_eq(BattleDefense.judge("esquive", lat + 0.25), "rate")
	assert_eq(BattleDefense.judge("", 0.0), "rate", "sans toucher, le coup porte")


func test_wider_window_forgives_more() -> void:
	var off := float(BattleDefense.data()["latence_s"]) - 0.2
	assert_eq(BattleDefense.judge("parade", off, 1.0), "rate")
	var wide := float(BattleDefense.mode("tres_large")["echelle"])
	assert_ne(BattleDefense.judge("parade", off, wide), "rate", "fenêtre très large")
	assert_gt(BattleDefense.late_limit(wide), BattleDefense.late_limit(1.0))
	assert_true(bool(BattleDefense.mode("auto").get("auto", false)))
	assert_true("normale" in BattleDefense.mode_ids())


func test_missed_defense_takes_the_full_hit() -> void:
	var b := F.duel()
	var hp := b.find("heros").hp
	var events := _foe_strikes(b, "rate")
	assert_lt(b.find("heros").hp, hp)
	assert_eq(F.of_type(events, "esquive").size() + F.of_type(events, "parade").size(), 0)


func test_dodge_avoids_damage_and_effects() -> void:
	var b := F.duel()
	var hp := b.find("heros").hp
	var events := _foe_strikes(b, "esquive")
	assert_eq(b.find("heros").hp, hp, "aucun dégât")
	assert_eq(F.of_type(events, "esquive").size(), 1)
	assert_eq(F.of_type(events, "degats").size(), 0)
	assert_eq(F.of_type(events, "contre").size(), 0, "l'esquive n'ouvre pas de contre")


func test_parry_gives_energy() -> void:
	var b := F.duel()
	var before := b.find("heros").energy
	var events := _foe_strikes(b, "parade")
	assert_eq(F.of_type(events, "parade").size(), 1)
	assert_eq(b.find("heros").energy - before,
		int(BattleDefense.data()["energie"]["parade"]))


func test_perfect_parry_counters_the_attacker() -> void:
	var b := F.duel()
	var foe_hp := b.find("ennemi").hp
	var events := _foe_strikes(b, "parade_parfaite")
	assert_eq(F.of_type(events, "parade_parfaite").size(), 1)
	var counter := F.of_type(events, "contre")
	assert_eq(counter.size(), 1)
	assert_eq(counter[0]["uid"], "heros")
	assert_lt(b.find("ennemi").hp, foe_hp, "la contre-attaque blesse")
	assert_eq(b.find("heros").hp, b.find("heros").max_hp)


func test_multi_hit_is_blocked_once_per_defender() -> void:
	var b := F.duel({}, {"techniques": ["frapper_sabre"], "armes": ["sabre"]})
	F.give_turn(b, "ennemi")
	b.find("ennemi").weapon = "sabre"
	var events := b.perform(BattleAction.make("technique", "ennemi", "frapper_sabre", ["heros"]),
		"parade")
	assert_eq(F.of_type(events, "parade").size(), 1, "un seul retour")
	assert_eq(F.of_type(events, "degats").size(), 0, "les deux coups sont parés")


func test_allies_attacks_ignore_defense() -> void:
	var b := F.duel()
	F.give_turn(b, "heros")
	var events := b.perform(BattleAction.make("technique", "heros", "frapper_garde", ["ennemi"]),
		"parade_parfaite")
	assert_eq(F.of_type(events, "degats").size(), 1, "seuls les coups ennemis se parent")
	assert_eq(F.of_type(events, "contre").size(), 0)


func test_preview_matches_the_action_without_resolving() -> void:
	var b := F.duel()
	F.give_turn(b, "ennemi")
	var action := BattleAction.make("technique", "ennemi", "frapper_garde", ["heros"])
	var state := b.rng.state
	var intent := BattleDefense.preview(b, action)
	assert_eq(b.rng.state, state, "l'aperçu ne tire pas au hasard")
	assert_true(intent["defendable"])
	var events := b.perform(action)
	for key in ["type", "uid", "technique", "nom", "categorie", "cibles"]:
		assert_eq(intent[key], events[0][key], key)
	F.give_turn(b, "heros")
	assert_false(BattleDefense.preview(b, BattleAction.make("technique", "heros", "frapper_garde",
		["ennemi"]))["defendable"], "le coup d'un allié ne se pare pas")


func test_defense_is_logged_and_replays_identically() -> void:
	var catalog := BattleCatalog.shared()
	var first := BattleSim.play(catalog, "essai_gardes", 5, "normal", "", "moyen")
	assert_true(first.log.any(func(d: Dictionary) -> bool: return d.has("defense")))
	var replay := Battle.create(catalog, "essai_gardes", 5)
	replay.start()
	for decision in first.log:
		replay.next_turn()
		replay.perform(BattleAction.from_dict(decision), String(decision.get("defense", "")))
	replay.next_turn()
	assert_eq(replay.results(), first.results())


func test_defending_well_never_loses_more_often() -> void:
	var catalog := BattleCatalog.shared()
	for id in ["essai_gardes", "essai_capitaine"]:
		var none := float(BattleSim.win_rate(catalog, id, 40)["victoires"])
		var good := float(BattleSim.win_rate(catalog, id, 40, "", "moyen")["victoires"])
		assert_gte(good, none, id)


func test_enemies_hit_harder_since_parry_but_never_more_than_the_rule() -> void:
	var catalog := BattleCatalog.shared()
	var top := catalog.rule_f("degats_ennemis", 1.0)
	assert_almost_eq(top, 1.2, 0.001, "choix de Kevin du 11 décembre : +20 %")
	for id: String in catalog.encounters:
		var mult := Battle.create(catalog, id, 1).enemy_damage
		# Exception écrite : le prologue force la main aux soldats pour que Kamé et Fatou soient
		# presque vaincus avant l'éclair d'Alma (Kevin, 16 décembre) : « degats_scenarises ».
		var scripted := bool((catalog.encounters[id] as Dictionary).get("degats_scenarises", false))
		assert_between(mult, 0.8, maxf(top, mult) if scripted else top, id)  # ch1_loups adoucis à 0,8 [D] (15 décembre)
	var soft := F.duel()
	soft.enemy_damage = 1.0
	var hard := F.duel()
	hard.enemy_damage = 1.2
	var hits: Array[int] = []
	for b in [soft, hard]:
		var events := _foe_strikes(b, "")
		hits.append(int(F.of_type(events, "degats")[0]["montant"]))
	assert_gt(hits[1], hits[0], "le même coup, plus fort")
