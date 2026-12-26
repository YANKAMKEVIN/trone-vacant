extends GutTest
## Mise en scène des dialogues dans un lieu 3D ([DialogueStaging]) : plan large à la première
## réplique, champ-contrechamp coupé, visage cadré au-dessus du panneau, regard et posture des
## personnages, retour à la caméra d'exploration à la fin. Scène témoin : le défi d'Alma
## (prologue_01, appartements de l'Aube, fête), Alma posée face à Kamé.


func after_each() -> void:
	Settings.values.set_switch("mouvements_reduits", false)


func _place(flags: Dictionary = {"eclairage": "fete", "prologue.en_cours": true}) -> Place:
	var state := GameState.new()
	state.place = "appartements_aube"
	state.position = Vector3(0, 0, 5)
	state.flags = flags
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	# À l'arrivée, le nom du lieu reste seul avant la première réplique.
	if place.story.is_playing():
		await wait_until(func() -> bool: return place.story.panel.visible, 6.0)
	return place


func _skip_typing(place: Place) -> void:
	place.story.panel.tap()
	await wait_process_frames(1)


func _next_line(place: Place) -> void:
	place.story.panel.tap()
	place.story.panel.tap()
	await wait_process_frames(2)


func test_first_line_frames_both_children_then_reverse_shot_cuts_to_kame() -> void:
	var place := await _place()
	var staging := place.story.staging
	assert_not_null(staging, "la mise en scène 3D est branchée")
	assert_true(place.story.is_playing())
	assert_eq(str(staging.shot.get("plan", "")), "insert", "Alma parle d'abord : plan à deux écrit")
	assert_eq(str(staging.shot.get("qui", "")), "alma")
	assert_true(staging.camera.current, "la caméra du dialogue filme")
	await _skip_typing(place)
	await _next_line(place)
	assert_eq(str(staging.shot.get("qui", "")), "kame", "contrechamp sur Kamé qui répond")
	assert_eq(str(staging.shot.get("plan", "")), "epaule")
	assert_almost_eq(staging.camera.global_position, staging.shot.oeil as Vector3, Vector3.ONE * 0.03,
		"le changement de locuteur coupe net (au flottement près)")


func test_speaker_face_is_framed_above_the_panel() -> void:
	var place := await _place()
	var staging := place.story.staging
	await wait_seconds(1.0)  # la glissée d'entrée est finie
	var camera := staging.camera
	var face: Vector3 = staging.shot.face
	var aim := camera.global_position - camera.global_transform.basis.z
	var h := DialogueFrame.screen_height(camera.global_position, aim, camera.fov, face)
	assert_between(h, 0.0, 0.8, "le visage d'Alma est dans le haut de l'image (%.2f)" % h)


func test_alma_looks_at_kame_and_takes_her_mood() -> void:
	var place := await _place()
	var staging := place.story.staging
	var alma: Dictionary = staging.bodies.get("alma", {})
	assert_false(alma.is_empty(), "Alma est retrouvée parmi les personnages posés")
	var pose: DialoguePose = alma.get("pose")
	assert_not_null(pose, "son squelette reçoit la posture de dialogue")
	var kame_face := StagingCast.face_of(staging.bodies.kame, DialogueStaging.VOLUME_FACE)
	assert_almost_eq(pose.look_target, kame_face, Vector3.ONE * 0.12, "elle regarde Kamé")
	var joy := DialogueCut.posture_of("joie")
	assert_almost_eq((pose.goal.tete as Vector3).x, float(joy.tete.penche), 0.01,
		"la réplique « joie » relève la tête")
	assert_eq(String(alma.model.player.current_animation),
		String(alma.model.entry.clips.talk), "elle parle pendant sa réplique")


func test_end_of_scene_returns_to_the_exploration_camera() -> void:
	var place := await _place()
	var staging := place.story.staging
	var guard := 0
	while place.story.is_playing() and guard < 30:
		guard += 1
		await _next_line(place)
	assert_false(place.story.is_playing())
	await wait_seconds(1.0)
	assert_null(staging.camera, "la caméra du dialogue est rendue")
	assert_true(place.camera_rig.camera.current, "la caméra d'exploration reprend")
	var pose: DialoguePose = staging.bodies.alma.pose
	assert_eq(pose.look_target, Vector3.INF, "Alma ne fixe plus Kamé")


