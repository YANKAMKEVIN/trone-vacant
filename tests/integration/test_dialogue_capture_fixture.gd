extends GutTest
## La preuve native emploie les vrais acteurs de la cour et un panneau complet, sans runner.

func test_six_court_views_are_ready_without_starting_a_battle() -> void:
	var helper := load("res://tools/capture/capture_dialogue_frames_impl.gd").new() as RefCounted
	var court: Place = await helper.make_court(get_tree())
	autofree(court)
	for who: String in ["sekou", "tidiane"]:
		for kind: String in ["rapproche", "gros_plan", "epaule"]:
			helper.show_line(court, who, kind)
			await wait_process_frames(2)
			var staging := court.story.staging
			assert_eq(str(staging.shot.qui), who)
			assert_true(court.story.panel.visible)
			var body := StagingCast.find(court, court.story.cast, who)
			var forward: Vector3 = -(body.frame as Node3D).global_transform.basis.z
			var toward: Vector3 = staging.camera.global_position - staging.shot.face
			toward.y = 0.0
			assert_gt(toward.normalized().dot(forward.normalized()), 0.1)
	assert_false(court.story.is_playing(), "aucune scène d'arrivée ni combat ne parasite la preuve")
