extends GutTest
## Points 29 et 41 : anneau rouge au sol sous l'allié visé pendant l'élan ennemi.
var _flags: Dictionary
var _battle: Battle

func before_each() -> void:
	_flags = HeroNames.flags.duplicate(true)
	HeroNames.flags = {"chapitre1.fini": true}

func after_each() -> void:
	HeroNames.flags = _flags

func make_stage() -> BattleStage:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	battle.fighters.assign([battle.find("kame"), battle.find("garde_essomba#1")])
	battle.start()
	_battle = battle
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(battle)
	return stage

func test_ring_lights_under_the_target_then_goes_away() -> void:
	var stage := make_stage()
	var rings := BattleThreatRing.show(stage, ["kame"], 0.2)
	assert_eq(rings.size(), 1)
	var ring := rings[0]
	var feet := stage.figure("kame").global_position
	assert_almost_eq(Vector2(ring.global_position.x, ring.global_position.z),
		Vector2(feet.x, feet.z), Vector2(0.01, 0.01))
	assert_lt(ring.global_position.y - feet.y, 0.05, "posé au sol")
	await wait_seconds(0.18)
	assert_gt((ring.material_override as StandardMaterial3D).albedo_color.a, 0.5, "visible pendant l'élan")
	await wait_seconds(0.6)
	assert_false(is_instance_valid(ring), "éteint après le coup")

func test_unknown_targets_are_skipped_and_a_new_ring_replaces_the_old() -> void:
	var stage := make_stage()
	assert_eq(BattleThreatRing.show(stage, ["personne"], 0.2).size(), 0)
	var first := BattleThreatRing.show(stage, ["kame"], 1.0)[0]
	var second := BattleThreatRing.show(stage, ["kame"], 1.0)[0]
	assert_false(is_instance_valid(first))
	assert_true(is_instance_valid(second))

func test_reduced_motion_keeps_the_ring_still() -> void:
	var stage := make_stage()
	stage.reduced_motion = true
	var ring := BattleThreatRing.show(stage, ["kame"], 0.3)[0]
	await wait_seconds(0.2)
	assert_eq(ring.scale, Vector3.ONE)

func test_disabled_in_2d() -> void:
	var stage := BattleStage2D.new()
	assert_false(BattleThreatRing.enabled(stage))
	stage.free()

func test_enemy_readable_windup_lights_the_ring_under_the_ally() -> void:
	var stage := make_stage()
	var d := BattleDirector.new(stage, _battle)
	BattleStrikes.readable_windup(d, "garde_essomba#1", "kame", 0.3)
	await wait_seconds(0.1)
	assert_not_null(stage.get_node_or_null(BattleThreatRing.NAME_PREFIX + "kame"))
	await wait_seconds(0.4)
