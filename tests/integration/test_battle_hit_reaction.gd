extends GutTest
## Vrais corps : direction du buste, clip préservé, racine fixe et fin propre des impacts.

var _flags: Dictionary
var _cap: int


func before_each() -> void:
	_flags = HeroNames.flags.duplicate(true)
	_cap = Engine.max_fps
	Engine.max_fps = 60


func after_each() -> void:
	HeroNames.flags = _flags
	Engine.max_fps = _cap


func _stage(adult: bool = false) -> BattleStage:
	HeroNames.flags = {"chapitre1.fini": adult, "chapitre3.fini": adult}
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(Battle.create(BattleCatalog.shared(), "essai_gardes", 17))
	return stage


func test_humans_react_away_from_each_source_without_moving_their_root() -> void:
	for adult in [false, true]:
		var stage := _stage(adult)
		stage.rotation.y = 0.65
		stage.position = Vector3(2, 0.3, -1)
		var figure := stage.figure("kame")
		var reaction := BattleHitReaction.of(figure)
		var body := AuthoredCombat3D.body(figure)
		if body != null:
			# Mesurer le sens du choc sur une pose commune, sans le mouvement de respiration.
			# La boucle vivante est contrôlée séparément sur plusieurs cycles.
			body.tree.set("parameters/guard_rate/scale", 0.0)
		var home := figure.transform
		for direction in [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
			BattleHitReaction.stop(figure)
			await wait_process_frames(2)
			var sk := BattleEquipment.skeleton_of(figure)
			var head := sk.to_global(sk.get_bone_global_pose(reaction._head).origin)
			var left := sk.to_global(sk.get_bone_global_pose(DialoguePose.bone_of(sk, "LeftFoot")).origin)
			reaction.play(figure.global_position - direction, false, 1.0, false)
			await wait_process_frames(6)
			assert_gt(reaction.last_angle, 0.01)
			# Comparaison à l'origine de la chaîne, donc indépendante de la translation du terrain.
			assert_true(reaction.last_head.is_finite())
			assert_gt((reaction.last_head - head).dot(direction), 0.01,
				"la tête réelle absorbe le coup loin de sa source")
			var foot := sk.to_global(sk.get_bone_global_pose(DialoguePose.bone_of(sk, "LeftFoot")).origin)
			assert_lt(foot.distance_to(left), 0.015, "les jambes ne suivent pas la flexion du buste")
			assert_eq(figure.transform, home, "ni glisse ni retour à une ancienne position")
			assert_gt(reaction._goal.dot(Vector3.UP.cross(direction)), 0.0)
		stage.queue_free()
		await wait_process_frames(2)


func test_hit_preserves_the_attack_clip_and_two_handed_equipment() -> void:
	var stage := _stage()
	var figure := stage.figure("kame")
	var usage := BattleMotions.usage("frapper_lance", "lance", "estoc")
	stage.play_clip("kame", usage)
	var body := figure.get_child(0) as KameModel
	var clip: String = body.player.get_meta("mouvement_actif")
	var weapon: String = figure.get_meta("arme_combat")
	stage.play_hit("kame", true, "garde_essomba#1")
	assert_eq(String(body.player.get_meta("mouvement_actif")), clip)
	assert_eq(String(figure.get_meta("arme_combat")), weapon)
	assert_eq(String(figure.get_meta("arme_secondaire")), "")
	await wait_process_frames(3)
	assert_true(BattleHitReaction.of(figure).active)


func test_successive_hits_blend_and_fall_cancels_the_reaction() -> void:
	var stage := _stage()
	var figure := stage.figure("kame")
	var reaction := BattleHitReaction.of(figure)
	stage.play_hit("kame", false, "garde_essomba#1")
	await wait_process_frames(4)
	var previous := reaction._current
	stage.play_hit("kame", true, "garde_essomba#1")
	assert_lt(reaction._from.distance_to(previous), 0.00001)
	stage.play_fall("kame")
	assert_false(reaction.active, "la chute ne reprend pas une ancienne secousse")
	await wait_process_frames(4)
	assert_eq(reaction._current, Vector3.ZERO)
	stage.play_hit("kame", true, "garde_essomba#1")
	assert_false(reaction.active, "un contact tardif ne réactive pas un corps tombé")
	stage.play_rise("kame")
	stage.play_hit("kame", false, "garde_essomba#1")
	assert_true(reaction.active, "une relève autorise les impacts suivants")


func test_recovery_and_reduced_motion_are_bounded() -> void:
	var stage := _stage()
	var figure := stage.figure("kame")
	var reaction := BattleHitReaction.of(figure)
	stage.play_hit("kame", true, "garde_essomba#1")
	var full := reaction._goal.length()
	stage.reduced_motion = true
	stage.play_hit("kame", true, "garde_essomba#1")
	assert_lt(reaction._goal.length(), full * 0.5)
	await wait_process_frames(40)
	assert_false(reaction.active)
	assert_eq(reaction.last_angle, 0.0)


func test_active_contact_transmits_its_attacker_to_the_real_guard() -> void:
	var stage := _stage()
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var director := BattleDirector.new(stage, battle)
	director.impact_gate = func(_a: String, _targets: Array) -> void: pass
	var target := stage.figure("garde_essomba#1")
	var actor := stage.figure("kame")
	BattleContact.mark(director, "kame", ["garde_essomba#1"] as Array[String], 0)
	var reaction := BattleHitReaction.of(target)
	assert_not_null(reaction)
	assert_true(reaction.active)
	var push := ImpactResponse.away(target.global_position, actor.global_position, target.global_basis)
	assert_gt(reaction._goal.dot(Vector3.UP.cross(push)), 0.0)


func test_humanoid_impact_keeps_the_paint_and_skin_visible_instead_of_a_solid_white_body() -> void:
	var stage := _stage()
	for uid in ["kame", "garde_essomba#1"]:
		var figure := stage.figure(uid)
		stage.play_hit(uid, false, "garde_essomba#1" if uid == "kame" else "kame")
		assert_true(BattleHitReaction.of(figure).active)
		for mesh: MeshInstance3D in figure.find_children("*", "MeshInstance3D", true, false):
			assert_null(mesh.material_overlay, "le modelé reste visible pendant le recul")
