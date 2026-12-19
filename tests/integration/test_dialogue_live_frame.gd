extends GutTest
## Un plan serré suit le visage animé ; le repère lu à l'entrée peut encore être la pose de repos.

func _frame(kind: String, cut: bool = true) -> Dictionary:
	var helper := load("res://tools/capture/capture_throne_frames_impl.gd").new() as RefCounted
	var place: Place = await helper.call("_place", get_tree())
	autofree(place)
	var staging := place.story.staging
	staging._on_started("essai")
	staging.reduced_motion = cut
	staging._on_line({"dit": "ndoumbe", "texte": "Va.", "humeur": "tristesse",
		"plan": kind, "interlocuteur": "essomba"})
	var body: Dictionary = staging.bodies.ndoumbe
	(body.model as CharacterModel).player.pause()
	(body.pose as DialoguePose).active = false
	return {"place": place, "staging": staging, "body": body}


func _lower_head(context: Dictionary) -> Vector3:
	var skeleton: Skeleton3D = context.body.skeleton
	var head := DialoguePose.bone_of(skeleton, "Head")
	var pose := skeleton.get_bone_global_pose(head)
	pose.origin += skeleton.global_basis.inverse() * Vector3.DOWN * 0.32
	skeleton.set_bone_global_pose(head, pose)
	return (context.staging as DialogueStaging)._face("ndoumbe")


func _height(staging: DialogueStaging, face: Vector3) -> float:
	var camera := staging.camera
	return DialogueFrame.screen_height(camera.global_position,
		camera.global_position - camera.global_basis.z, camera.fov, face)


func test_close_up_follows_the_settled_head_without_moving_the_actor_or_accumulating_drift() -> void:
	var context := await _frame("gros_plan")
	var staging := context.staging as DialogueStaging
	var before := staging.camera.global_position
	var actor := (context.body.frame as Node3D).global_transform
	var face := _lower_head(context)
	staging._process(0.0)
	assert_between(_height(staging, face), 0.0, 0.8, "le visage descendu reste au-dessus du panneau")
	assert_almost_eq(staging.camera.global_position, before + Vector3.DOWN * 0.32,
		Vector3.ONE * 0.001, "la caméra suit la tête, sans reculer vers le décor")
	assert_eq((context.body.frame as Node3D).global_transform, actor, "aucun déplacement du personnage")
	staging._process(0.0)
	assert_almost_eq(staging.camera.global_position, before + Vector3.DOWN * 0.32,
		Vector3.ONE * 0.001, "le décalage n'est pas ajouté une deuxième fois")


func test_gliding_close_up_reaches_the_current_head_instead_of_the_initial_pose() -> void:
	var context := await _frame("gros_plan", false)
	var staging := context.staging as DialogueStaging
	var face := _lower_head(context)
	staging._glide_t = staging._glide
	staging._process(0.0)
	assert_between(_height(staging, face), 0.0, 0.8)
	assert_eq(staging._glide, 0.0)


func test_wide_shot_keeps_its_context_when_a_head_moves() -> void:
	var context := await _frame("large")
	var staging := context.staging as DialogueStaging
	var before := staging.camera.global_transform
	_lower_head(context)
	staging._process(0.0)
	assert_eq(staging.camera.global_transform, before, "le plan d'ensemble reste stable")
