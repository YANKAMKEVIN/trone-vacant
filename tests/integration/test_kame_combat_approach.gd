extends GutTest
## L'avance doit conserver la prise de combat, pas rejouer la locomotion d'exploration.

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


func _approach(d: BattleDirector, done: Array[bool]) -> void:
	await BattleApproach.close(d, "kame", "garde_essomba#1", "estoc")
	done[0] = true


func test_real_approach_keeps_both_hands_on_the_weapon_for_all_three_actions() -> void:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	battle.fighters.assign([battle.find("kame"), battle.find("garde_essomba#1")])
	var stage := BattleStage.new()
	stage.speed = 2.0
	add_child_autofree(stage)
	stage.build(battle)
	var d := BattleDirector.new(stage, battle)
	var actor := stage.figure("kame")
	var model := AuthoredCombat3D.body(actor)
	var helper := load("res://tests/integration/test_authored_spear.gd").new() as GutTest
	autofree(helper)
	for id: String in ["frapper_lance", "percee", "balayage"]:
		actor.position = stage.home_of("kame").origin
		d._motion_id = id
		var usage := BattleMotions.usage(id, "lance", "estoc")
		BattleEquipment.update(actor, usage)
		var done: Array[bool] = [false]
		var measure: Array = [false, 0.0, 0]
		var points: Dictionary = helper.call("_grip_points", id)
		# Les modificateurs ne sont visibles sur les os que pendant skeleton_updated.
		var read_pose := func() -> void:
			if not bool(measure[0]):
				return
			var mesh := actor.find_child("Arme_lance", true, false) as MeshInstance3D
			for bone: String in points:
				var hand := model.skeleton.global_transform * model.skeleton.get_bone_global_pose(
					model.skeleton.find_bone("mixamorig_" + bone))
				var offset: Vector3 = hand * (points[bone] as Vector3) - mesh.global_position
				var axis := mesh.global_basis.y.normalized()
				measure[1] = maxf(float(measure[1]), (offset - axis * offset.dot(axis)).length())
			measure[2] = int(measure[2]) + 1
		model.skeleton.skeleton_updated.connect(read_pose)
		_approach(d, done)
		var locomotion := 0.0
		for i in 300:
			await wait_physics_frames(1)
			if done[0]:
				break
			if i < 2:
				continue  # raccord initial de la garde, pas une mesure de la pose précédente
			measure[0] = true
			locomotion = maxf(locomotion, float(model.tree.get("parameters/move/blend_amount")))
		model.skeleton.skeleton_updated.disconnect(read_pose)
		assert_true(done[0], "l'approche se termine")
		assert_gt(int(measure[2]), 0, "mesure sur un vrai trajet")
		assert_lt(float(measure[1]), 0.005, id + " : deux mains à moins de 5 mm du manche pendant l'avance")
		assert_eq(locomotion, 0.0,
			"pas de marche/course d'exploration pendant le combat")
		print("PRISE AVANCE ", id, " erreur_m=", measure[1])


func test_guarded_steps_keep_the_leading_foot_ahead_in_both_directions() -> void:
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(Battle.create(BattleCatalog.shared(), "essai_gardes", 17))
	await wait_process_frames(6)
	var figure := stage.figure("kame")
	var feet := BattleFootwork.of(figure)
	for direction: float in [1.0, -1.0]:
		var from := figure.position
		var delta := Vector3.RIGHT * direction * 0.9
		feet.begin_guarded(delta, float(figure.get_meta("taille")))
		var start: Array[Vector3] = [feet.target(0), feet.target(1)]
		var lead := 0 if start[0].dot(delta) >= start[1].dot(delta) else 1
		var previous := Vector3.INF
		var step := -1
		var slip := 0.0
		var error := 0.0
		var crossing := false
		for sample in 61:
			var k := float(sample) / 60.0
			figure.position = from + delta * k
			feet.progress = k
			await wait_process_frames(2)
			for side in 2:
				error = maxf(error, feet.last_feet[side].distance_to(feet.target(side)))
			crossing = crossing or (feet.target(lead) - feet.target(1 - lead)).dot(delta) < -0.001
			if step == feet.step_index:
				slip = maxf(slip, feet.last_feet[feet.support].distance_to(previous))
			previous = feet.last_feet[feet.support]
			step = feet.step_index
		assert_false(crossing, "pas de croisement de jambes en avançant ou en reculant")
		assert_lt(slip, 0.012, "le pied porteur reste posé")
		assert_lt(error, 0.025, "les pieds réels atteignent les appuis, pas seulement les cibles IK")
		for side in 2:
			assert_almost_eq(feet.target(side), start[side] + delta, Vector3.ONE * 0.001)
		feet.release(8.0)
		await feet.wait_idle()


func test_a_target_already_in_reach_does_not_trigger_a_trip() -> void:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(battle)
	var d := BattleDirector.new(stage, battle)
	d._motion_id = "frapper_lance"
	var figure := stage.figure("kame")
	figure.position = stage.figure("garde_essomba#1").position - Vector3.RIGHT * 1.0
	var at := figure.position
	await BattleApproach.close(d, "kame", "garde_essomba#1", "estoc")
	assert_eq(figure.position, at, "pas de marche ajoutée quand la pointe atteint déjà la cible")