func test_reduced_motion_cuts_instead_of_gliding() -> void:
	Settings.values.set_switch("mouvements_reduits", true)
	var place := await _place()
	var staging := place.story.staging
	assert_true(staging.reduced_motion)
	assert_eq(staging.camera.global_position, staging.shot.oeil as Vector3, "même l'entrée est coupée")


func test_dialogue_pose_bows_the_head_forward() -> void:
	var holder := Node3D.new()
	add_child_autofree(holder)
	var alma := CharacterModel.create("alma")
	holder.add_child(alma)
	alma.player.pause()  # pose figée : seule la posture du dialogue bouge la tête
	var pose := DialoguePose.attach(alma.skeleton, alma)
	assert_not_null(pose)
	await wait_process_frames(3)
	var forward := -alma.global_transform.basis.z
	var before := pose.last_head_up.dot(forward)
	pose.set_posture({"tete": {"penche": 30.0}, "cou": {"penche": 20.0}})
	await wait_seconds(1.5)
	assert_gt(pose.last_head_up.dot(forward), before + 0.3, "le haut de la tête part vers l'avant")
	pose.release()
	await wait_seconds(2.5)
	assert_almost_eq(pose.last_head_up.dot(forward), before, 0.08, "la tête revient au repos")

func test_hidden_hero_is_never_taken_as_partner() -> void:
	# Bug de la planche des peaux : le héros caché restait proposé comme interlocuteur, et son
	# corps vide faisait planter le cadrage.
	var place := await _place()
	var staging := place.story.staging
	place.player.visible = false
	staging._on_started("essai")
	staging._on_line({"dit": "alma", "texte": "Bonjour."})
	assert_eq(str(staging.shot.get("qui", "")), "alma")
	assert_eq(str(staging.shot.get("plan", "")), "rapproche", "seule en scène : plan rapproché")


func test_tight_shot_gets_a_side_light_that_goes_out_with_the_scene() -> void:
	var place := await _place()
	var staging := place.story.staging
	var tier_before: String = Graphics.tier
	Graphics.tier = "haut"
	Settings.values.set_switch("mouvements_reduits", true)
	place.player.visible = false
	staging._on_started("essai")
	staging._on_line({"dit": "alma", "texte": "Bonjour."})
	assert_eq(str(staging.shot.get("plan", "")), "rapproche")
	var light: SpotLight3D = staging._key.light
	assert_true(light.visible, "plan serré : la lumière latérale est allumée")
	assert_gt(light.light_energy, 0.0)
	assert_false(light.shadow_enabled, "pas d'ombre portée (coût mobile)")
	var face: Vector3 = staging.shot.face
	assert_lt(light.global_position.distance_to(face), 2.5, "elle est près du visage")
	staging._on_finished("essai")
	assert_false(light.visible, "la scène finie, la lumière s'éteint (mouvements réduits : net)")
	Graphics.tier = tier_before


func test_wide_shot_has_no_side_light() -> void:
	var place := await _place()
	var staging := place.story.staging
	Graphics.tier = "haut"
	staging._on_started("large")
	staging._on_line({"dit": "alma", "texte": "De loin.", "plan": "large"})
	assert_eq(str(staging.shot.get("plan", "")), "large")
	var light: SpotLight3D = staging._key.light
	assert_false(light.visible, "plan large : pas de lumière latérale")


