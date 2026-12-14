extends GutTest
## Géométrie portée, appuis et rythme sur les véritables modèles ; pas un compte de recettes.


func test_casts_keep_the_legs_and_body_scale_stable() -> void:
	var body := CharacterModel.create("alma")
	add_child_autofree(body)
	var usage := BattleMotions.usage("foudre", "baton", "incantation")
	var name := CombatMotionLibrary.prepare(usage, body.player, body.skeleton)
	var clip := body.player.get_animation(name)
	for track in clip.get_track_count():
		var bone := String(clip.track_get_path(track))
		if bone.ends_with("LeftLeg") and clip.track_get_type(track) == Animation.TYPE_ROTATION_3D:
			assert_lt(clip.rotation_track_interpolate(track, 0.1).angle_to(
				clip.rotation_track_interpolate(track, 0.9)), 0.001)
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var stage := BattleStage.new()
	stage.speed = 8.0
	add_child_autofree(stage)
	stage.build(battle)
	var d := BattleDirector.new(stage, battle)
	d._motion_id = "soin"
	var f := stage.figure("alma")
	var at := f.position
	d._gesture("alma", "soi", "kame", 0.35)
	await d._wait(0.15)
	assert_eq(f.scale, Vector3.ONE, "la préparation du sort ne gonfle pas le corps")
	assert_eq(f.position, at)
	d._gesture("alma", "incantation", "kame")
	await d._wait_contact("alma")
	assert_eq(f.position, at, "pas de lévitation générique")
	assert_eq(f.scale, Vector3.ONE, "le corps ne grossit pas pour soigner")


func test_rhythm_accelerates_without_moving_the_contact_or_reversing_time() -> void:
	for id: String in BattleMotions.data().profils:
		var spec: Dictionary = BattleMotions.data().profils[id]
		var impact := float(spec.impact)
		var end := impact + 0.6
		var last := -1.0
		for frame in 121:
			var t := end * float(frame) / 120
			var at := CombatMotionTiming.source_time(t, impact, end, spec.rythme)
			assert_gte(at + 0.00001, last, id)
			last = at
		assert_almost_eq(CombatMotionTiming.source_time(impact, impact, end, spec.rythme),
			impact, 0.00001, id + " : contact inchangé")
	assert_eq(BattleMotions.recipe(BattleMotions.usage("tir_arbalete", "", "tir")).profil,
		"arbalete")
	assert_eq(BattleMotions.recipe(BattleMotions.usage("harpon", "", "tir")).trajet, "harpon")


func test_following_strokes_start_where_the_previous_stroke_ended() -> void:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var stage := BattleStage.new()
	stage.speed = 8.0
	add_child_autofree(stage)
	stage.build(battle)
	var d := BattleDirector.new(stage, battle)
	d._motion_id = "danse_des_lames"
	battle.find("kame").weapon = "sabre"
	d._gesture("kame", "melee", "garde_essomba#1")
	await d._wait_contact("kame")
	var f := stage.figure("kame")
	var contact := f.position
	d._motion_beat = 1
	d._gesture("kame", "melee", "garde_essomba#1")
	assert_eq(f.position, contact, "aucun retour instantané à la place initiale entre les coups")
	await d._wait_contact("kame")
	var space: Dictionary = BattleMotions.recipe(BattleMotions.usage(
		"danse_des_lames", "sabre", "melee", 1)).espace
	assert_almost_eq(f.position.distance_to(stage.figure("garde_essomba#1").position),
		float(space.portee) * d._height("kame") / 1.7, 0.01)


func test_archery_places_the_bow_hand_on_the_authored_target() -> void:
	var body := CharacterModel.create("chasseur_archer")
	add_child_autofree(body)
	var usage := BattleMotions.usage("tir_arc", "arc", "tir")
	var name := CombatMotionLibrary.prepare(usage, body.player, body.skeleton)
	var pose := CombatArmPose.sample(body.player.get_animation(name), body.skeleton,
		BattleMotions.impact(usage))
	var hand := body.skeleton.find_bone("mixamorig_LeftHand")
	var target := Vector3(0.12, 1.30, 0.54) * CombatClips.hips_height(body.skeleton) / 0.95
	assert_lt(pose[hand].origin.distance_to(target), 0.04,
		"la main tient l'arc devant le corps, pas à la hanche")
	assert_gt(pose[hand].basis.x.normalized().dot(Vector3.UP), 0.98,
		"l'arc est vertical au lâcher")


func test_dual_daggers_alternate_the_actual_arm_tracks() -> void:
	var body := CharacterModel.create("awa")
	add_child_autofree(body)
	var a := BattleMotions.usage("frapper_dagues", "dagues", "melee", 0)
	var b := BattleMotions.usage("frapper_dagues", "dagues", "melee", 1)
	var first := body.player.get_animation(CombatMotionLibrary.prepare(a, body.player, body.skeleton))
	var second := body.player.get_animation(CombatMotionLibrary.prepare(b, body.player, body.skeleton))
	var left := -1
	var right := -1
	for i in first.get_track_count():
		var path := String(first.track_get_path(i))
		if path.ends_with("LeftArm"):
			left = i
		if path.ends_with("RightArm"):
			right = i
	var t := BattleMotions.impact(a)
	var q := first.rotation_track_interpolate(right, t)
	var mirrored := second.rotation_track_interpolate(left, t)
	assert_lt(mirrored.angle_to(Quaternion(q.x, -q.y, -q.z, q.w)), 0.001)
	assert_gt(mirrored.angle_to(first.rotation_track_interpolate(left, t)), 0.05)


class WarmStage extends BattleStage:
	var cold_plays: int = 0

	func play_clip(uid: String, usage: String) -> float:
		if BattleMotions.is_motion(usage):
			for child in figure(uid).get_children():
				if child is KameModel or child is CharacterModel:
					var player: AnimationPlayer = child.player
					if not player.has_animation("combat/" + BattleMotions.clip_name(usage)):
						cold_plays += 1
		return super.play_clip(uid, usage)


func test_duo_clips_are_ready_before_the_choreography_clock_starts() -> void:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var stage := WarmStage.new()
	stage.speed = 2.0
	add_child_autofree(stage)
	stage.build(battle)
	var d := BattleDirector.new(stage, battle)
	var plan := d.plan_of({"uid": "kame", "technique": "lance_d_orage"})
	await d._cinematic(plan, "kame", "alma", ["garde_essomba#1"] as Array[String],
		func() -> void: pass)
	assert_eq(stage.cold_plays, 0, "aucune génération synchrone après le départ de l'horloge")


func test_training_post_flexes_without_leaving_its_base() -> void:
	var catalog := BattleCatalog.shared()
	var battle := Battle.create(catalog, "essai_gardes", 17)
	var post := Combatant.from_profile("poteau", catalog.fighters.poteau, Combatant.ENEMY, 0)
	battle.fighters.append(post)
	var stage := BattleStage.new()
	stage.speed = 8.0
	add_child_autofree(stage)
	stage.build(battle)
	var d := BattleDirector.new(stage, battle)
	d._motion_id = "retour_du_poteau"
	var f := stage.figure("poteau")
	var base := f.position
	d._gesture("poteau", "melee", "kame")
	await d._wait_contact("poteau")
	assert_eq(f.position, base)
	assert_gt(absf(f.rotation.x), 0.05, "le poteau revient sur son appui")
