extends GutTest
## Absorption au sol, trois étapes visibles et interruptions sans retour parasite.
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

func test_three_phases_return_to_guard_without_moving_or_tinting_the_body() -> void:
	var stage := _stage()
	await BattleApproach.warmed(stage)
	var body := SpearDuel2D.sprite(stage, "kame")
	var home := stage.figure("kame").transform
	var color := body.modulate
	for speed in [1.0, 2.0]:
		stage.speed = speed
		stage.play_hit("kame", true, "garde_essomba#1")
		var seen: Array[String] = [str(body.get_meta("pose_peinte"))]
		for i in 30:
			await get_tree().process_frame
			var pose := str(body.get_meta("pose_peinte"))
			if seen[-1] != pose:
				seen.append(pose)
			assert_eq(stage.figure("kame").transform, home)
			assert_eq(body.modulate, color)
			if pose == "garde":
				break
		assert_eq(seen, ["reception_absorbe", "reception_reprise", "reception_rassemble", "garde"])

func test_both_real_guard_attacks_start_absorption_at_each_contact() -> void:
	var stage := _stage()
	var body := SpearDuel2D.sprite(stage, "kame")
	var home := stage.figure("kame").transform
	for speed in [1.0, 2.0]:
		stage.speed = speed
		for technique in ["frapper_garde", "taillade"]:
			var d := BattleDirector.new(stage, Battle.create(BattleCatalog.shared(), "essai_gardes", 17))
			d.cam.reduced_motion = true
			d.partition = PartitionPlay.new(d, technique)
			var seen: Array[String] = []
			d.impact_gate = func(actor: String, _targets: Array) -> void:
				stage.play_hit("kame", false, actor)
				seen.append(str(body.get_meta("pose_peinte")))
				assert_eq(stage.figure("kame").transform, home)
			await d._action(d.plan_of({"uid": "garde_essomba#1", "technique": technique}),
				"garde_essomba#1", ["kame"] as Array[String], func() -> void: pass)
			d.partition = null
			d.impact_gate = Callable()
			assert_eq(seen, ["reception_absorbe", "reception_absorbe"] if technique == "taillade" else ["reception_absorbe"])
			assert_eq(str(body.get_meta("pose_peinte")), "garde", "récupération achevée avant le prochain tour")

func test_parry_and_new_attack_cancel_pending_reception_frames() -> void:
	var stage := _stage()
	await BattleApproach.warmed(stage)
	var body := SpearDuel2D.sprite(stage, "kame")
	stage.play_hit("kame", false)
	stage.play_clip("kame", "parade")
	await wait_seconds(0.2)
	assert_eq(str(body.get_meta("pose_peinte")), "parade")
	stage.play_hit("kame", false)
	stage.play_clip("kame", BattleMotions.usage("frapper_lance", "lance", "melee"))
	await wait_seconds(0.48)
	assert_false(str(body.get_meta("pose_peinte")).begins_with("reception_"))
	assert_ne(str(body.get_meta("pose_peinte")), "garde")

func test_second_hit_invalidates_the_first_recovery_timer() -> void:
	var stage := _stage()
	await BattleApproach.warmed(stage)
	var body := SpearDuel2D.sprite(stage, "kame")
	stage.play_hit("kame", false)
	await wait_seconds(0.18)
	stage.play_hit("kame", true)
	await wait_seconds(0.15)
	assert_true(str(body.get_meta("pose_peinte")).begins_with("reception_"))
	await wait_seconds(0.3)
	assert_eq(str(body.get_meta("pose_peinte")), "garde")

func test_fatal_hit_cannot_return_to_guard_and_rise_allows_new_hits() -> void:
	var stage := _stage()
	var body := SpearDuel2D.sprite(stage, "kame")
	stage.play_hit("kame", true)
	stage.play_fall("kame")
	await wait_seconds(0.8)
	assert_eq(str(body.get_meta("pose_peinte")), "reception_absorbe")
	assert_true(bool(body.get_meta("pose_terminale")))
	assert_almost_eq(body.modulate.a, 0.0, 0.001)
	stage.play_rise("kame")
	stage.play_hit("kame", false)
	assert_eq(str(body.get_meta("pose_peinte")), "reception_absorbe")
	assert_false(bool(body.get_meta("pose_terminale")))

func test_both_sandals_shadow_and_label_stay_anchored_in_both_orientations() -> void:
	var stage := _stage()
	var body := SpearDuel2D.sprite(stage, "kame")
	var shade := stage.figure("kame").get_node("OmbrePortee") as Sprite3D
	var height := Painted2D.top_height(body)
	for row in ["droite", "gauche"]:
		CombatPoses2D.wear(body, CombatPoses2D.sheet("kame", "lance"), row)
		for pose in ["reception_absorbe", "reception_reprise", "reception_rassemble"]:
			CombatPoses2D.show(body, pose)
			var size := body.texture.get_size() / Vector2(body.hframes, body.vframes)
			var foot := SpearReference2D.point(body, "appui", pose)
			assert_almost_eq(foot.x - size.x / 2.0 + body.offset.x, 0.0, 0.001)
			assert_almost_eq(size.y / 2.0 - foot.y + body.offset.y, 0.0, 0.001)
			var front: Array = SpearReference2D.data().reception_kame.pieds[pose].avant
			assert_lte(absf(foot.y - float(front[1])), 7.0)
			assert_eq(shade.offset, body.offset)
			assert_eq(shade.frame, body.frame)
			assert_almost_eq(Painted2D.top_height(body), height, 0.001)

func test_other_weapons_keep_their_own_reception() -> void:
	var stage := _stage()
	stage.play_clip("kame", "frappe_torche")
	var body := SpearDuel2D.sprite(stage, "kame")
	assert_false(PaintedKameReception2D.applies(body))
	assert_false(PaintedKameReception2D.play(body, 1.0))
