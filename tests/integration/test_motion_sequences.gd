extends GutTest
## Les corps jouent chaque temps ; les règles gardent trois saisies et un bilan.


func test_four_blade_gestures_keep_three_grades_and_one_resolution() -> void:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var stage := BattleStage.new()
	stage.speed = 8.0
	add_child_autofree(stage)
	stage.build(battle)
	battle.find("kame").weapon = "sabre"
	var d := BattleDirector.new(stage, battle)
	d.partition = PartitionPlay.new(d, "danse_des_lames")
	d.partition.groups.clear()
	for k in 3:
		d.partition.groups.append({"feintes": 0, "genre": "coup"})
	var gates := [0]
	var shown := [0]
	var hits: Array[int] = []
	d.impact_gate = func(_a: String, _t: Array) -> void: gates[0] += 1
	d.impact_reached.connect(func(_a: String, _t: Array, k: int, _at: int) -> void: hits.append(k))
	var plan := d.plan_of({"uid": "kame", "technique": "danse_des_lames"})
	await d._action(plan, "kame", ["garde_essomba#1"] as Array[String],
		func() -> void: shown[0] += 1)
	assert_eq(hits, [0, 1, 2, 3] as Array[int])
	assert_eq(gates[0], 3)
	assert_eq(shown[0], 1)
	assert_eq(d._motion_beat, 3)


func test_second_sling_contact_keeps_its_projectile_and_throwing_gesture() -> void:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var actor := battle.find("kame")
	actor.weapon = "fronde"
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(battle)
	var d := BattleDirector.new(stage, battle)
	d._motion_id = "double_jet"
	d._motion_plan = d.plan_of({"uid": "kame", "technique": "double_jet"})
	var step := BattleFollow.spec(d, "kame", 1)
	assert_eq(step.geste, "tir")
	assert_eq(step.trajet, "pierre")
	assert_gt(float(step.voyage), 0.0)


func test_cast_framing_keeps_the_caster_in_the_focus() -> void:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(battle)
	var d := BattleDirector.new(stage, battle)
	var caster := d._chest("alma")
	var target := d._chest("garde_essomba#1")
	var focus := d._focus("incantation", "alma", "garde_essomba#1")
	assert_lt(focus.distance_to(caster), target.distance_to(caster) * 0.6)
	assert_gt(focus.distance_to(caster), 0.1)


func test_phantom_strike_plays_its_body_clip_at_the_predicted_contact() -> void:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var stage := BattleStage.new()
	stage.speed = 8.0
	add_child_autofree(stage)
	stage.build(battle)
	var d := BattleDirector.new(stage, battle)
	d._motion_id = "lame_fantome"
	var expected := BattleGestures.contact_time(d, "kame", "fantome")
	var actual := d._gesture("kame", "fantome", "garde_essomba#1")
	assert_almost_eq(actual, expected, 0.001)
	var body := stage.figure("kame").get_child(0) as KameModel
	var clip := (body.tree.tree_root as AnimationNodeBlendTree).get_node("combat_clip") \
		as AnimationNodeAnimation
	assert_true(clip.animation.contains("mouvement__lame_fantome"))
	await d._wait_contact("kame")
	assert_almost_eq(stage.figure("kame").scale.x, 1.0, 0.001)


func test_projectiles_leave_the_actual_hand_or_head_in_stage_coordinates() -> void:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var stage := BattleStage.new()
	stage.position = Vector3(12, 3, -5)
	add_child_autofree(stage)
	stage.build(battle)
	var d := BattleDirector.new(stage, battle)
	d._motion_id = "vision"
	d._motion_gesture = "incantation"
	var body := stage.figure("alma").get_child(0) as CharacterModel
	var head := body.skeleton.find_bone("mixamorig_Head")
	assert_gte(head, 0)
	var point := body.skeleton.to_global(body.skeleton.get_bone_global_pose(head).origin)
	assert_almost_eq(BattleEmission.origin(d, "alma"), stage.to_local(point), Vector3.ONE * 0.001)
	var plan := d.plan_of({"uid": "kame", "technique": "frapper_fronde"})
	assert_eq(plan.son_lancer, "elan", "le lancer de pierre n'utilise pas le son de l'arc")
