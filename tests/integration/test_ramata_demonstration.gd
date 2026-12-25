extends GutTest
var previous_flags: Dictionary
func before_each() -> void: previous_flags = HeroNames.flags
func after_each() -> void: HeroNames.flags = previous_flags

func _place(room: String) -> Place:
	var state := Boot.debug_state("chapitre2_region")
	state.place = room
	state.flags["ch2.etape"] = "cretes"
	state.moment = "jour"
	state.position = Vector3(84.6, 0, -104.6) if room == "monts_region" else Vector3(2.4, 0, -22.4)
	ChapterCards.mark_seen(state.flags)
	HeroNames.flags = state.flags
	var place := Place.create(state)
	add_child_autofree(place)
	place.shots_enabled = true
	place.story.set_process(false)
	place.story.set_physics_process(false)
	await wait_physics_frames(4)
	place.story.runner = StoryRunner.new(StoryCatalog.shared().scene("ch2_03_duel"), state.flags)
	return place

func test_the_lesson_stays_between_the_wind_line_and_the_training_combat() -> void:
	var steps := StoryCatalog.shared().scene("ch2_03_duel").steps
	assert_eq(str(steps[1].get("texte", "")), "Le vent te pousse. Laisse-le faire, et frappe quand il te ramène.")
	assert_eq(str(steps[2].get("id", "")), "ramata_vent_cretes")
	assert_eq(str(steps[4].get("groupe", "")), "ramata")
	assert_true(BattleCatalog.shared().encounters.ch2_ramata.entrainement)

func test_the_real_ramata_approaches_and_uses_a_sabre_in_both_spaces() -> void:
	for room: String in ["monts_region", "cretes"]:
		var place := await _place(room)
		var original := StagingCast.find(place, place.story.cast, "ramata")
		var position_before: Vector3 = original.body.position
		ScenePerformance.play(place.story, "ramata_vent_cretes")
		var take := place.get_node("Interpretation") as ScenePerformance
		take.set_process(false)
		assert_eq(take.actors.ramata.model, original.model, "aucune doublure de la maîtresse")
		assert_eq(str(original.body.get_meta("arme_combat", "")), "sabre")
		take._apply(1.4)
		assert_gt((original.body.position as Vector3).distance_to(position_before), 1.5, "elle vient montrer le mouvement")
		take._apply(2.5)
		await wait_process_frames(4)
		assert_eq(str(original.model.player.assigned_animation), "combat/frappe_sabre")
		assert_almost_eq(float(original.model.player.current_animation_position), .7, .01, "la coupe avance dans son clip réel")
		assert_false(place.state.flags.get("combat.ramata", false), "la démonstration ne résout aucun duel")
		assert_eq(place.player.model.get_meta("heros", "kame"), "kame")
		take.settle()
		await wait_process_frames(4)
		assert_false(take.playing)
		assert_eq(str(place.state.flags[ScenePerformance.TABLEAU_FLAG].prise), "ramata_vent_cretes")
		place.story.scene_finished.emit("ch2_03_duel")
		await wait_process_frames(3)
		assert_false(is_instance_valid(take), "la pose se libère à la fin de la scène")
		assert_false(original.model.has_meta("garde_pose"))
		place.free()

func test_the_supporting_foot_keeps_its_rest_clearance_through_the_cut() -> void:
	for room: String in ["monts_region", "cretes"]:
		var place := await _place(room)
		ScenePerformance.play(place.story, "ramata_vent_cretes")
		var take := place.get_node("Interpretation") as ScenePerformance
		take.set_process(false)
		var pose: PerformancePose = take.actors.ramata.pose
		var body: Node3D = take.actors.ramata.body
		for sample: float in [1.4, 1.9, 2.125, 2.625, 3.125, 3.5, 4.8]:
			take._apply(sample)
			await wait_process_frames(4)
			var lowest := INF
			for sole: Vector3 in pose.last_ground_points: lowest = minf(lowest, sole.y)
			assert_almost_eq(lowest, body.global_position.y, .005, "talon ou orteils plantés, même quand la cheville s'incline")
		place.free()

func test_saved_demonstration_restores_the_same_position_and_only_one_sabre() -> void:
	var place := await _place("monts_region")
	ScenePerformance.play(place.story, "ramata_vent_cretes")
	var first := place.get_node("Interpretation") as ScenePerformance
	first.settle()
	var destination: Vector3 = first.actors.ramata.body.position
	var result := SaveEnvelope.unwrap(SaveEnvelope.wrap(place.state.to_dict(), 8))
	assert_true(bool(result.ok))
	var state := GameState.from_dict(result.payload)
	place.free()
	HeroNames.flags = state.flags
	var restored := Place.create(state)
	add_child_autofree(restored)
	restored.story.set_process(false)
	restored.story.set_physics_process(false)
	await wait_physics_frames(4)
	restored.story.runner = StoryRunner.new(StoryCatalog.shared().scene("ch2_03_duel"), state.flags)
	ScenePerformance.restore(restored.story, "ch2_03_duel")
	await wait_process_frames(4)
	var take := restored.get_node("Interpretation") as ScenePerformance
	assert_false(take.playing)
	assert_null(take.camera)
	assert_almost_eq(take.actors.ramata.body.position as Vector3, destination, Vector3.ONE * .001)
	assert_eq(take.actors.ramata.body.get_meta("prises_combat").size(), 1)
	restored.free()
