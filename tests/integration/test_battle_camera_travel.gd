extends GutTest
## Un plan d'arrivée dégagé ne garantit pas que la glissée contourne le décor.

func test_attack_camera_stays_in_front_of_a_wall_during_the_glide() -> void:
	var stage := BattleStage.new()
	add_child_autofree(stage)
	var camera := Camera3D.new()
	stage.add_child(camera)
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.3, 5, 0.6)
	shape.shape = box
	wall.add_child(shape)
	wall.position = Vector3(-3, 1, 0)
	add_child_autofree(wall)
	await wait_physics_frames(2)
	var focus := Vector3.ZERO
	var from := Transform3D(Basis(), Vector3(-6, 1.8, -3)).looking_at(Vector3.UP * 0.9)
	camera.transform = from
	var staging := BattleStaging.new()
	staging.data = {"cameras": {"aller": 0.6, "essai": {
		"recul": 6.0, "hauteur": 1.8, "cote": 6.0, "part": 1.0}}}
	var cam := BattleCamera.new(camera, staging)
	var to := cam.frame(staging.camera_shot("essai"), focus)
	cam.clear = stage.clear_of_walls
	assert_eq(cam.cleared(from, focus), from, "le départ est dégagé")
	assert_eq(cam.cleared(to, focus), to, "l'arrivée est dégagée aussi")
	cam.aim("essai", focus)
	var blocked := 0
	var samples := 0
	while cam._tween.is_running():
		await wait_process_frames(1)
		var query := PhysicsRayQueryParameters3D.create(Vector3.UP * 0.9, camera.position)
		var hit := stage.get_world_3d().direct_space_state.intersect_ray(query)
		if not hit.is_empty() and hit.collider == wall:
			blocked += 1
		samples += 1
	assert_gt(samples, 5, "la transition a réellement été échantillonnée")
	assert_eq(blocked, 0, "aucune image derrière le mur pendant le déplacement")
	assert_almost_eq(camera.position, to.origin, Vector3.ONE * 0.01)


func test_scout_and_defender_stay_visible_during_the_close_double_strike() -> void:
	var old_flags := HeroNames.flags
	HeroNames.flags = {"chapitre3.fini": true}
	var battle := Battle.create(BattleCatalog.shared(), "ch8_yande", 1)
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(battle)
	var d := BattleDirector.new(stage, battle)
	var enemy := "yande_eclaireuse"
	for target in ["sika", "ndeye"]:
		d.cam.aim("cible", stage.home_of(enemy).origin + Vector3.UP * 1.62 * 0.6)
		await wait_seconds(0.5)
		var state := {"impacts": 0, "samples": 0, "clipped": 0, "worst_y": 0.0, "head_gap": 1.0}
		var reached := func(_a: String, _targets: Array, _beat: int, _at: int) -> void:
			state.impacts += 1
			var heads: Array[Vector2] = []
			for uid in [enemy, target]:
				var body := stage._body(uid)
				heads.append(BattleFraming.on_screen(stage.camera.transform, stage.camera.fov,
					stage.aspect(), stage.figure(uid).position + Vector3.UP * float(body.taille)))
			state.head_gap = minf(state.head_gap, absf(heads[0].x - heads[1].x))
		var observe := func() -> void:
			var attacker := stage.figure(enemy)
			var defender := stage.figure(target)
			if state.impacts >= 2 or attacker.position.distance_to(defender.position) > 1.4: return
			state.samples += 1
			for uid in [enemy, target]:
				var body := stage._body(uid)
				for k in [0.55, 1.0]:
					var screen := BattleFraming.on_screen(stage.camera.transform, stage.camera.fov,
						stage.aspect(), stage.figure(uid).position + Vector3.UP * float(body.taille) * k)
					state.worst_y = maxf(state.worst_y, screen.y)
					if screen.x < 0.02 or screen.x > 0.98 or screen.y < 0.08 or screen.y > 0.86:
						state.clipped += 1
		d.impact_reached.connect(reached)
		get_tree().process_frame.connect(observe)
		await d.play({"type": "action", "uid": enemy, "technique": "frapper_dagues",
			"cibles": [target]}, [], func() -> void: pass)
		get_tree().process_frame.disconnect(observe)
		d.impact_reached.disconnect(reached)
		assert_eq(state.impacts, 2, "les deux vrais contacts sont joués")
		assert_gt(state.samples, 4, "approche rapprochée et premier contact échantillonnés")
		assert_eq(state.clipped, 0, "%s : tête et hanches au-dessus des plaques, pire y=%.2f" % [target, state.worst_y])
		assert_gt(state.head_gap, 0.045, "les deux visages ne se confondent pas au contact")
	HeroNames.flags = old_flags


func test_colossus_remains_in_frame_through_its_retreat_from_abena() -> void:
	var old_flags := HeroNames.flags
	HeroNames.flags = {"chapitre1.fini": true}
	var battle := Battle.create(BattleCatalog.shared(), "ch7_colosse", 1)
	var stage := BattleStage.new()
	stage.camera_override = {"recul": 6.8, "hauteur": 4.0}
	add_child_autofree(stage)
	stage.build(battle)
	var d := BattleDirector.new(stage, battle)
	var state := {"hit": false, "samples": 0, "clipped": 0}
	d.impact_reached.connect(func(_a: String, _targets: Array, _beat: int, _at: int) -> void:
		state.hit = true)
	var observe := func() -> void:
		var f := stage.figure("colosse_fer")
		if not state.hit or f.position.distance_to(stage.home_of("colosse_fer").origin) < 0.02: return
		state.samples += 1
		for k in [0.55, 1.0]:
			var screen := BattleFraming.on_screen(stage.camera.transform, stage.camera.fov,
				stage.aspect(), f.position + Vector3.UP * float(f.get_meta("taille")) * k)
			if screen.x < 0.02 or screen.x > 0.98 or screen.y < 0.02 or screen.y > 0.95:
				state.clipped += 1
	get_tree().process_frame.connect(observe)
	await d.play({"type":"action", "uid":"colosse_fer", "technique":"poing_de_fer",
		"cibles":["abena"]}, [], func() -> void: pass)
	get_tree().process_frame.disconnect(observe)
	assert_true(state.hit)
	assert_gt(state.samples, 4, "le vrai retour est observé après l’impact")
	assert_eq(state.clipped, 0, "le boss ne sort pas de l’image avant de regagner son rang")
	HeroNames.flags = old_flags
