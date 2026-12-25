extends GutTest
## Le courrier reste un objet de Sékou, sans donner au joueur le texte encore secret.
var previous_flags: Dictionary

func before_each() -> void: previous_flags = HeroNames.flags
func after_each() -> void: HeroNames.flags = previous_flags

func _place(room: String) -> Place:
	var state := Boot.debug_state("chapitre2_region")
	state.place = room
	state.flags["ch2.etape"] = "commandement"
	state.moment = "jour"
	state.position = Vector3(0, 0, -55 if room == "monts_region" else 2)
	ChapterCards.mark_seen(state.flags)
	HeroNames.flags = state.flags
	var place := Place.create(state)
	add_child_autofree(place)
	place.shots_enabled = true
	place.story.set_process(false)
	place.story.set_physics_process(false)
	await wait_physics_frames(4)
	place.story.runner = StoryRunner.new(StoryCatalog.shared().scene("ch2_06_cercle"), state.flags)
	return place

func test_letter_is_held_by_the_actual_master_at_a_physical_size_in_both_places() -> void:
	for room: String in ["monts_region", "cercle_rois"]:
		var place := await _place(room)
		ScenePerformance.play(place.story, "sekou_lettre")
		var take := place.get_node("Interpretation") as ScenePerformance
		take.set_process(false)
		take._apply(0.0)
		await wait_process_frames(4)
		var letter: Node3D = take.objects.lettre.node
		var skeleton: Skeleton3D = StagingCast.find(place, place.story.cast, "sekou").skeleton
		assert_eq(letter.get_parent().get_parent(), skeleton)
		var scale_ := letter.global_basis.get_scale()
		assert_almost_eq(scale_, Vector3.ONE, Vector3.ONE * .001, "les rigs en centimètres ne grossissent pas le papier")
		assert_almost_eq(letter.get_node("Pli").rotation.x, PI, .001)
		take._apply(3.0)
		assert_between(float(letter.get_node("Pli").rotation.x), .001, PI - .001, "le pli s'ouvre progressivement")
		take.settle()
		await wait_process_frames(4)
		assert_almost_eq(float(letter.get_node("Pli").rotation.x), 0.0, .001)
		var grip: Dictionary = letter.get_meta("prises", {})
		assert_false(grip.is_empty())
		assert_lt((grip.droite as Vector3).distance_to(grip.cible_droite), .025, "la seconde main rejoint le vrai bord du papier")
		assert_between((grip.droite as Vector3).distance_to(grip.gauche), .12, .19, "les mains encadrent une lettre de 18 cm")
		assert_eq(skeleton.find_children("LettreNdoumbe", "", false, false).size(), 1)
		assert_false(place.state.flags.get("ch2.lettre", false), "seul le récit donne la conséquence")
		var master: Node3D = take.actors.sekou.body
		var toward := (place.player.global_position - master.global_position).normalized()
		assert_gt((-master.global_basis.z).dot(toward), .85, "Sékou s'est tourné vers Kamé")
		assert_false(DialogueLens.insert_pose(place, DialogueCut.shared(), "lettre", Vector3.ZERO).is_empty())
		place.story.scene_finished.emit("ch2_06_cercle")
		await wait_process_frames(3)
		assert_false(is_instance_valid(letter), "la lettre est rangée quand l'échange se termine")
		assert_false(StagingCast.find(place, place.story.cast, "sekou").model.has_meta("garde_pose"))
		place.free()

func test_instant_restore_opens_one_letter_without_replaying_or_changing_progress() -> void:
	var place := await _place("monts_region")
	ScenePerformance.play(place.story, "sekou_lettre", true)
	var take := place.get_node("Interpretation") as ScenePerformance
	assert_false(take.playing)
	assert_null(take.camera)
	assert_almost_eq(float(take.objects.lettre.node.get_node("Pli").rotation.x), 0.0, .001)
	for i in 5: take._apply(5.4)
	var skeleton: Skeleton3D = StagingCast.find(place, place.story.cast, "sekou").skeleton
	assert_eq(skeleton.find_children("LettreNdoumbe", "", false, false).size(), 1)
	assert_eq(str(place.state.flags[ScenePerformance.TABLEAU_FLAG].prise), "sekou_lettre")
	place.free()

func test_a_saved_reading_restores_one_open_letter_and_releases_it_at_the_end() -> void:
	var place := await _place("monts_region")
	ScenePerformance.play(place.story, "sekou_lettre")
	(place.get_node("Interpretation") as ScenePerformance).settle()
	var envelope := SaveEnvelope.unwrap(SaveEnvelope.wrap(place.state.to_dict(), 8))
	assert_true(bool(envelope.ok))
	var saved := GameState.from_dict(envelope.payload)
	place.free()
	HeroNames.flags = saved.flags
	var restored := Place.create(saved)
	add_child_autofree(restored)
	restored.story.set_process(false)
	restored.story.set_physics_process(false)
	await wait_physics_frames(4)
	restored.story.runner = StoryRunner.new(StoryCatalog.shared().scene("ch2_06_cercle"), saved.flags)
	ScenePerformance.restore(restored.story, "ch2_06_cercle")
	await wait_process_frames(6)
	var take: ScenePerformance
	for node: Node in restored.get_children():
		if node is ScenePerformance and node.id == "sekou_lettre": take = node
	assert_false(take.playing)
	var letter: Node3D = take.objects.lettre.node
	assert_almost_eq(float(letter.get_node("Pli").rotation.x), 0.0, .001)
	var grip: Dictionary = letter.get_meta("prises")
	assert_lt((grip.droite as Vector3).distance_to(grip.cible_droite), .025)
	restored.story.scene_finished.emit("ch2_06_cercle")
	await wait_process_frames(3)
	assert_false(is_instance_valid(letter))
	restored.free()

func test_reduced_motion_settles_without_waiting_or_an_extra_camera() -> void:
	var previous := Settings.values.switch("mouvements_reduits")
	Settings.values.switches["mouvements_reduits"] = true
	var place := await _place("monts_region")
	ScenePerformance.play(place.story, "sekou_lettre")
	var take := place.get_node("Interpretation") as ScenePerformance
	assert_false(take.playing)
	assert_null(take.camera)
	assert_almost_eq(float(take.objects.lettre.node.get_node("Pli").rotation.x), 0.0, .001)
	place.free()
	Settings.values.switches["mouvements_reduits"] = previous

func test_gesture_precedes_the_existing_line_and_preserves_the_unread_rest() -> void:
	var steps := StoryCatalog.shared().scene("ch2_06_cercle").steps
	var index := -1
	for i in steps.size():
		if steps[i].get("id", "") == "sekou_lettre": index = i
	assert_gt(index, 0)
	assert_eq(steps[index].get("evenement"), "jeu_scene")
	assert_true("Si je tombe, mon fils viendra." in str(steps[index + 1].get("texte", "")))
	assert_eq(str(steps[index + 2].get("texte", "")), "Et le reste ?")
