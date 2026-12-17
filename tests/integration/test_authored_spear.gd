extends GutTest
## Livraison Blender : pistes originales, prise réelle, récupération et replis du pilote.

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


func _usage(id: String) -> String:
	return BattleMotions.usage(id, "lance", BattleMotions.gesture(id, "lance", "melee"))


func _rotation(anim: Animation, bone: String, t: float) -> Quaternion:
	for track in anim.get_track_count():
		if anim.track_get_type(track) == Animation.TYPE_ROTATION_3D \
				and str(anim.track_get_path(track).get_concatenated_subnames()) == bone:
			return anim.rotation_track_interpolate(track, t)
	return Quaternion.IDENTITY


func test_original_tracks_survive_without_the_procedural_arm_recipe() -> void:
	var stage := _stage()
	var model := AuthoredCombat3D.body(stage.figure("kame"))
	var source := (load("res://assets/personnages/kame/kame_lance.glb") as PackedScene).instantiate()
	autofree(source)
	var player := source.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	for id in ["frapper_lance", "percee", "balayage"]:
		var usage := _usage(id)
		var spec := AuthoredCombatClips.entry(usage, model.player)
		var name := CombatMotionLibrary.prepare(usage, model.player, model.skeleton)
		assert_true(name.begins_with("combat_originaux/"))
		var original := player.get_animation(str(spec.clip))
		var copied := model.player.get_animation(name)
		assert_almost_eq(copied.length, original.length, 0.0001)
		assert_eq(copied.loop_mode, Animation.LOOP_NONE)
		assert_eq(model.combat_impact(usage), float(spec.contact_s))
		for bone in ["RightArm", "LeftForeArm", "RightHand", "Hips", "LeftFoot"]:
			for t in [0.0, 0.3, float(spec.contact_s), original.length]:
				var a := _rotation(original, "mixamorig_" + bone, t)
				var b := _rotation(copied, "mixamorig_" + bone, t)
				assert_lt(a.angle_to(b), 0.001, id + " : piste originale " + bone)


func _grip_points(id: String) -> Dictionary:
	var manifest: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
		"res://art/animation/kame_lance/manifeste.json"))
	var grips: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
		"res://tools/animation/kame_lance/prises.json"))
	var spec: Dictionary = AuthoredCombatClips.data().figures.kame.techniques[id]
	var grip: Dictionary = grips[str(manifest.actions[spec.clip].prise)]
	var at: Array = grip.centre
	var right := Vector3(float(at[0]), float(at[1]), float(at[2]))
	return {"RightHand": right, "LeftHand": Vector3(-right.x, right.y, right.z)}


func test_both_grips_stay_on_the_real_equipped_shaft() -> void:
	var stage := _stage()
	var f := stage.figure("kame")
	var model := AuthoredCombat3D.body(f)
	model.tree.active = false
	if model.life != null:
		model.life.active = false  # lecture manuelle : même absence de souffle que pendant le clip
	for id in ["frapper_lance", "percee", "balayage"]:
		var usage := _usage(id)
		BattleEquipment.update(f, usage)
		var clip := CombatMotionLibrary.prepare(usage, model.player, model.skeleton)
		var mesh := f.find_child("Arme_lance", true, false) as MeshInstance3D
		for frame in range(0, ceili(model.player.get_animation(clip).length * 60.0) + 1):
			var t := minf(frame / 60.0, model.player.get_animation(clip).length)
			model.player.play(clip)
			model.player.seek(t, true)
			model.player.pause()
			await wait_process_frames(1)
			var points := _grip_points(id)
			for bone: String in points:
				var hand := model.skeleton.global_transform * model.skeleton.get_bone_global_pose(
					model.skeleton.find_bone("mixamorig_" + bone))
				var grip: Vector3 = hand * (points[bone] as Vector3)
				var axis := mesh.global_basis.y.normalized()
				var delta := grip - mesh.global_position
				assert_lt((delta - axis * delta.dot(axis)).length(), 0.005, id + " : " + bone + " t=" + str(t))



func test_real_actions_keep_the_root_fixed_during_the_clip_and_wait_for_recovery() -> void:
	var stage := _stage()
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var d := BattleDirector.new(stage, battle)
	d.cam.reduced_motion = true
	var home := stage.figure("kame").position
	for id in ["frapper_lance", "percee", "balayage"]:
		var announced: Array[Vector3] = []
		var on_ahead := func(_a: String, _targets: Array, _s: float) -> void:
			announced.append(stage.figure("kame").position)
		var on_hit := func(_a: String, _targets: Array, _k: int, _at: int) -> void:
			assert_eq(stage.figure("kame").position, announced[0], "pas de translation pendant " + id)
			var feet := stage.figure("kame").find_child("AppuisCombat", true, false) as BattleFootwork
			assert_false(feet.active, "les appuis Blender ne sont pas remplacés")
			var model := AuthoredCombat3D.body(stage.figure("kame"))
			if model.life != null:
				assert_eq(model.life.external, 0.0, "pas de pose de repos par-dessus la frappe")
		d.impact_ahead.connect(on_ahead)
		d.impact_reached.connect(on_hit)
		await d._action(d.plan_of({"uid": "kame", "technique": id}), "kame",
			["garde_essomba#1"] as Array[String], func() -> void: pass)
		d.impact_ahead.disconnect(on_ahead)
		d.impact_reached.disconnect(on_hit)
		assert_false(stage.figure("kame").has_meta("fin_geste_original"))
		assert_almost_eq(stage.figure("kame").position, home, Vector3.ONE * 0.01)


