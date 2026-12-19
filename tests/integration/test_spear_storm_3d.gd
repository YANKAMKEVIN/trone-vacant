extends GutTest
var _flags: Dictionary
var _cap: int

func before_each() -> void:
	_flags = HeroNames.flags.duplicate(true)
	_cap = Engine.max_fps
	Engine.max_fps = 60
	HeroNames.flags = {}

func after_each() -> void:
	HeroNames.flags = _flags
	Engine.max_fps = _cap

func _duel(adult: bool = false) -> BattleDirector:
	HeroNames.flags = {"chapitre1.fini": true} if adult else {}
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var hero := battle.find("kame")
	var guard := battle.find("garde_essomba#1")
	battle.fighters.assign([hero, guard])
	battle.start()
	battle.current = hero
	hero.energy = 100
	hero.imprint = "foudre"
	guard.hp = 900
	guard.max_hp = 900
	var stage := BattleStage.new()
	stage.speed = 2.0
	add_child_autofree(stage)
	stage.build(battle)
	var d := BattleDirector.new(stage, battle)
	d._motion_id = "percee"
	return d

func test_only_kames_electrified_spear_thrust_gets_the_signature() -> void:
	var d := _duel()
	assert_true(SpearStorm3D.matches(d, "kame"))
	d._motion_id = "frapper_lance"
	assert_false(SpearStorm3D.matches(d, "kame"))
	d._motion_id = "percee"
	d.battle.find("kame").imprint = "feu"
	assert_false(SpearStorm3D.matches(d, "kame"))
	d.battle.find("kame").imprint = "foudre"
	d.battle.find("kame").weapon = "sabre"
	assert_false(SpearStorm3D.matches(d, "kame"))

func test_four_phases_resolve_once_and_recover_on_both_ages_and_speeds() -> void:
	var source: Dictionary = BattleCatalog.shared().techniques.percee.duplicate(true)
	for adult in [false, true]:
		var d := _duel(adult)
		var hero := d.stage.figure("kame")
		for rate in [1.0, 2.0]:
			d.stage.speed = rate
			d.battle.current = d.battle.find("kame")
			d.battle.find("kame").energy = 100
			var action := BattleAction.make("technique", "kame", "percee", ["garde_essomba#1"])
			var shown := [0]
			var hits := [0]
			var contact := func(_a: String, _v: Array, _k: int, _t: int) -> void: hits[0] += 1
			d.impact_reached.connect(contact)
			await d.play(BattleDefense.preview(d.battle, action), [] as Array[Dictionary], func() -> void:
				shown[0] += 1
				var events := d.battle.perform(action)
				assert_eq(events[0].type, "action")
				d.stage.play_hit("garde_essomba#1", false, "kame"))
			d.impact_reached.disconnect(contact)
			assert_eq(shown[0], 1)
			assert_eq(hits[0], 1)
			assert_eq(d.battle.find("kame").energy, 75)
			assert_eq(hero.get_meta("signature_phases"),
				["preparation", "execution", "contact", "recuperation", "garde"])
			assert_lt(hero.position.distance_to(d.stage.home_of("kame").origin), 0.0001)
			assert_false(BattleFootwork.of(hero).active)
			assert_false(d.stage.figure("garde_essomba#1").has_meta("reaction_percee_foudre"))
			assert_false(bool(AuthoredCombat3D.body(hero).tree.get("parameters/combat/active")))
			await wait_process_frames(2)
			assert_null(d.stage.get_node_or_null("PerceeFoudre"))
	assert_eq(BattleCatalog.shared().techniques.percee, source, "aucune règle du catalogue modifiée")

func test_cancelled_signature_cleans_its_reaction_and_local_camera() -> void:
	var d := _duel()
	var plan := d.plan_of({"uid": "kame", "technique": "percee"})
	var original := plan.duplicate(true)
	var node := SpearStorm3D.create(d, plan, "kame", ["garde_essomba#1"] as Array[String])
	assert_eq(plan.impact, [])
	assert_ne(original.impact, [])
	node._contact("kame", ["garde_essomba#1"], 0, 0)
	assert_true(d.stage.figure("garde_essomba#1").has_meta("reaction_percee_foudre"))
	node.queue_free()
	await wait_process_frames(3)
	assert_false(d.stage.figure("garde_essomba#1").has_meta("reaction_percee_foudre"))
	assert_same(d.cam.staging, d.staging)

func test_reduced_motion_disables_the_trail_and_low_tier_has_no_impact_light() -> void:
	var d := _duel()
	d.stage.reduced_motion = true
	d.fx.load = {"lumieres": false, "detail": false}
	var node := SpearStorm3D.create(d, d.plan_of({"uid": "kame", "technique": "percee"}),
		"kame", ["garde_essomba#1"] as Array[String])
	node.visual.power = 1.0
	node.visual.tracing = true
	await wait_process_frames(3)
	assert_false(node.visual._trail.visible)
	node._contact("kame", ["garde_essomba#1"], 0, 0)
	assert_eq(d.stage.get_node("DechargePercee").find_children("*", "OmniLight3D", true, false).size(), 0)
	node.queue_free()

func test_a_fallen_adult_does_not_jump_home_or_recover_into_guard() -> void:
	var d := _duel(true)
	var action := BattleAction.make("technique", "kame", "percee", ["garde_essomba#1"])
	await d.play(BattleDefense.preview(d.battle, action), [] as Array[Dictionary], func() -> void:
		d.battle.find("kame").hp = 0
		d.stage.play_fall("kame"))
	await wait_process_frames(2)
	assert_ne(d.stage.figure("kame").get_meta("trajet_combat"), "bond_retrait")
	assert_null(d.stage.get_node_or_null("PerceeFoudre"))
	assert_false(d.stage.figure("garde_essomba#1").has_meta("reaction_percee_foudre"))

func test_lightning_does_not_weaken_the_body_response_of_a_critical_hit() -> void:
	var d := _duel()
	var target := d.stage.figure("garde_essomba#1")
	target.set_meta("reaction_percee_foudre", SpearStorm3D.data().reaction)
	d.stage.play_hit("garde_essomba#1", true, "kame")
	assert_gte(float(BattleHitReaction.of(target)._spec.flexion_deg),
		float(ImpactResponse.spec(true).flexion_deg))

func test_tip_trail_expires_on_a_hold_and_breaks_at_a_clip_jump() -> void:
	var fx := StormSpearFx.new()
	fx._spec = SpearStorm3D.data()
	fx._record_trace(Vector3.ZERO)
	fx._clock = 0.03
	fx._record_trace(Vector3.RIGHT * 0.2)
	assert_eq(fx._history.size(), 2)
	fx._clock = 0.2
	fx._record_trace(Vector3.RIGHT * 0.2)
	assert_eq(fx._history.size(), 1, "la pause efface les points anciens")
	fx._clock = 0.21
	fx._record_trace(Vector3.UP * 3.0)
	assert_eq(fx._history.size(), 1, "ne pas relier une transition de clip")
	for i in 6:
		fx._record_trace(Vector3.UP * 3.0 + Vector3.RIGHT * i * 0.2)
	var length_ := 0.0
	for i in range(1, fx._history.size()):
		length_ += fx._history[i].distance_to(fx._history[i - 1])
	assert_lte(length_, float(fx._spec.trace.longueur_max_m))
	fx.free()
