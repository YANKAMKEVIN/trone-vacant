extends GutTest
## Jouer la sortie du combat et les retrouvailles dans les vrais corps, sans changer l'histoire.

var _flags: Dictionary
var _reduced: bool


func before_each() -> void:
	_flags = HeroNames.flags
	_reduced = Settings.values.switch("mouvements_reduits")


func after_each() -> void:
	HeroNames.flags = _flags
	Settings.values.set_switch("mouvements_reduits", _reduced)


func _place(start: String, filmed: bool = false) -> Place:
	var state := Boot.debug_state(start)
	ChapterCards.mark_seen(state.flags)
	state.flags["recit.ch5_11_massamba"] = true
	state.flags["recit.ch5_12_serment"] = true
	state.flags.erase(StoryRunner.RESUME_FLAG)
	HeroNames.flags = state.flags
	var place := Place.create(state)
	place.shots_enabled = filmed
	add_child_autofree(place)
	await wait_physics_frames(4)
	return place


func test_reloading_the_judgment_restores_massambas_wounded_body_without_replaying_victory() -> void:
	var state := Boot.debug_state("chapitre5_epilogue")
	HeroNames.flags = state.flags
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(5)
	place.story.panel.tap()
	place.story.panel.tap()
	assert_true(place.story.choices.visible)
	var loaded := GameState.from_dict(JSON.parse_string(JSON.stringify(state.to_dict())))
	HeroNames.flags = loaded.flags
	var resumed := Place.create(loaded)
	resumed.shots_enabled = true
	add_child_autofree(resumed)
	await wait_physics_frames(6)
	var take := resumed.get_node("Interpretation") as ScenePerformance
	assert_false(take.playing)
	assert_null(take.camera)
	assert_true(resumed.story.choices.visible, "on reprend le jugement, pas l'arrivée des gardes")
	assert_gt(float(take.actors.massamba.pose.last_hip_drop), 0.04)
	assert_eq(int(loaded.flags.get("acte.hautes_savanes.massamba_vaincu", 0)), 1)
	assert_false(loaded.flags.has("ch5.massamba"), "aucun choix fait par la restauration du corps")


func test_skip_and_full_playback_leave_the_same_reunion_tableau() -> void:
	var place := await _place("chapitre5_retour", true)
	place.story.staging._on_started("ch5_12_serment")
	# Lancer sans attendre permet de passer le film comme un joueur.
	ScenePerformance.play(place.story, "retrouvailles_issa")
	var take := place.get_node("Interpretation") as ScenePerformance
	assert_true(take.playing)
	var issa := place.story.cast.member("serment_issa")
	assert_almost_eq(issa.position.z, 7.8, 0.01)
	take._process(3.8)
	assert_almost_eq(issa.position.z, 5.05, 0.01, "Issa rejoint sa grand-mère")
	assert_false((take.actors.assiatou.pose as PerformancePose).angles.is_empty())
	var tap := InputEventScreenTouch.new()
	tap.pressed = true
	take._unhandled_input(tap)
	assert_false(take.playing)
	var final := issa.position
	take._apply(float(take.spec.duree))
	assert_eq(issa.position, final, "passer rejoint le tableau final exact")
	assert_false(place.state.flags.get("chapitre5.fini", false), "aucun serment ou choix changé par le geste")


func test_reduced_motion_settles_without_a_camera_or_a_wait() -> void:
	var place := await _place("chapitre5_retour", true)
	Settings.values.set_switch("mouvements_reduits", true)
	await ScenePerformance.play(place.story, "retrouvailles_issa")
	var take := place.get_node("Interpretation") as ScenePerformance
	assert_false(take.playing)
	assert_null(take.camera)
	assert_almost_eq(place.story.cast.member("serment_issa").position.z, 5.05, 0.01)


func test_defeated_massamba_keeps_his_posture_during_the_choice() -> void:
	var place := await _place("chapitre5_massamba")
	place.state.flags["combat.massamba"] = true
	await ScenePerformance.play(place.story, "massamba_defaite")
	var model: CharacterModel = StagingCast.find(place, place.story.cast, "massamba").model
	assert_true(model.has_meta("garde_pose"))
	place.story.staging._on_started("ch5_11_massamba")
	place.story.staging._on_line({"dit": "massamba", "texte": "Alors ?"})
	assert_eq(str(model.player.current_animation), str(model.entry.clips.idle), "pas de bavardage gesticulé après la défaite")
	assert_eq(str(place.story.staging.shot.qui), "massamba")
	assert_false((place.get_node("Interpretation").actors.massamba.pose as PerformancePose).angles.is_empty())