func test_other_targets_and_the_adult_keep_the_existing_motion_path() -> void:
	var stage := _stage()
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var d := BattleDirector.new(stage, battle)
	stage.figure("garde_essomba#1").set_meta("taille", 0.7)
	AuthoredCombat3D.context(d, "kame", ["garde_essomba#1"] as Array[String])
	var model := AuthoredCombat3D.body(stage.figure("kame"))
	assert_false(AuthoredCombatClips.supports(_usage("frapper_lance"), model.player))
	assert_true(CombatMotionLibrary.prepare(_usage("frapper_lance"), model.player,
		model.skeleton).begins_with("combat/"))
	HeroNames.flags = {"chapitre1.fini": true}
	var grown := _stage()
	var adult := AuthoredCombat3D.body(grown.figure("kame"))
	assert_eq(str(adult.player.get_meta("figure_originale")), "kame_adulte")
	assert_false(AuthoredCombatClips.supports(_usage("frapper_lance"), adult.player))


func test_a_legacy_defense_restores_its_own_grip_and_guard() -> void:
	var stage := _stage()
	var f := stage.figure("kame")
	stage.play_clip("kame", _usage("percee"))
	assert_true(bool(f.get_meta("prise_originale")))
	stage.play_clip("kame", "parade")
	assert_false(bool(f.get_meta("prise_originale")))
	var mesh := f.find_child("Arme_lance", true, false) as MeshInstance3D
	assert_almost_eq(mesh.rotation_degrees, Vector3(0, 0, -90), Vector3.ONE * 0.001)


func test_a_fallen_attacker_is_not_replaced_by_a_return_guard() -> void:
	var stage := _stage()
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var d := BattleDirector.new(stage, battle)
	d.impact_gate = func(_actor: String, _targets: Array) -> void:
		battle.find("kame").hp = 0
		stage.play_fall("kame")
	await d._action(d.plan_of({"uid": "kame", "technique": "percee"}), "kame",
		["garde_essomba#1"] as Array[String], func() -> void: pass)
	var model := AuthoredCombat3D.body(stage.figure("kame"))
	var node := (model.tree.tree_root as AnimationNodeBlendTree).get_node("combat_clip")
	assert_true(str(node.animation).ends_with("/chute"))


func test_each_technique_equips_its_grip_and_guard_then_defense_restores_the_legacy_grip() -> void:
	var stage := _stage()
	var f := stage.figure("kame")
	var model := AuthoredCombat3D.body(f)
	var manifest: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
		"res://art/animation/kame_lance/manifeste.json"))
	for id: String in ["frapper_lance", "percee", "balayage", "frapper_lance"]:
		var usage := _usage(id)
		BattleEquipment.update(f, usage)
		var own := AuthoredCombatClips.entry(usage, model.player)
		var expected: Dictionary = manifest.lance.prises[manifest.actions[own.clip].prise]
		var mesh := f.find_child("Arme_lance", true, false) as MeshInstance3D
		assert_almost_eq(mesh.position, Vector3(float(expected.position[0]),
			float(expected.position[1]), float(expected.position[2])), Vector3.ONE * 0.0001)
		assert_almost_eq(mesh.rotation_degrees, Vector3(float(expected.rotation_deg[0]),
			float(expected.rotation_deg[1]), float(expected.rotation_deg[2])), Vector3.ONE * 0.001)
		var idle := (model.tree.tree_root as AnimationNodeBlendTree).get_node("idle") as AnimationNodeAnimation
		assert_true(str(idle.animation).ends_with("/" + str(own.clip) + "_garde"))
	stage.play_clip("kame", "parade")
	var mesh := f.find_child("Arme_lance", true, false) as MeshInstance3D
	assert_almost_eq(mesh.rotation_degrees, Vector3(0, 0, -90), Vector3.ONE * 0.001)
	assert_false(bool(f.get_meta("prise_originale")))


func test_real_spear_tip_reaches_the_target_after_the_measured_approach() -> void:
	var stage := _stage()
	var d := BattleDirector.new(stage, Battle.create(BattleCatalog.shared(), "essai_gardes", 17))
	var f := stage.figure("kame")
	var home := f.position
	var model := AuthoredCombat3D.body(f)
	model.tree.active = false
	if model.life != null:
		model.life.active = false
	var target := stage.figure("garde_essomba#1").position
	for id: String in ["frapper_lance", "percee", "balayage"]:
		f.position = home
		var direction := (target - home).normalized()
		f.rotation.y = atan2(-direction.x, -direction.z)
		d._motion_id = id
		var gesture := BattleMotions.gesture(id, "lance", "melee")
		var space := AuthoredCombat3D.space(d, "kame", gesture, {})
		f.position = BattleMotionTravel.destination(d, "kame", "garde_essomba#1", space)
		BattleEquipment.update(f, _usage(id))
		var own := AuthoredCombatClips.entry(_usage(id), model.player)
		var clip := CombatMotionLibrary.prepare(_usage(id), model.player, model.skeleton)
		model.player.play(clip)
		model.player.seek(float(own.contact_s), true)
		model.player.pause()
		await wait_process_frames(1)
		var mesh := f.find_child("Arme_lance", true, false) as MeshInstance3D
		var tip := mesh.to_global(Vector3(0, mesh.get_aabb().end.y, 0))
		assert_lt(Vector2(tip.x - target.x, tip.z - target.z).length(), 0.13,
			id + " : la pointe arrive au torse, pas dans le vide")
		assert_between(tip.y - target.y, 0.5, 1.4)
