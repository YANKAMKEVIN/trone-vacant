extends GutTest
const PATH = preload("res://game/story/performance_hero_path.gd")
var previous_flags: Dictionary
var previous_reduced: bool
func before_each() -> void:
	previous_flags = HeroNames.flags
	previous_reduced = Settings.values.switch("mouvements_reduits")
func after_each() -> void:
	HeroNames.flags = previous_flags
	Settings.values.switches["mouvements_reduits"] = previous_reduced

func _place(room: String = "monts_region") -> Place:
	var state := Boot.debug_state("chapitre2_region")
	state.place = room
	state.flags["ch2.etape"] = "charbon"
	state.flags["ch2.charbon"] = 3
	state.flags["forge.allumee"] = true
	state.flags.erase("deblocage.feu")
	state.moment = "jour"
	state.position = Vector3(-78, 0, -76.8) if room == "monts_region" else Vector3(0, 0, -23.6)
	state.position.y = RoomLayout.load_place(room).ground_y(state.position.x, state.position.z)
	ChapterCards.mark_seen(state.flags)
	HeroNames.flags = state.flags
	var place := Place.create(state)
	add_child_autofree(place)
	place.shots_enabled = true
	place.story.set_process(false)
	place.story.set_physics_process(false)
	await wait_physics_frames(4)
	place.story.runner = StoryRunner.new(StoryCatalog.shared().scene("ch2_05_feu"), state.flags)
	return place

func _take(place: Place, key: String) -> ScenePerformance:
	for child: Node in place.get_children():
		if child is ScenePerformance and child.id == key: return child
	return null

func test_the_contact_and_withdrawal_precede_the_existing_recognition_and_unlock() -> void:
	var steps := StoryCatalog.shared().scene("ch2_05_feu").steps
	var contact := -1
	var recovery := -1
	var unlock := -1
	for i in steps.size():
		if steps[i].get("id", "") == "forge_main_au_feu": contact = i
		if steps[i].get("id", "") == "forge_main_retirer": recovery = i
		if steps[i].get("pose", {}).get("deblocage.feu", false): unlock = i
	assert_gt(contact, 0)
	assert_eq(str(steps[contact - 1].get("texte", "")), "Mets ta main au-dessus. Plus près.")
	assert_eq(str(steps[contact + 1].get("texte", "")), "Il ne me brûle pas.")
	assert_gt(recovery, contact)
	assert_eq(str(steps[recovery + 1].get("texte", "")), "Non. Il te reconnaît.")
	assert_gt(unlock, recovery)

func test_paths_from_both_sides_never_cross_ngando_or_the_furnace_collision() -> void:
	var place := await _place()
	var body := StagingCast.find(place, place.story.cast, "ngando")
	var at := place.to_local((body.frame as Node3D).global_position)
	var center := Vector2(at.x, at.z)
	for radius: float in [.65, 1.2, 2.0]:
		for i in 24:
			var start := center + Vector2.from_angle(TAU * float(i) / 24) * radius
			place.player.position = Vector3(start.x, place.layout.ground_y(start.x, start.y), start.y)
			var spec: Dictionary = DataFile.load_dict(ScenePerformance.STORY_PATH).scenes.forge_main_au_feu.duplicate(true)
			PATH.prepare(place, spec)
			var frames: Array = spec.heros.kame
			for j in range(1, frames.size()):
				var a := Vector2(frames[j-1].position[0], frames[j-1].position[1])
				var b := Vector2(frames[j].position[0], frames[j].position[1])
				assert_gt(Geometry2D.get_closest_point_to_segment(center, a, b).distance_to(center), .6)
				var furnace := Vector2(-80, -84)
				assert_gt(Geometry2D.get_closest_point_to_segment(furnace, a, b).distance_to(furnace), 2.9)
				if float(frames[j-1].temps) >= 3.95:
					var anvil := Vector2(-78.53, -79.96)
					assert_gt(Geometry2D.get_closest_point_to_segment(anvil, a, b).distance_to(anvil), .85, "la dernière approche contourne aussi l’enclume")
	place.free()