func test_assiatous_crouch_lowers_the_body_without_lifting_the_supporting_foot() -> void:
	var model := CharacterModel.create("assiatou")
	add_child_autofree(model)
	model.play("idle")
	await wait_process_frames(4)
	model.player.pause()
	if model.life != null: model.life.external = 0.0
	var skel := model.skeleton
	var hips := DialoguePose.bone_of(skel, "Hips")
	var standing := (skel.global_transform * skel.get_bone_global_pose(hips).origin).y
	var pose := PerformancePose.attach(model)
	pose.angles = DataFile.load_dict(ScenePerformance.PATH).scenes.retrouvailles_issa.poses.accueil
	await wait_process_frames(3)
	# Les poses ne se relisent pas hors SkeletonModifier ; l'erreur est mesurée dans le correcteur.
	assert_lt(pose.last_foot_error, 0.003, "le pied d'appui ne flotte pas")
	assert_gt(pose.last_hip_drop, 0.10, "le bassin descend réellement avec les jambes")
	assert_gt(pose.last_face.y, 0.5, "la caméra retrouve le visage abaissé")
	assert_gt(standing, 0.0)


func test_the_rooftop_has_a_savannah_below_it_instead_of_an_empty_horizon() -> void:
	var data := RoomLayout.load_place("toit_tour").data
	var far := FarLayout.for_place(data)
	assert_false(far.is_empty())
	assert_false(far.reperes, "pas de second Grenier dupliqué dans le paysage")
	assert_gt(float(far.altitude), FarLayout.relief(far.region, far.origine) + 10.0, "la plaine reste sous la tour")


func test_composed_shots_keep_the_performed_faces_inside_the_image() -> void:
	for pair in [["chapitre5_massamba", "massamba_defaite"], ["chapitre5_retour", "retrouvailles_issa"]]:
		var place := await _place(pair[0], true)
		ScenePerformance.play(place.story, pair[1])
		var take := place.get_node("Interpretation") as ScenePerformance
		take.set_process(false)
		var time := 0.0
		for shot: Dictionary in take.spec.plans:
			take._apply(time + float(shot.duree) * 0.5)
			await wait_process_frames(4)
			for who: String in take.actors:
				var body := StagingCast.find(place, place.story.cast, who)
				var face := StagingCast.face_of(body, DialogueStaging.VOLUME_FACE)
				var camera := take.camera
				assert_false(camera.is_position_behind(face), who)
				assert_true(camera.is_position_in_frustum(face), who)
				var aim := camera.global_position - camera.global_basis.z
				var y := DialogueFrame.screen_height(camera.global_position, aim, camera.fov, face)
				assert_between(y, -0.75, 0.80, "%s / plan %s : visage posé dans le cadre" % [who, take.beat])
			time += float(shot.duree)
		take.settle()


func test_the_wounded_hands_stay_in_front_of_the_body_instead_of_behind_his_back() -> void:
	var model := CharacterModel.create("massamba_combat")
	add_child_autofree(model)
	model.play("idle")
	if model.life != null: model.life.external = 0.0
	await wait_process_frames(4)
	var pose := PerformancePose.attach(model)
	pose.angles = DataFile.load_dict(ScenePerformance.PATH).scenes.massamba_defaite.poses.reprend_souffle
	await wait_process_frames(4)
	assert_true(pose.last_hands.has("Left"))
	assert_true(pose.last_hands.has("Right"))
	if not pose.last_hands.has("Left") or not pose.last_hands.has("Right"): return
	assert_lt((pose.last_hands.Left as Vector3).z, -0.1, "main gauche ramenée devant le buste")
	assert_lt((pose.last_hands.Right as Vector3).z, -0.1, "main droite devant la jambe d’appui")
	assert_gt((pose.last_hands.Left as Vector3).y, (pose.last_hands.Right as Vector3).y, "buste et appui ont deux hauteurs distinctes")


func test_the_ceremony_keeps_its_cast_without_workers_crossing_the_portraits() -> void:
	var place := await _place("chapitre5_retour")
	place.life.choose(Vector2(2, 7.5))
	assert_true(place.story.cast.shows("assiatou"))
	assert_true(place.story.cast.shows("issa"))
	assert_eq(place.life.people.filter(func(p: Dictionary) -> bool: return p.body.visible).size(), 0)
	place.state.flags["ch5.etape"] = "fin"
	place.life.choose(Vector2(2, 7.5))
	assert_gt(place.life.people.filter(func(p: Dictionary) -> bool: return p.body.visible).size(), 0,
		"la vie ambiante reprend après la cérémonie")


