extends GutTest
## La boucle livrée reste vivante dans le moteur, sous l'attaque puis après son retour.

var _flags: Dictionary
var _cap: int


func before_each() -> void:
	_flags = HeroNames.flags.duplicate(true)
	HeroNames.flags = {}
	_cap = Engine.max_fps
	Engine.max_fps = 60


func after_each() -> void:
	HeroNames.flags = _flags
	Engine.max_fps = _cap


func _stage() -> BattleStage:
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(Battle.create(BattleCatalog.shared(), "essai_gardes", 17))
	return stage


func _guard(id: String = "frapper_lance") -> String:
	return BattleMotions.usage(id, "lance", "estoc") + ":retour"


func test_authored_guard_keeps_its_keys_and_plays_more_than_two_loops() -> void:
	var stage := _stage()
	var figure := stage.figure("kame")
	var model := AuthoredCombat3D.body(figure)
	await wait_process_frames(3)
	var clip := BattleGuardPose.prepare(_guard(), model.player, model.skeleton)
	var anim := model.player.get_animation(clip)
	assert_true(bool(anim.get_meta("garde_vivante", false)))
	assert_almost_eq(anim.length, 3.2, 0.001)
	assert_eq(anim.loop_mode, Animation.LOOP_LINEAR)
	for track in anim.get_track_count():
		assert_eq(anim.track_get_key_count(track), 193,
			"l'import conserve les échantillons nécessaires à la prise : " + str(anim.track_get_path(track)))
	assert_false(model.model_path.contains("gardes"), "aucun remplacement du maillage du joueur")
	var bone := model.skeleton.find_bone("mixamorig_Spine2")
	var start := model.skeleton.get_bone_global_pose(bone).origin
	var home := figure.transform
	var foot_ids := [model.skeleton.find_bone("mixamorig_LeftFoot"),
		model.skeleton.find_bone("mixamorig_RightFoot")]
	var foot_starts := foot_ids.map(func(id: int) -> Vector3:
		return model.skeleton.get_bone_global_pose(id).origin)
	var foot_drift := [0.0, 0.0]
	var excursion := 0.0
	for frame in 420:
		await wait_physics_frames(1)
		excursion = maxf(excursion, start.distance_to(model.skeleton.get_bone_global_pose(bone).origin))
		for side in 2:
			foot_drift[side] = maxf(foot_drift[side], (foot_starts[side] as Vector3).distance_to(
				model.skeleton.get_bone_global_pose(foot_ids[side]).origin))
		if frame == 50:
			var before := model.skeleton.get_bone_global_pose(bone)
			model.set_battle_guard(_guard())
			model.tree.advance(0.0)
			assert_lt(before.origin.distance_to(model.skeleton.get_bone_global_pose(bone).origin), 0.00001,
				"préparer la même garde ne redémarre pas la respiration")
	assert_gt(excursion, 0.005, "mouvement encore lu après deux raccords de boucle")
	assert_eq(figure.transform, home, "la respiration ne déplace pas la racine")
	for drift: float in foot_drift:
		assert_lt(drift, 0.005, "pieds réels stables pendant les deux raccords de boucle")
	print("GARDE VIVANTE derive_pieds_m=", foot_drift)
	print("GARDE VIVANTE excursion_buste_m=", excursion)


func test_real_action_keeps_the_grip_and_returns_to_one_unaccelerated_guard() -> void:
	for speed in [1.0, 2.0]:
		await _action_grip(speed)


func _action_grip(speed: float) -> void:
	var stage := _stage()
	stage.speed = speed
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var d := BattleDirector.new(stage, battle)
	var actor := stage.figure("kame")
	var model := AuthoredCombat3D.body(actor)
	await wait_process_frames(3)
	var helper := load("res://tests/integration/test_authored_spear.gd").new() as GutTest
	autofree(helper)
	var points: Dictionary = helper.call("_grip_points", "frapper_lance")
	var measure := [0.0, 0, ""]
	var clock := Time.get_ticks_msec()
	var read := func() -> void:
		var mesh := actor.find_child("Arme_lance", true, false) as MeshInstance3D
		for hand: String in points:
			var xf := model.skeleton.global_transform * model.skeleton.get_bone_global_pose(
				model.skeleton.find_bone("mixamorig_" + hand))
			var offset: Vector3 = xf * (points[hand] as Vector3) - mesh.global_position
			var axis := mesh.global_basis.y.normalized()
			var error := (offset - axis * offset.dot(axis)).length()
			if error > measure[0]:
				measure[0] = error
				measure[2] = "%s t=%s shot=%s" % [hand, (Time.get_ticks_msec() - clock) / 1000.0,
					model.tree.get("parameters/combat/active")]
			measure[1] += 1
	model.skeleton.skeleton_updated.connect(read)
	await wait_process_frames(30)
	await d._action(d.plan_of({"uid": "kame", "technique": "frapper_lance"}),
		"kame", ["garde_essomba#1"] as Array[String], func() -> void: pass)
	await wait_process_frames(16)
	model.skeleton.skeleton_updated.disconnect(read)
	assert_gt(measure[1], 60)
	assert_lt(measure[0], 0.005, "prise conservée à l'attente, à l'attaque et au retour")
	assert_false(bool(model.tree.get("parameters/combat/active")), "pas de respiration en OneShot de retour")
	assert_true(model.living_guard(_guard()))
	assert_eq(model.tree.get("parameters/guard_rate/scale"), 1.0, "respiration à vitesse normale au retour")
	print("GARDE VIVANTE prise_sequence_m=", measure[0], " phase=", measure[2], " vitesse=", speed)


func test_the_other_grips_keep_their_own_static_guard_until_their_clips_are_delivered() -> void:
	var model := AuthoredCombat3D.body(_stage().figure("kame"))
	for id in ["percee", "balayage"]:
		var clip := BattleGuardPose.prepare(_guard(id), model.player, model.skeleton)
		assert_false(bool(model.player.get_animation(clip).get_meta("garde_vivante", false)))
