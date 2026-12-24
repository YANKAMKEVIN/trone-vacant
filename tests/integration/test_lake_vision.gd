extends GutTest
## La vision montre le rêve canonique ; accès, repli et retour rendent toujours la main.
var _names: Dictionary
var _reduced: bool


func before_each() -> void:
	_names = HeroNames.flags
	_reduced = Settings.values.switch("mouvements_reduits")

func after_each() -> void:
	HeroNames.flags = _names
	Settings.values.set_switch("mouvements_reduits", _reduced)


func _place(filmed: bool) -> Place:
	var state := Boot.debug_state("chapitre5_retour")
	ChapterCards.mark_seen(state.flags)
	state.flags["recit.ch5_12_serment"] = true
	HeroNames.flags = state.flags
	var place := Place.create(state)
	place.shots_enabled = filmed
	add_child_autofree(place)
	await wait_process_frames(4)
	return place


func test_reduced_motion_and_headless_leave_the_original_narration_available() -> void:
	var place := await _place(false)
	assert_false(await LakeVision.play(place.story, "lac_du_lien"))
	place.shots_enabled = true
	Settings.values.set_switch("mouvements_reduits", true)
	assert_false(await LakeVision.play(place.story, "lac_du_lien"))
	assert_null(get_tree().root.get_node_or_null("VisionDuLac"))


func test_the_dream_uses_the_adult_figure_and_skip_restores_the_original_viewport() -> void:
	var place := await _place(true)
	var parent := place.get_viewport()
	var previous := parent.disable_3d
	var previous_process := place.process_mode
	LakeVision.play(place.story, "lac_du_lien")
	var vision := get_tree().root.get_node("VisionDuLac") as LakeVision
	vision.set_process(false)
	assert_true(parent.disable_3d)
	assert_eq(place.process_mode, Node.PROCESS_MODE_DISABLED, "les lumières du village ne concurrencent pas celles du rêve")
	assert_eq((vision.set_.figure as CharacterModel).id, "alma_adulte", "19 ans, sans révéler son nom à l'écran")
	assert_true(vision.view.own_world_3d)
	var figure := vision.set_.figure as CharacterModel
	var neck := PerformanceReach.point(figure.skeleton, DialoguePose.bone_of(figure.skeleton, "Neck"))
	var pendant := (vision.set_.key as Node3D).global_position
	assert_gt(neck.y - pendant.y, 0.04, "le pendentif reste sur la poitrine, jamais devant la bouche")
	assert_lt(neck.y - pendant.y, 0.16)
	await wait_process_frames(4)
	vision.seek(8.7)
	await wait_process_frames(3)
	vision.seek(8.7)
	assert_true(vision.camera.is_position_in_frustum((vision.set_.key as Node3D).global_position), "la moitié de clé est cadrée")
	var tap := InputEventScreenTouch.new()
	tap.pressed = true
	vision._unhandled_input(tap)
	assert_eq(parent.disable_3d, previous)
	assert_eq(place.process_mode, previous_process, "le village reprend son activité après le passage de la scène")
	await wait_process_frames(3)
	assert_false(is_instance_valid(vision))


func test_the_original_dream_description_is_still_the_2d_and_accessible_fallback() -> void:
	var steps := StoryCatalog.shared().scene("ch5_12_serment").steps
	for i in steps.size():
		if steps[i].get("evenement") == "vision3d":
			assert_eq(str(steps[i].id), "lac_du_lien")
			assert_true(StageDirection.covers(str(steps[i + 1].get("texte", ""))))
			assert_true("moitié de clé" in str(steps[i + 1].texte))
			assert_false("Sika" in str(steps[i + 1].texte), "le nom n'est pas révélé ici")
			return
	fail_test("le rêve ne doit pas rester seulement un paragraphe")


func test_the_dream_never_reveals_a_recognizable_frontal_face() -> void:
	var place := await _place(true)
	LakeVision.play(place.story, "lac_du_lien")
	var vision := get_tree().root.get_node("VisionDuLac") as LakeVision
	vision.set_process(false)
	for at: float in [0.0, 2.0, 4.5, 6.5, 8.0, 10.5]:
		vision.seek(at)
		await wait_process_frames(3)
		vision.seek(at)
		var figure := vision.set_.figure as CharacterModel
		var head := PerformanceReach.point(figure.skeleton, DialoguePose.bone_of(figure.skeleton, "Head")) + Vector3.UP * 0.08
		if vision.camera.is_position_in_frustum(head):
			var front := -figure.global_basis.z.normalized()
			var to_eye := (vision.camera.global_position - head).normalized()
			assert_lt(front.dot(to_eye), -0.25, "visage caché par le dos de la silhouette, à %.1f s" % at)
	vision.end()
	await wait_process_frames(3)
