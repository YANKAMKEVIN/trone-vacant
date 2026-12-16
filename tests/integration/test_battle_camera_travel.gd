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
