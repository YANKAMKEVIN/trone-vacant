extends GutTest
## Deux actions sur le même corps : le retour précédent ne doit pas fausser la nouvelle prise.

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


func _next_approach(d: BattleDirector, done: Array[bool]) -> void:
	var plan := d.plan_of({"uid": "kame", "technique": "percee"})
	BattleMotionWarm.action(d, plan, "kame", "", ["garde_essomba#1"] as Array[String])
	await BattleApproach.warmed(d.stage)
	d._motion_id = "percee"
	await BattleApproach.close(d, "kame", "garde_essomba#1", "estoc")
	done[0] = true


func test_a_new_technique_keeps_both_hands_even_if_the_previous_return_is_still_active() -> void:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(battle)
	var director := BattleDirector.new(stage, battle)
	await director._action(director.plan_of({"uid": "kame", "technique": "frapper_lance"}),
		"kame", ["garde_essomba#1"] as Array[String], func() -> void: pass)
	var actor := stage.figure("kame")
	var model := AuthoredCombat3D.body(actor)
	# Reproduire aussi l'ancien retour OneShot, encore possible via play_clip ou une reprise.
	# Le chemin normal de Frapper utilise maintenant sa boucle continue, sans ce OneShot.
	model.play_combat(BattleMotions.usage("frapper_lance", "lance", "estoc") + ":retour")
	await wait_process_frames(1)
	assert_true(bool(model.tree.get("parameters/combat/active")), "vrai raccord pendant la fin de garde")
	var helper := load("res://tests/integration/test_authored_spear.gd").new() as GutTest
	autofree(helper)
	var points: Dictionary = helper.call("_grip_points", "percee")
	var measure: Array = [0.0, 0]
	var read_pose := func() -> void:
		var mesh := actor.find_child("Arme_lance", true, false) as MeshInstance3D
		for bone: String in points:
			var hand := model.skeleton.global_transform * model.skeleton.get_bone_global_pose(
				model.skeleton.find_bone("mixamorig_" + bone))
			var offset: Vector3 = hand * (points[bone] as Vector3) - mesh.global_position
			var axis := mesh.global_basis.y.normalized()
			measure[0] = maxf(float(measure[0]), (offset - axis * offset.dot(axis)).length())
			measure[1] = int(measure[1]) + 1
	model.skeleton.skeleton_updated.connect(read_pose)
	var done: Array[bool] = [false]
	_next_approach(director, done)
	for frame in 600:
		await wait_process_frames(1)
		if done[0]:
			break
	model.skeleton.skeleton_updated.disconnect(read_pose)
	assert_true(done[0])
	assert_gt(int(measure[1]), 0)
	assert_lt(float(measure[0]), 0.005, "nouvelle prise correcte dès la première pose évaluée")
	print("PRISE RACCORD erreur_m=", measure[0])
