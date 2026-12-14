extends GutTest
## Régression des 0,2 s de décalage entre annonce et trajet réel d'un Regard ou d'un Esprit.
## Même horloge de simulation que les tweens : le temps mur inclut les pauses du système.


func test_announced_gaze_and_spirit_match_the_actual_contact_time() -> void:
	var cap := Engine.max_fps
	Engine.max_fps = 60
	for id in ["vision", "etreinte"]:
		var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
		var stage := BattleStage.new()
		add_child_autofree(stage)
		stage.build(battle)
		await wait_process_frames(3)
		var d := BattleDirector.new(stage, battle)
		var elapsed := [0.0]
		var advance := func() -> void: elapsed[0] += stage.get_process_delta_time()
		stage.get_tree().process_frame.connect(advance)
		var due := [-1.0]
		var actual := [-1.0]
		d.impact_ahead.connect(func(_a: String, _targets: Array, seconds: float) -> void:
			due[0] = elapsed[0] + seconds)
		d.impact_reached.connect(func(_a: String, _targets: Array, _k: int, _at: int) -> void:
			actual[0] = elapsed[0])
		d.impact_gate = func(_a: String, _targets: Array) -> void: pass
		await d._action(d.plan_of({"uid": "alma", "technique": id}), "alma",
			["garde_essomba#1"] as Array[String], func() -> void: pass)
		stage.get_tree().process_frame.disconnect(advance)
		assert_gt(due[0], 0.0)
		assert_gt(actual[0], 0.0)
		assert_lt(absf(actual[0] - due[0]), 0.06,
			id + " : annonce et arrivée réelle restent dans quelques images")
	Engine.max_fps = cap
