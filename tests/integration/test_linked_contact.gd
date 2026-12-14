extends GutTest
## Contact du duo sur les corps réellement animés : lancer unique, phase et déplacement.

class DuoStage extends BattleStage:
	var casts: int = 0
	var on_strike: Callable

	func play_clip(uid: String, usage: String) -> float:
		if uid == "alma" and BattleMotions.legacy(usage) == "incantation":
			casts += 1
		var impact := super.play_clip(uid, usage)
		if uid == "kame" and BattleMotions.legacy(usage) == "frappe_lance" and on_strike.is_valid():
			on_strike.call()
		return impact


func _check(id: String, speed: float) -> void:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	battle.start()
	var stage := DuoStage.new()
	stage.speed = speed
	add_child_autofree(stage)
	stage.build(battle)
	var d := BattleDirector.new(stage, battle)
	var targets: Array[String] = ["garde_essomba#1"]
	var plan := d.plan_of({"uid": "kame", "technique": id})
	var aligned := LinkedPlay.aligned_beats(d, plan, "kame", "alma", targets)
	var impact: Dictionary = aligned.filter(func(b: Dictionary) -> bool:
		return b.get("impact", false))[0]
	var announced: Array[float] = []
	var order: Array[String] = []
	d.impact_ahead.connect(func(_a: String, _t: Array, seconds: float) -> void:
		announced.append(seconds))
	d.impact_reached.connect(func(_a: String, _t: Array, _k: int, _at: int) -> void:
		order.append("contact")
		var body := stage.figure("alma").get_child(0) as CharacterModel
		assert_almost_eq(body.player.current_animation_position,
			CombatClips.impact_of("incantation"), 0.06 * speed, id + " : contact du partenaire")
		if id in ["lance_d_orage", "oeil_de_l_orage"]:
			var home := stage.home_of("kame").origin
			var goal := stage.home_of(targets[0]).origin
			assert_gt(stage.figure("kame").position.distance_to(home),
				home.distance_to(goal) * 0.72 * 0.8, "le corps a réellement porté l'estoc"))
	d.impact_gate = func(_a: String, _t: Array) -> void: order.append("gate")
	await d._cinematic(plan, "kame", "alma", targets, func() -> void: order.append("show"))
	assert_eq(stage.casts, 1)
	assert_eq(order, ["contact", "gate", "show"] as Array[String])
	assert_eq(announced.size(), 1)
	assert_almost_eq(announced[0], d._read_lead() + float(impact.a) / speed, 0.001)
	print("DUO ", id, " x", speed, " impact_clip_s=", impact.a)


func test_linked_attacks_reach_the_bodily_contact_at_all_battle_speeds() -> void:
	for speed in [1.0, 1.5, 2.0]:
		for id in ["lance_d_orage", "oeil_de_l_orage", "bouclier_d_orage"]:
			await _check(id, speed)


## Reproduit sans hasard le décalage d'une image observé dans la suite complète sous charge.
func test_impact_effects_wait_for_the_real_movement_even_when_it_finishes_late() -> void:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	battle.start()
	var stage := DuoStage.new()
	stage.speed = 2.0
	add_child_autofree(stage)
	stage.build(battle)
	var d := BattleDirector.new(stage, battle)
	stage.on_strike = func() -> void: (d._contacts["kame"] as Tween).set_speed_scale(0.5)
	var home := stage.home_of("kame").origin
	var goal := stage.home_of("garde_essomba#1").origin
	var positions: Array[float] = []
	var at_impact: Array[float] = []
	stage.fx.child_entered_tree.connect(func(_node: Node) -> void:
		positions.append(stage.figure("kame").position.distance_to(home)))
	d.impact_reached.connect(func(_a: String, _t: Array, _k: int, _at: int) -> void:
		at_impact.append(positions[-1]))
	var plan := d.plan_of({"uid": "kame", "technique": "lance_d_orage"})
	await d._cinematic(plan, "kame", "alma", ["garde_essomba#1"] as Array[String],
		func() -> void: pass)
	assert_eq(at_impact.size(), 1)
	var spec := BattleMotions.recipe(BattleMotions.usage("lance_d_orage", "lance", "estoc"))
	var distance := home.distance_to(goal) - float(spec.espace.portee) * d._height("kame") / 1.7
	assert_gte(at_impact[0], distance * 0.99,
		"l'effet d'impact lui-même attend le corps, pas seulement le signal de jugement")