func test_the_real_palm_hovers_over_the_flame_without_unlocking_the_power_itself() -> void:
	var place := await _place()
	ScenePerformance.play(place.story, "forge_main_au_feu")
	var take := _take(place, "forge_main_au_feu")
	take.settle()
	await wait_process_frames(6)
	var pose: PerformancePose = take.hero.pose
	assert_eq(take.hero.model, place.player.model)
	assert_lt(float(pose.last_contact_error.get("Right", INF)), .04)
	var palm := PerformanceReach.palm(place.player.model.skeleton, "RightHand")
	assert_gt((palm.basis as Basis).y.dot(Vector3.UP), .97, "le dos monte et la paume regarde le feu")
	assert_lt(pose.last_foot_error, .01)
	assert_false(place.state.flags.get("deblocage.feu", false))
	place.free()

func test_withdrawing_releases_the_old_hand_then_restores_both_bodies_from_a_save() -> void:
	var place := await _place()
	ScenePerformance.play(place.story, "forge_main_au_feu")
	var first := _take(place, "forge_main_au_feu")
	first.settle()
	await wait_process_frames(4)
	var old_pose: PerformancePose = first.hero.pose
	ScenePerformance.play(place.story, "forge_main_retirer")
	var recovery := _take(place, "forge_main_retirer")
	assert_false(is_instance_valid(old_pose))
	recovery._apply(.4)
	assert_almost_eq(rad_to_deg(place.player.facing), 30.0, .1, "le bras se retire avant le demi-tour")
	recovery.settle()
	await wait_process_frames(4)
	var result := SaveEnvelope.unwrap(SaveEnvelope.wrap(place.state.to_dict(), 8))
	assert_true(bool(result.ok))
	var saved := GameState.from_dict(result.payload)
	place.free()
	HeroNames.flags = saved.flags
	var restored := Place.create(saved)
	add_child_autofree(restored)
	restored.story.set_process(false)
	restored.story.set_physics_process(false)
	await wait_physics_frames(4)
	restored.story.runner = StoryRunner.new(StoryCatalog.shared().scene("ch2_05_feu"), saved.flags)
	ScenePerformance.restore(restored.story, "ch2_05_feu")
	await wait_process_frames(6)
	var take := _take(restored, "forge_main_retirer")
	assert_false(take.playing)
	assert_null(take.camera)
	assert_almost_eq(restored.player.position, saved.position, Vector3.ONE * .001)
	assert_eq(restored.player.model.skeleton.find_children("JeuCorps", "", false, false).size(), 1)
	var mentor := StagingCast.find(restored, restored.story.cast, "ngando")
	assert_eq(mentor.skeleton.find_children("JeuCorps", "", false, false).size(), 1)
	restored.story.scene_finished.emit("ch2_05_feu")
	await wait_process_frames(4)
	assert_true(restored.player.is_physics_processing())
	assert_false(restored.player.model.has_meta("garde_pose"))
	restored.free()

func test_old_3d_rooms_do_not_receive_regional_coordinates_or_a_locked_hero() -> void:
	var place := await _place("forge_sommet")
	var before := place.player.position
	ScenePerformance.play(place.story, "forge_main_au_feu")
	assert_null(_take(place, "forge_main_au_feu"))
	assert_almost_eq(place.player.position, before, Vector3.ONE * .001)
	assert_true(place.player.is_physics_processing())
	place.free()

func test_reduced_motion_reaches_the_same_palm_and_keeps_the_story_responsible() -> void:
	Settings.values.switches["mouvements_reduits"] = true
	var place := await _place()
	ScenePerformance.play(place.story, "forge_main_au_feu")
	var take := _take(place, "forge_main_au_feu")
	await wait_process_frames(6)
	assert_false(take.playing)
	assert_null(take.camera)
	assert_lt(float(take.hero.pose.last_contact_error.get("Right", INF)), .04)
	assert_false(place.state.flags.get("deblocage.feu", false))
	place.free()


## Une prise qui finit sous une réplique ne rend pas la caméra à l'exploration (serment du ch. 13).
func test_a_take_ending_under_a_line_leaves_the_dialogue_camera() -> void:
	var place := await _place()
	ScenePerformance.play(place.story, "forge_main_au_feu")
	var take := _take(place, "forge_main_au_feu")
	assert_true(take.camera.current)
	var line := Camera3D.new()
	place.add_child(line)
	line.make_current()
	take.settle()
	assert_true(line.current, "la caméra de la réplique reste à l'image")
	assert_false(place.camera_rig.camera.current)

