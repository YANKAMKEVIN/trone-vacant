extends GutTest
## Un décor visible sans collision physique peut masquer un gros plan.

func test_a_rendered_prop_without_a_collider_does_not_hide_the_speaker() -> void:
	var helper := load("res://tools/capture/capture_dialogue_frames_impl.gd").new() as RefCounted
	var place: Place = await helper.make_court(get_tree())
	autofree(place)
	var staging := place.story.staging
	var body := StagingCast.find(place, place.story.cast, "sekou")
	var face := StagingCast.face_of(body, DialogueStaging.VOLUME_FACE)
	var frame: Node3D = body.frame
	var ahead := face - frame.global_basis.z
	var side := DialogueFrame.side_of(face, ahead, place.camera_rig.camera.global_position)
	var pose := DialogueFrame.frame("gros_plan", face, ahead, side, staging.settings.plans)
	var prop := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.35, 0.6, 0.35)
	prop.mesh = mesh
	place.add_child(prop)
	prop.global_position = face.lerp(pose.oeil, 0.5)
	var actor_before := frame.global_transform
	helper.show_line(place, "sekou", "gros_plan")
	var inverse := prop.global_transform.affine_inverse()
	var blocked: Variant = prop.get_aabb().intersects_segment(inverse * face,
		inverse * staging.camera.global_position)
	assert_null(blocked, "le vrai maillage ne coupe plus la ligne de vue")
	assert_eq(frame.global_transform, actor_before, "aucun déplacement du personnage")
	assert_true(prop.visible, "on ne masque pas le décor pour réussir le test")


func test_a_neutral_speaking_body_is_not_treated_as_scenery() -> void:
	var helper := load("res://tools/capture/capture_dialogue_frames_impl.gd").new() as RefCounted
	var place: Place = await helper.make_court(get_tree())
	autofree(place)
	var volume := StaticBody3D.new()
	place.add_child(volume)
	volume.global_position = Vector3(100, 1, 100)
	var frame := MeshInstance3D.new()
	frame.mesh = BoxMesh.new()
	volume.add_child(frame)
	place.story.staging.bodies["volume"] = {"frame": frame, "body": volume,
		"skeleton": null, "model": null}
	var hit := place.story.staging._ray(volume.global_position,
		volume.global_position + Vector3.RIGHT * 2.0)
	assert_true(hit.is_empty(), "le corps parlant est exclu même sans modèle ni skin")


func test_a_prop_close_to_the_face_does_not_push_the_camera_inside_the_head() -> void:
	var helper := load("res://tools/capture/capture_dialogue_frames_impl.gd").new() as RefCounted
	var place: Place = await helper.make_court(get_tree())
	autofree(place)
	var staging := place.story.staging
	var body := StagingCast.find(place, place.story.cast, "sekou")
	var face := StagingCast.face_of(body, DialogueStaging.VOLUME_FACE)
	var ahead := face - (body.frame as Node3D).global_basis.z
	# Une petite décoration traverse les deux axes usuels, sans enfermer le locuteur.
	var prop := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.5, 0.6, 0.1)
	prop.mesh = mesh
	place.add_child(prop)
	prop.global_position = face.lerp(ahead, 0.25)
	prop.global_basis = (body.frame as Node3D).global_basis
	var before := (body.frame as Node3D).global_transform
	helper.show_line(place, "sekou", "gros_plan")
	assert_gte(staging.camera.global_position.distance_to(face), 0.6,
		"le recul ne finit jamais dans le visage quand les deux premiers axes sont bouchés")
	assert_true(staging._ray(face, staging.camera.global_position).is_empty(),
		"le nouvel axe reste dégagé")
	assert_eq((body.frame as Node3D).global_transform, before)
	assert_true(prop.visible)


func test_a_wall_does_not_zoom_the_portrait_until_the_forehead_is_cut() -> void:
	var face := Vector3(0, 1.65, 0)
	var plans: Dictionary = DataFile.load_dict("res://data/recit/mise_en_scene.json").plans
	var pose := DialogueFrame.frame("gros_plan", face, face + Vector3.FORWARD, 1.0, plans)
	var wall := func(a: Vector3, b: Vector3) -> Dictionary:
		return {"position": a.move_toward(b, 0.85)}
	var shot := DialogueClearance.solve(pose, face, "gros_plan", face + Vector3.FORWARD,
		1.0, DataFile.load_dict("res://data/recit/mise_en_scene.json"), wall)
	assert_lt((shot.oeil as Vector3).distance_to(face), (pose.oeil as Vector3).distance_to(face))
	assert_gt(float(shot.fov), float(pose.fov), "le mur ne produit pas un zoom involontaire")
	var forehead := DialogueFrame.screen_height(shot.oeil, shot.vise, shot.fov, face + Vector3.UP * 0.16)
	var chin := DialogueFrame.screen_height(shot.oeil, shot.vise, shot.fov, face - Vector3.UP * 0.14)
	assert_lt(forehead, 0.95, "marge au-dessus du crâne")
	assert_gt(chin, -0.35, "menton au-dessus du panneau")
