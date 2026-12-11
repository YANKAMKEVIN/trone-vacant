extends GutTest
## La bataille d'armée de la plaine (dossier 11, sections 6.2 et 7.4) : des couloirs qui avancent
## seuls, quatre ordres, la trahison, et une bataille qui ne se perd jamais.


func _strong() -> Dictionary:
	var flags := {"ch13.koffi": "rejoint", "ch13.yao": "ecart", "serment.tidiane": true,
		"unite.veilleuses": true, "kossa.digue_reparee": true, "seconde_trahison_dejouee": true}
	for id in ProvinceAllegiance.ids():
		flags["serment.%s" % id] = "jure"
	return flags


func test_auto_placement_fills_every_lane() -> void:
	var p := WarCouncil.placement(_strong())
	assert_eq(p.size(), ArmyForce.allied_units(_strong()).size())
	var used := {}
	for id: Variant in p:
		used[p[id]] = true
	for lane in SiegeBattle.lanes():
		assert_true(used.has(lane), "%s tenu" % lane)


func test_strong_army_reaches_the_walls() -> void:
	var b := SiegeBattle.from_flags(_strong())
	b.run_to_end()
	assert_eq(b.lost_lanes(), [] as Array[String])
	assert_eq(b.reached_lanes().size(), 3)


func test_weak_army_loses_lanes_unless_held() -> void:
	var flags := {"ch13.koffi": "ecart", "ch13.yao": "ecart"}
	var b := SiegeBattle.from_flags(flags)
	b.run_to_end()
	assert_eq(b.lost_lanes(), ["gauche", "droite"] as Array[String], "le centre a l'équipe")
	var held := SiegeBattle.from_flags(flags)
	for lane in SiegeBattle.lanes():
		held.give(lane, "tenir")
	held.run_to_end()
	assert_eq(held.lost_lanes(), [] as Array[String], "TENIR ne recule pas")


func test_charge_then_tired() -> void:
	var b := SiegeBattle.from_flags({"ch13.koffi": "ecart", "ch13.yao": "ecart"})
	b.give("gauche", "charger")
	var start := float(b.terrain.gauche)
	b.advance(6.0)
	assert_gt(float(b.terrain.gauche), start, "la charge gagne")
	b.advance(7.0)
	assert_true(b.is_tired("gauche"))
	var tired_at := float(b.terrain.gauche)
	b.advance(3.0)
	assert_lt(float(b.terrain.gauche), tired_at, "l'unité épuisée recule")


func test_support_helps_neighbours() -> void:
	var flags := {"ch13.koffi": "ecart", "ch13.yao": "ecart"}
	var plain := SiegeBattle.from_flags(flags)
	var helped := SiegeBattle.from_flags(flags)
	helped.give("centre", "soutenir")
	plain.advance(10.0)
	helped.advance(10.0)
	assert_gt(float(helped.terrain.gauche), float(plain.terrain.gauche))


func test_orders_are_checked() -> void:
	var b := SiegeBattle.new()
	assert_false(b.give("haut", "avancer"))
	assert_false(b.give("gauche", "fuir"))
	assert_true(b.give("gauche", "tenir"))


func test_betrayal_strikes_the_traitor_lane() -> void:
	var b := SiegeBattle.new({"hautes_terres": "droite", "monts": "gauche"},
		{"hautes_terres": 3, "monts": 1}, 4, 0, "hautes_terres")
	assert_eq(b.traitor_lane, "droite")
	watch_signals(b)
	b.advance(53.0)
	var before := float(b.terrain.droite)
	b.advance(2.0)
	assert_signal_emitted_with_parameters(b, "betrayed", ["droite"])
	assert_lt(float(b.terrain.droite), before - 15.0)
	assert_eq(int(b.strength.droite), 0)


func test_same_battle_same_result() -> void:
	var a := SiegeBattle.from_flags(_strong())
	var b := SiegeBattle.from_flags(_strong())
	a.advance(37.3)
	for i in 373:
		b.step(0.1)
	assert_almost_eq(float(a.terrain.gauche), float(b.terrain.gauche), 0.5)


func test_council_moves_and_one_camp_guard() -> void:
	var flags := _strong()
	flags.merge(WarCouncil.move(flags, "monts", "camp"), true)
	assert_eq(WarCouncil.camp_guard(flags), "monts")
	flags.merge(WarCouncil.move(flags, "kossa", "camp"), true)
	assert_eq(WarCouncil.camp_guard(flags), "kossa")
	assert_eq(str(WarCouncil.placement(flags).monts), "centre")
	assert_eq(WarCouncil.move(flags, "kossa", "ciel"), {})
	assert_eq(WarCouncil.move(flags, "inconnu", "gauche"), {})


func test_battle_ends_after_many_small_frames() -> void:
	# Bug du bot : l'écran s'arrêtait à 89,9999 s et la bataille n'était jamais « finie ».
	var b := SiegeBattle.from_flags(_strong())
	var dt := 1.0 / 60.0
	while b.elapsed < b.duration() - 0.001:
		b.advance(minf(dt, b.duration() - b.elapsed))
	assert_true(b.finished())
