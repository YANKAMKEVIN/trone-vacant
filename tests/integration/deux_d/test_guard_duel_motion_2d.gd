extends GutTest
## Deux préparations lisibles, sans glissement ni désynchronisation des parades.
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

func test_prediction_matches_playback_and_heavy_is_slower() -> void:
	var stage := _stage()
	var timings: Array[float] = []
	for id in ["frapper_garde", "taillade"]:
		var usage := BattleMotions.usage(id, "lance", "melee")
		var predicted := stage.clip_impact("garde_essomba#1", usage)
		assert_almost_eq(stage.play_clip("garde_essomba#1", usage), predicted, 0.001)
		timings.append(predicted)
	assert_gt(timings[1], timings[0] + 0.2)

func test_two_defendable_attacks_stay_grounded_and_keep_both_heavy_beats() -> void:
	var stage := _stage()
	var body := SpearDuel2D.sprite(stage, "garde_essomba#1")
	var home := stage.figure("garde_essomba#1").transform
	for speed in [1.0, 2.0]:
		stage.speed = speed
		for id in ["frapper_garde", "taillade"]:
			var d := BattleDirector.new(stage, Battle.create(BattleCatalog.shared(), "essai_gardes", 17))
			d.cam.reduced_motion = true
			d.partition = PartitionPlay.new(d, id)
			var contacts: Array[String] = []
			var tells: Array[String] = []
			var announced := {"at": 0, "seconds": 0.0}
			d.impact_ahead.connect(func(_a: String, _targets: Array, seconds: float) -> void:
				announced.at = Time.get_ticks_usec()
				announced.seconds = seconds)
			d.impact_reached.connect(func(_a: String, _targets: Array, _beat: int, _at: int) -> void:
				contacts.append(str(body.get_meta("pose_peinte")))
				var elapsed := float(Time.get_ticks_usec() - int(announced.at)) / 1_000_000.0
				assert_almost_eq(elapsed, float(announced.seconds), 0.15, "annonce et contact synchronisés")
				assert_eq(stage.figure("garde_essomba#1").transform, home)
				var pose := str(body.get_meta("pose_peinte"))
				var hand := SpearDuel2D.point(stage, "garde_essomba#1", "main", pose).x
				var tip := SpearDuel2D.point(stage, "garde_essomba#1", "pointe", pose).x
				var target := SpearDuel2D.point(stage, "kame", "cible").x
				assert_between(target, minf(hand, tip), maxf(hand, tip)))
			d.impact_gate = func(_a: String, _targets: Array) -> void:
				# Une parade interrompt la frappe ; le temps suivant doit quand même repartir.
				stage.play_clip("garde_essomba#1", "parade")
			d._motion_id = id
			assert_true(PaintedLanceMotion2D.tell(stage, "garde_essomba#1", id))
			tells.append(str(body.get_meta("pose_peinte")))
			await d._action(d.plan_of({"uid": "garde_essomba#1", "technique": id}),
				"garde_essomba#1", ["kame"] as Array[String], func() -> void: pass)
			d.partition = null
			d.impact_gate = Callable()
			assert_eq(contacts, ["taille_compacte", "taille_compacte"] if id == "taillade" else ["estoc_compact"])
			assert_eq(tells, ["taille_elan"] if id == "taillade" else ["elan"])
			assert_eq(stage.figure("garde_essomba#1").transform, home)
			assert_eq(str(body.get_meta("pose_peinte")), "garde")

func test_all_three_reactions_show_a_drawn_recovery_at_both_speeds() -> void:
	var stage := _stage()
	var body := SpearDuel2D.sprite(stage, "garde_essomba#1")
	for speed in [1.0, 2.0]:
		for id in ["frapper_lance", "percee", "balayage"]:
			PaintedGuardReaction2D.prepare(stage, "kame", ["garde_essomba#1"] as Array[String], id)
			assert_true(PaintedGuardReaction2D.play(body, "kame", speed))
			var poses: Array[String] = []
			for i in 30:
				await get_tree().process_frame
				var pose := str(body.get_meta("pose_peinte"))
				if poses.is_empty() or poses[-1] != pose:
					poses.append(pose)
				if pose == "garde":
					break
			var recipe: Dictionary = SpearReference2D.data().reactions_garde[id]
			assert_eq(poses, [str(recipe.pose), str(recipe.retour), "garde"])

func test_new_intention_cancels_the_recovery_drawing() -> void:
	var stage := _stage()
	var body := SpearDuel2D.sprite(stage, "garde_essomba#1")
	PaintedGuardReaction2D.prepare(stage, "kame", ["garde_essomba#1"] as Array[String], "balayage")
	PaintedGuardReaction2D.play(body, "kame", 1.0)
	stage.play_clip("garde_essomba#1", BattleMotions.usage("taillade", "lance", "melee"))
	await wait_seconds(0.6)
	assert_eq(str(body.get_meta("pose_peinte")), "taille_elan")

func test_six_new_drawings_keep_support_shadow_and_label_in_both_directions() -> void:
	var stage := _stage()
	var body := SpearDuel2D.sprite(stage, "garde_essomba#1")
	var shade := stage.figure("garde_essomba#1").get_node("OmbrePortee") as Sprite3D
	var height := Painted2D.top_height(body)
	for row in ["droite", "gauche"]:
		CombatPoses2D.wear(body, CombatPoses2D.sheet("garde_essomba", "lance"), row)
		for pose in ["reprise_frapper", "reprise_percee", "reprise_balayage", "taille_elan", "taille_frappe", "taille_descente"]:
			CombatPoses2D.show(body, pose)
			var size := body.texture.get_size() / Vector2(body.hframes, body.vframes)
			var foot := SpearReference2D.point(body, "appui", pose)
			assert_almost_eq(foot.x - size.x / 2.0 + body.offset.x, 0.0, 0.001)
			assert_almost_eq(size.y / 2.0 - foot.y + body.offset.y, 0.0, 0.001)
			assert_eq(shade.offset, body.offset)
			assert_eq(shade.frame, body.frame)
			assert_almost_eq(Painted2D.top_height(body), height, 0.001)

func test_heavy_descent_is_visible_and_a_parry_cancels_its_followup() -> void:
	var stage := _stage()
	var body := SpearDuel2D.sprite(stage, "garde_essomba#1")
	await BattleApproach.warmed(stage)
	stage.play_clip("garde_essomba#1", BattleMotions.usage("taillade", "lance", "melee"))
	for i in 35:
		await get_tree().process_frame
		if str(body.get_meta("pose_peinte")) == "taille_descente":
			break
	assert_eq(str(body.get_meta("pose_peinte")), "taille_descente")
	stage.play_clip("garde_essomba#1", "parade")
	await wait_seconds(0.5)
	assert_eq(str(body.get_meta("pose_peinte")), "garde", "aucune frappe tardive après interruption")