func test_resuming_after_the_victory_does_not_replay_the_guards_arrival() -> void:
	var place := await _place("chapitre5_epilogue", true)
	assert_true(SceneOpening.of(place, "ch5_11_massamba").is_empty(), "aucun faux retour des gardes après victoire")
	place.state.flags.erase("combat.massamba")
	assert_false(SceneOpening.of(place, "ch5_11_massamba").is_empty(), "le vrai défi conserve son ouverture")


func test_reunion_contacts_reach_the_child_without_stretching_the_arms() -> void:
	var place := await _place("chapitre5_retour", true)
	ScenePerformance.play(place.story, "retrouvailles_issa")
	var take := place.get_node("Interpretation") as ScenePerformance
	take.set_process(false)
	take._apply(4.2)
	await wait_process_frames(16)
	var mother := take.actors.assiatou.pose as PerformancePose
	for side: String in ["Left", "Right"]:
		assert_true(mother.last_contact_error.has(side))
		assert_lt(float(mother.last_contact_error.get(side, INF)), 0.035, side + " au contact de l'épaule")
		var shoulder: Vector3 = mother.last_points[side + "Arm"]
		var elbow: Vector3 = mother.last_points[side + "ForeArm"]
		var hand: Vector3 = mother.last_points[side + "Hand"]
		var flex := 180.0 - rad_to_deg((shoulder - elbow).angle_to(hand - elbow))
		assert_gt(flex, 20.0, side + " : coude souple, pas de bras verrouillé")
	var child := take.actors.issa.pose as PerformancePose
	for side: String in ["Left", "Right"]:
		assert_lt(float(child.last_contact_error.get(side, INF)), 0.04, "Issa répond au geste, main " + side)
	assert_lt(child.last_foot_error, 0.003)
	assert_lt(mother.last_foot_error, 0.003)
	assert_lt(mother.last_gaze_error, 10.0, "Assiatou regarde Issa quand elle s'abaisse")
	take.settle()


func test_the_walk_clock_follows_the_movement_instead_of_sliding_at_constant_pace() -> void:
	var place := await _place("chapitre5_retour", true)
	ScenePerformance.play(place.story, "retrouvailles_issa")
	var take := place.get_node("Interpretation") as ScenePerformance
	take.set_process(false)
	take._apply(0.3)
	var slow: float = take.actors.issa.model.player.speed_scale
	take._apply(1.3)
	var fast: float = take.actors.issa.model.player.speed_scale
	assert_gt(fast, slow, "la foulée accélère avec le déplacement")
	take._apply(4.2)
	assert_eq(str(take.actors.issa.model.player.current_animation), str(take.actors.issa.model.entry.clips.idle))
	assert_almost_eq(float(take.actors.issa.model.player.speed_scale), 1.0, 0.001)
	take.settle()


func test_the_wounded_portrait_tracks_the_actual_face_and_keeps_both_hands_in_frame() -> void:
	var place := await _place("chapitre5_epilogue", true)
	ScenePerformance.play(place.story, "massamba_defaite")
	var take := place.get_node("Interpretation") as ScenePerformance
	take.set_process(false)
	take._apply(2.5)
	await wait_process_frames(16)
	take._apply(2.5)
	var pose := take.actors.massamba.pose as PerformancePose
	var y := take.camera.unproject_position(pose.last_face).y / get_viewport().get_visible_rect().size.y
	assert_between(y, 0.28, 0.55, "le visage abaissé reste au centre du portrait")
	for side: String in ["Left", "Right"]:
		assert_true(take.camera.is_position_in_frustum(pose.last_points[side + "Hand"]), "la main " + side + " raconte aussi la blessure")
	take.settle()


func test_the_first_after_battle_frame_does_not_restore_a_healthy_body() -> void:
	var place := await _place("chapitre5_epilogue", true)
	ScenePerformance.play(place.story, "massamba_defaite")
	var take := place.get_node("Interpretation") as ScenePerformance
	take.set_process(false)
	await wait_process_frames(4)
	var pose := take.actors.massamba.pose as PerformancePose
	assert_gt(pose.last_hip_drop, 0.04, "Massamba est déjà blessé au raccord, avant toute nouvelle animation")
	assert_lt(pose.last_hands.Left.z, -0.02, "la main reste devant le corps dès l'entrée")
	take.settle()