func test_tight_shots_keep_the_face_when_the_listener_stands_behind() -> void:
	var place := await _place()
	var staging := place.story.staging
	var body := StagingCast.find(place, place.story.cast, "alma")
	var frame: Node3D = body.frame
	var face := StagingCast.face_of(body, DialogueStaging.VOLUME_FACE)
	var listener := StagingCast.face_of(StagingCast.find(place, place.story.cast, "kame"),
		DialogueStaging.VOLUME_FACE)
	var away := face - listener
	away.y = 0.0
	frame.global_rotation.y = atan2(-away.x, -away.z)
	var before := frame.global_transform
	for kind: String in ["rapproche", "gros_plan", "epaule"]:
		staging._on_started("dos_" + kind)
		staging._on_line({"dit": "alma", "texte": "Je parle.", "plan": kind})
		var forward := -frame.global_transform.basis.z
		var toward_camera: Vector3 = staging.shot.oeil - face
		toward_camera.y = 0.0
		assert_gt(toward_camera.normalized().dot(forward.normalized()), 0.1,
			"%s : filmer le visage, pas le dos" % kind)
		assert_ne(str(staging.shot.plan), "epaule", "pas de fausse épaule derrière le locuteur")
		assert_eq(frame.global_transform, before, "la caméra ne déplace ni ne tourne l'acteur")


func test_insert_line_films_the_prop_then_the_speaker_comes_back() -> void:
	var place := await _place()
	var staging := place.story.staging
	Settings.values.set_switch("mouvements_reduits", true)
	place.player.visible = false
	staging._on_started("essai")
	staging._on_line({"dit": "alma", "texte": "Le coffre.", "plan": "insert", "objet": "coffre"})
	assert_eq(str(staging.shot.get("plan", "")), "insert", "plan d'insert posé")
	var found := DialogueInsert.focus(place.layout.data.get("props", []), "coffre")
	assert_eq(staging.camera.global_position, staging.shot.oeil as Vector3)
	assert_eq(staging.shot.oeil, DialogueInsert.pose(found.centre, float(found.hauteur),
		staging.shot.face as Vector3, staging.settings.plans.insert).oeil, "devant le coffre")
	staging._on_line({"dit": "alma", "texte": "Bonjour."})
	assert_eq(str(staging.shot.get("plan", "")), "rapproche", "on revient sur Alma")


func test_insert_on_an_unknown_prop_falls_back_to_a_close_shot() -> void:
	var place := await _place()
	var staging := place.story.staging
	place.player.visible = false
	staging._on_started("essai")
	staging._on_line({"dit": "alma", "texte": "Rien.", "plan": "insert", "objet": "absent"})
	assert_eq(str(staging.shot.get("plan", "")), "rapproche", "objet introuvable : plan rapproché")


func test_prologue_place_name_leaves_before_the_first_line() -> void:
	var state := GameState.new()
	state.place = "appartements_aube"
	state.position = Vector3(0, 0, 5)
	state.flags = {"eclairage": "fete", "prologue.en_cours": true}
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	var story := place.story
	assert_true(story.title.is_showing())
	assert_true(story.is_playing())
	assert_false(story.panel.visible, "le nom du lieu d'abord, sans réplique")
	await wait_until(func() -> bool: return story.panel.visible, 5.0)
	assert_almost_eq(story.title.modulate.a, 0.0, 0.01, "le nom est parti avant la première réplique")


func test_gate_shot_shows_the_two_guards_flanking_the_arch() -> void:
	var state := GameState.new()
	state.place = "jardins_fleuve"
	state.position = Vector3(0, 0, 10)
	state.flags = {"eclairage": "nuit", "prologue.en_cours": true}
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_until(func() -> bool: return place.story.panel.visible, 8.0)
	var staging := place.story.staging
	assert_eq(str(staging.shot.get("plan", "")), "insert", "« Halte ! » : on voit la porte, pas Kamé")
	var field: EncounterField = place.get_node("Rencontres")
	var figures: Array = field.guards[0].figures
	assert_eq(figures.size(), 2)
	assert_lt((figures[0] as Node3D).position.x, -0.5, "un soldat à gauche de l'arche")
	assert_gt((figures[1] as Node3D).position.x, 0.5, "l'autre à droite")
	var camera := staging.camera
	var aim := camera.global_position - camera.global_transform.basis.z
	for figure: Node3D in figures:
		var head := figure.global_position + Vector3.UP * 1.6
		var h := DialogueFrame.screen_height(camera.global_position, aim, camera.fov, head)
		assert_between(h, -0.4, 0.8, "la tête du soldat est au-dessus du panneau (%.2f)" % h)


