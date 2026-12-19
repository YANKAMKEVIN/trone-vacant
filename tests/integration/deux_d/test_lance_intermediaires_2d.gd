extends GutTest
## Voir de vrais dessins intermédiaires, même à ×2/30 Hz, sans déplacer le pied porteur.
var _cap: int
var _flags: Dictionary

func before_each() -> void:
	_cap = Engine.max_fps
	Engine.max_fps = 30
	_flags = HeroNames.flags.duplicate(true)
	HeroNames.flags = {}

func after_each() -> void:
	Engine.max_fps = _cap
	HeroNames.flags = _flags

func _stage() -> BattleStage2D:
	var stage := BattleStage2D.new()
	add_child_autofree(stage)
	stage.frame_for(MapLayout2D.load_place("cour_armes").data.fond_combat)
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	battle.fighters.assign([battle.find("kame"), battle.find("garde_essomba#1")])
	stage.build(battle)
	return stage

func test_all_six_drawings_are_visible_in_actual_actions_at_both_speeds() -> void:
	var stage := _stage()
	var body := SpearDuel2D.sprite(stage, "kame")
	var home := stage.figure("kame").transform
	for rate in [1.0, 2.0]:
		stage.speed = rate
		var d := BattleDirector.new(stage, Battle.create(BattleCatalog.shared(), "essai_gardes", 17))
		d.cam.reduced_motion = true
		for id in ["frapper_lance", "percee", "balayage"]:
			var seen: Array[String] = []
			var done := [false]
			_drive(d, id, done)
			while not done[0]:
				await get_tree().process_frame
				var pose := str(body.get_meta("pose_peinte", ""))
				if seen.is_empty() or seen[-1] != pose:
					seen.append(pose)
				assert_eq(stage.figure("kame").transform, home, "aucune glisse")
			var spec: Dictionary = SpearReference2D.data().techniques[id]
			assert_has(seen, str(spec.transition_aller.pose), "extension visible à ×" + str(rate))
			assert_has(seen, str(spec.transition_retour.pose), "retrait visible à ×" + str(rate))
			assert_lt(seen.find(str(spec.transition_aller.pose)), seen.find(str(spec.frappe)))
			assert_gt(seen.find(str(spec.transition_retour.pose)), seen.find(str(spec.frappe)))
			assert_eq(str(body.get_meta("pose_peinte")), "garde", "retour entièrement attendu")

func _drive(d: BattleDirector, id: String, done: Array) -> void:
	await d._action(d.plan_of({"uid": "kame", "technique": id}), "kame",
		["garde_essomba#1"] as Array[String], func() -> void: pass)
	done[0] = true

func test_intermediate_atlases_keep_their_support_shadow_and_name_in_both_directions() -> void:
	var stage := _stage()
	var body := SpearDuel2D.sprite(stage, "kame")
	var shade := stage.figure("kame").get_node("OmbrePortee") as Sprite3D
	var sheet := CombatPoses2D.sheet("kame", "lance")
	var top := Painted2D.top_height(body)
	for row in ["droite", "gauche"]:
		CombatPoses2D.wear(body, sheet, row)
		for extra: Dictionary in sheet.poses_intermediaires:
			for pose: String in extra.gestes:
				CombatPoses2D.show(body, pose)
				assert_eq(body.texture.resource_path, str(extra.planche))
				var size := body.texture.get_size() / Vector2(body.hframes, body.vframes)
				var foot := SpearReference2D.point(body, "appui", pose)
				assert_almost_eq(foot.x - size.x * 0.5 + body.offset.x, 0.0, 0.001)
				assert_almost_eq(size.y * 0.5 - foot.y + body.offset.y, 0.0, 0.001)
				assert_eq(shade.offset, body.offset)
				assert_eq(shade.texture, body.texture)
				assert_eq(shade.frame, body.frame)
				assert_eq(shade.hframes, body.hframes)
				assert_almost_eq(Painted2D.top_height(body), top, 0.001)

func test_a_hit_during_extension_cancels_the_recovery_drawing() -> void:
	var stage := _stage()
	var body := SpearDuel2D.sprite(stage, "kame")
	stage.play_clip("kame", BattleMotions.usage("percee", "lance", "estoc"))
	for frame in 30:
		await get_tree().process_frame
		if str(body.get_meta("pose_peinte")) == "percee_extension":
			break
	assert_eq(str(body.get_meta("pose_peinte")), "percee_extension")
	stage.play_hit("kame", true)
	PaintedLanceMotion2D.contact(body, 1.0)
	stage.play_fall("kame")
	await wait_seconds(0.8)
	assert_eq(str(body.get_meta("pose_peinte")), "reception_absorbe", "aucune ancienne image après la chute")
