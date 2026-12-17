extends GutTest
## La vraie technique au contact choisit la réaction, sans modifier règles ni racines.
var _flags: Dictionary
var _cap: int

func before_each() -> void:
	_flags = HeroNames.flags.duplicate(true)
	HeroNames.flags = {}
	_cap = Engine.max_fps
	Engine.max_fps = 30

func after_each() -> void:
	HeroNames.flags = _flags
	Engine.max_fps = _cap

func _stage() -> BattleStage2D:
	var stage := BattleStage2D.new()
	add_child_autofree(stage)
	stage.frame_for(MapLayout2D.load_place("cour_armes").data.fond_combat)
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	battle.fighters.assign([battle.find("kame"), battle.find("garde_essomba#1")])
	stage.build(battle)
	return stage

func test_real_contacts_select_three_different_reactions_at_both_speeds() -> void:
	var stage := _stage()
	var body := SpearDuel2D.sprite(stage, "garde_essomba#1")
	var shade := stage.figure("garde_essomba#1").get_node("OmbrePortee") as Sprite3D
	var home := stage.figure("garde_essomba#1").transform
	var color := body.modulate
	for rate in [1.0, 2.0]:
		stage.speed = rate
		var d := BattleDirector.new(stage, Battle.create(BattleCatalog.shared(), "essai_gardes", 17))
		d.cam.reduced_motion = true
		var seen: Array[String] = []
		for id in ["frapper_lance", "percee", "balayage"]:
			await d._action(d.plan_of({"uid": "kame", "technique": id}), "kame",
				["garde_essomba#1"] as Array[String], func() -> void:
					stage.play_hit("garde_essomba#1", false, "kame")
					var expected := str(SpearReference2D.data().reactions_garde[id].pose)
					seen.append(str(body.get_meta("pose_peinte")))
					assert_eq(seen[-1], expected)
					assert_eq(stage.figure("garde_essomba#1").transform, home)
					assert_eq(body.modulate, color)
					assert_eq(shade.offset, body.offset)
					assert_eq(shade.frame, body.frame))
			assert_eq(str(body.get_meta("pose_peinte")), "garde", "récupération du garde finie")
		assert_eq(seen, ["impact_frapper", "impact_percee", "impact_balayage"])

func test_context_is_consumed_and_cannot_leak_to_another_hit() -> void:
	var stage := _stage()
	var body := SpearDuel2D.sprite(stage, "garde_essomba#1")
	PaintedGuardReaction2D.prepare(stage, "kame", ["garde_essomba#1"] as Array[String], "percee")
	assert_true(PaintedGuardReaction2D.play(body, "kame", 1.0))
	assert_false(PaintedGuardReaction2D.play(body, "kame", 1.0), "pas de contexte réutilisé")
	PaintedGuardReaction2D.prepare(stage, "kame", ["garde_essomba#1"] as Array[String], "percee")
	assert_false(PaintedGuardReaction2D.play(body, "alma", 1.0), "source différente")
	PaintedGuardReaction2D.prepare(stage, "kame", ["garde_essomba#1"] as Array[String], "percee")
	PaintedGuardReaction2D.prepare(stage, "kame", ["garde_essomba#1"] as Array[String], "foudre")
	assert_false(PaintedGuardReaction2D.play(body, "kame", 1.0), "autre technique garde son retour générique")

func test_parry_cancels_the_pending_reaction() -> void:
	var stage := _stage()
	var body := SpearDuel2D.sprite(stage, "garde_essomba#1")
	PaintedGuardReaction2D.prepare(stage, "kame", ["garde_essomba#1"] as Array[String], "balayage")
	stage.play_clip("garde_essomba#1", "parade")
	assert_false(PaintedGuardReaction2D.play(body, "kame", 1.0))
	assert_eq(str(body.get_meta("pose_peinte")), "parade")

func test_fatal_sweep_keeps_the_low_reaction_and_never_stands_back_up() -> void:
	var stage := _stage()
	var body := SpearDuel2D.sprite(stage, "garde_essomba#1")
	PaintedGuardReaction2D.prepare(stage, "kame", ["garde_essomba#1"] as Array[String], "balayage")
	stage.play_hit("garde_essomba#1", true, "kame")
	stage.play_fall("garde_essomba#1")
	assert_eq(str(body.get_meta("pose_peinte")), "impact_balayage")
	await wait_seconds(0.8)
	assert_eq(str(body.get_meta("pose_peinte")), "impact_balayage")
	assert_true(bool(body.get_meta("pose_terminale")))
	assert_almost_eq(body.modulate.a, 0.0, 0.001)

func test_each_painted_reaction_keeps_its_foot_shadow_and_label_in_both_directions() -> void:
	var stage := _stage()
	var body := SpearDuel2D.sprite(stage, "garde_essomba#1")
	var shade := stage.figure("garde_essomba#1").get_node("OmbrePortee") as Sprite3D
	var height := Painted2D.top_height(body)
	var sheet := CombatPoses2D.sheet("garde_essomba", "lance")
	for row in ["droite", "gauche"]:
		CombatPoses2D.wear(body, sheet, row)
		for pose in ["impact_frapper", "impact_percee", "impact_balayage"]:
			CombatPoses2D.show(body, pose)
			var size := body.texture.get_size() / Vector2(body.hframes, body.vframes)
			var foot := SpearReference2D.point(body, "appui", pose)
			assert_almost_eq(foot.x - size.x / 2.0 + body.offset.x, 0.0, 0.001)
			assert_almost_eq(size.y / 2.0 - foot.y + body.offset.y, 0.0, 0.001)
			assert_eq(shade.frame, body.frame)
			assert_eq(shade.offset, body.offset)
			assert_almost_eq(Painted2D.top_height(body), height, 0.001)