## Une seule image la plus serrée par scène forte (le dernier mot de Nalé).
func test_nale_farewell_has_a_single_close_up() -> void:
	var tight := 0
	for step: Dictionary in StoryCatalog.shared().scene("prologue_07").steps:
		if step.has("dit"):
			assert_true(step.has("plan"), "chaque réplique a son plan écrit")
			tight += 1 if str(step.get("plan", "")) == "gros_plan" else 0
	assert_eq(tight, 1)


func test_opening_and_turn_keys_stage_the_line() -> void:
	var place := await _place()
	var staging := place.story.staging
	staging.show_opening({"oeil": [0.0, 2.0, 2.0], "vise": [0.0, 1.0, 0.0], "fov_deg": 40.0})
	assert_eq(str(staging.shot.get("plan", "")), "ouverture", "le nom du lieu a son plan")
	var body := StagingCast.find(place, place.story.cast, "alma")
	var frame: Node3D = body.frame
	var listener := StagingCast.face_of(StagingCast.find(place, place.story.cast, "kame"),
		DialogueStaging.VOLUME_FACE)
	(body.body as Node3D).global_rotation.y += PI
	staging._on_started("tourne")
	staging._on_line({"dit": "alma", "texte": "Toi.", "interlocuteur": "kame", "se_tourne": true})
	var forward := -frame.global_transform.basis.z
	var toward := listener - frame.global_position
	toward.y = 0.0
	assert_gt(forward.dot(toward.normalized()), 0.9, "se_tourne : Alma fait face à Kamé")


## Les soldats tiennent leur lance, puis courent à leurs places avant que le combat ne s'ouvre.
func test_gate_guards_hold_spears_and_run_to_their_combat_places() -> void:
	var state := GameState.new()
	state.place = "jardins_fleuve"
	state.position = Vector3(0, 0, 10)
	state.flags = {"eclairage": "nuit", "prologue.en_cours": true}
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_until(func() -> bool: return place.story.panel.visible, 8.0)
	var field: EncounterField = place.get_node("Rencontres")
	var figures: Array = field.guards[0].figures
	for figure: Node3D in figures:
		assert_not_null(figure.get_node_or_null("Lance"), "chaque soldat a sa lance")
	assert_false(field.running("soldats_porte"), "en faction tant qu'on n'a pas répondu")
	field.approach("soldats_porte")
	assert_true(field.running("soldats_porte"))
	# Bogue : la lance restait debout, talon au ras du sol, pendant la course (perche qui glisse).
	await wait_process_frames(3)
	var lift := deg_to_rad(float(ArmamentMesh.data().course.angle_deg))
	var strides: Array[float] = []
	for figure: Node3D in figures:
		var shaft := (figure.get_node("Lance") as Node3D).global_basis.y.normalized()
		assert_almost_eq(asin(shaft.y), lift, 0.02, "lance portée, inclinée")
		assert_gt(shaft.dot(-figure.global_basis.z.normalized()), 0.7, "pointe vers l'avant")
		var player := (figure.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer)
		strides.append(player.current_animation_position / player.current_animation_length)
	assert_almost_eq(absf(strides[0] - strides[1]), 0.5, 0.1, "pas du même pied")
	await wait_until(func() -> bool: return not field.running("soldats_porte"), 8.0)
	for figure: Node3D in figures:
		assert_almost_eq(figure.position, figure.get_meta("place_combat") as Vector3,
			Vector3.ONE * 0.05, "arrivé à sa place de combat")
	await wait_process_frames(2)
	for figure: Node3D in figures:
		assert_almost_eq((figure.get_node("Lance") as Node3D).global_basis.y.normalized(), Vector3.UP,
			Vector3.ONE * 0.01, "à l'arrêt, la lance se redresse")


func test_a_line_off_screen_stays_on_the_one_who_listens() -> void:
	var place := await _place()
	var staging := place.story.staging
	staging._on_line({"dit": "alma", "texte": "(À terre.)", "hors_champ": true})
	assert_eq(str(staging.shot.get("qui", "")), "kame", "on ne montre pas debout qui est dit à terre")
