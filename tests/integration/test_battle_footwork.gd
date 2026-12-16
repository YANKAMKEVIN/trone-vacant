extends GutTest
## Mesures sur les appuis réellement corrigés par le moteur, pas sur les seules cibles de l'IK.


func test_support_foot_stays_in_world_space_on_both_ages_and_directions() -> void:
	var previous_cap := Engine.max_fps
	var previous_flags := HeroNames.flags.duplicate(true)
	for age in [false, true]:
		Engine.max_fps = 30 if age else 60
		HeroNames.flags = {"chapitre1.fini": true, "chapitre3.fini": true} if age else {}
		assert_eq(CharacterModel.figure_for("kame"), "kame_adulte" if age else "kame")
		var catalog := BattleCatalog.shared()
		var actor := Combatant.from_profile("kame", catalog.fighters.kame, Combatant.ALLY, 0)
		var figure := BattleFigure.make(actor, catalog.fighters.kame)
		var arena := Node3D.new()
		if age:
			arena.rotation.y = 0.6
			arena.position = Vector3(2, 0.3, -1)
		add_child_autofree(arena)
		arena.add_child(figure)
		figure.rotation.y = -PI / 2
		await wait_process_frames(2)
		var feet := BattleFootwork.of(figure)
		for direction: float in [1.0, -1.0]:
			var from := figure.position
			var delta := Vector3.RIGHT * direction * 1.4
			feet.begin(delta, float(figure.get_meta("taille")))
			var previous := Vector3.INF
			var step := -1
			var maximum := 0.0
			for sample in 61:
				var k := float(sample) / 60
				figure.position = from + delta * k
				feet.progress = k
				await wait_process_frames(2)
				assert_eq(feet.last_feet.size(), 2)
				if feet.last_feet.size() < 2:
					continue
				var actual := feet.last_feet[feet.support]
				maximum = maxf(maximum, actual.distance_to(feet.target(feet.support)))
				if step == feet.step_index:
					assert_lt(actual.distance_to(previous), 0.012,
						"le pied porteur reste posé pendant que le bassin avance")
				previous = actual
				step = feet.step_index
			assert_lt(maximum, 0.025, "erreur d'appui maximale en mètres")
			print("APPUIS adulte=", age, " direction=", direction, " erreur_m=", maximum)
			feet.release(8.0)
			await wait_process_frames(3)
	HeroNames.flags = previous_flags
	Engine.max_fps = previous_cap


func test_lunge_plants_the_rear_foot_and_lands_the_front_foot_before_contact() -> void:
	var catalog := BattleCatalog.shared()
	var figure := BattleFigure.make(Combatant.from_profile("kame", catalog.fighters.kame,
		Combatant.ALLY, 0), catalog.fighters.kame)
	add_child_autofree(figure)
	figure.rotation.y = -PI / 2
	await wait_process_frames(2)
	var feet := BattleFootwork.of(figure)
	var from := figure.position
	var delta := Vector3.RIGHT * 0.24
	feet.begin(delta, 1.45, true)
	var rear := feet.target(1)
	var landed := Vector3.INF
	for sample in 31:
		var k := float(sample) / 30
		figure.position = from + delta * k
		feet.progress = k
		await wait_process_frames(2)
		assert_lt(feet.last_feet[1].distance_to(rear), 0.02, "poussée depuis le pied arrière")
		if k >= 0.8:
			if landed != Vector3.INF:
				assert_lt(feet.last_feet[0].distance_to(landed), 0.012)
			landed = feet.last_feet[0]


func test_approach_precedes_the_offensive_clock_and_turn_waits_until_home() -> void:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var stage := BattleStage.new()
	stage.speed = 8.0
	add_child_autofree(stage)
	stage.build(battle)
	var d := BattleDirector.new(stage, battle)
	var actor := stage.figure("kame")
	var announced := [false]
	var contacts := [0]
	d.impact_ahead.connect(func(_a: String, _t: Array, _s: float) -> void:
		announced[0] = true
		var space: Dictionary = BattleMotions.recipe(BattleMotions.usage(
			"frapper_lance", "lance", "estoc")).espace
		# La prise Blender a une portée mesurée à la pointe, distincte de la recette procédurale.
		space = AuthoredCombat3D.space(d, "kame", "estoc", space)
		var goal := BattleMotionTravel.destination(d, "kame", "garde_essomba#1", space)
		assert_lt(actor.position.distance_to(goal), 0.26,
			"l'approche est terminée quand la fenêtre offensive est annoncée"))
	d.impact_gate = func(_a: String, _targets: Array) -> void: contacts[0] += 1
	d.impact_retimed.connect(func(_seconds: float) -> void:
		var space: Dictionary = BattleMotions.recipe(BattleMotions.usage(
			"frapper_lance", "lance", "estoc")).espace
		# La prise Blender a une portée mesurée à la pointe, distincte de la recette procédurale.
		space = AuthoredCombat3D.space(d, "kame", "estoc", space)
		var goal := BattleMotionTravel.destination(d, "kame", "garde_essomba#1", space)
		assert_lt(actor.position.distance_to(goal), 0.35,
			"le recul d'annonce ne ramène pas le corps au fond de l'arène"))
	await d._action(d.plan_of({"uid": "kame", "technique": "frapper_lance"}), "kame",
		["garde_essomba#1"] as Array[String], func() -> void: pass)
	assert_true(announced[0])
	assert_eq(d.cam.shot, "large", "le retrait quitte le gros plan du contact")
	assert_lt(stage.camera.position.distance_to(d.cam.home.origin), 0.001,
		"le plan large est retrouvé avant la fin du retrait")
	assert_eq(contacts[0], 1)
	assert_lt(actor.position.distance_to(stage.home_of("kame").origin), 0.001,
		"aucun tour suivant avant la fin du retrait")


func test_a_landing_uses_ground_height_instead_of_the_previous_airborne_pose() -> void:
	var catalog := BattleCatalog.shared()
	var figure := BattleFigure.make(Combatant.from_profile("kame", catalog.fighters.kame,
		Combatant.ALLY, 0), catalog.fighters.kame)
	add_child_autofree(figure)
	await wait_process_frames(2)
	var sk := BattleEquipment.skeleton_of(figure)
	var foot := DialoguePose.bone_of(sk, "LeftFoot")
	var pose := sk.get_bone_global_pose(foot)
	pose.origin.y += 0.2
	sk.set_bone_global_pose(foot, pose)
	var feet := BattleFootwork.of(figure)
	feet.begin(Vector3.RIGHT * 0.4, 1.45)
	assert_almost_eq(feet.target(0).y, sk.to_global(sk.get_bone_global_rest(foot).origin).y,
		0.001, "le pas suivant retrouve le sol, pas la hauteur du saut")


func test_jumping_and_falling_do_not_keep_the_legs_pinned_to_the_old_ground() -> void:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var stage := BattleStage.new()
	stage.speed = 8.0
	add_child_autofree(stage)
	stage.build(battle)
	var feet := BattleFootwork.of(stage.figure("kame"))
	feet.begin(Vector3.RIGHT * 0.2, 1.45)
	var d := BattleDirector.new(stage, battle)
	d._motion_id = "frapper_lance"
	d._gesture("kame", "bond", "garde_essomba#1")
	assert_false(feet.active, "le saut libère les pieds")
	feet.begin(Vector3.ZERO, 1.45)
	stage.play_fall("kame")
	assert_false(feet.active, "la chute libère les pieds")


func test_hit_reaction_shakes_the_body_where_it_is_instead_of_teleporting_home() -> void:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var stage := BattleStage.new()
	stage.speed = 8.0
	add_child_autofree(stage)
	stage.build(battle)
	var figure := stage.figure("kame")
	figure.position += Vector3.RIGHT * 0.9
	var at := figure.position
	stage.play_hit("kame", false)
	await wait_physics_frames(20)
	assert_lt(figure.position.distance_to(at), 0.001,
		"un corps encore au contact ne traverse pas l'arène en recevant un coup")
