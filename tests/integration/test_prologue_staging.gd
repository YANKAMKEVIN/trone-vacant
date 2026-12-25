extends GutTest
## À la porte du fleuve, la sentinelle parle avec son corps déjà présent dans le monde.

var _flags: Dictionary
var _reduced: bool


func before_each() -> void:
	_flags = HeroNames.flags
	_reduced = Settings.values.switch("mouvements_reduits")
	Settings.values.set_switch("mouvements_reduits", false)


func after_each() -> void:
	HeroNames.flags = _flags
	Settings.values.set_switch("mouvements_reduits", _reduced)


func test_found_children_and_nale_have_their_bodies_only_after_the_discovery() -> void:
	var state := Boot.debug_state("prologue")
	state.flags["recit.prologue_01"] = true
	state.flags["prologue.manche"] = 1
	ChapterCards.mark_seen(state.flags)
	HeroNames.flags = state.flags
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(5)
	assert_false(place.story.cast.shows("nale"), "aucune mère à traverser pendant la recherche")
	var map := MapLayout2D.load_place("appartements_aube")
	var painted := map.place_actors(StoryCatalog.actors(map.id))
	assert_false(painted.any(func(actor: Dictionary) -> bool: return actor.id == "nale_ajuste"),
		"la distribution 3D ne rajoute aucun corps sur la carte 2D")
	assert_false(place.story.cast.member("alma_trouvee_coffre").visible)
	assert_true(place.story.play("prologue_01_coffre"))
	assert_true(place.story.cast.member("alma_trouvee_coffre").visible)
	assert_eq(place.story.staging.shot.get("qui", ""), "alma", "on ne filme plus Kamé quand Alma parle")
	place.story._end(false)
	assert_false(place.story.cast.member("alma_trouvee_coffre").visible)
	assert_true(place.story.play("prologue_01_lit"))
	assert_true(place.story.cast.shows("nale"), "la troisième découverte fait venir Nalé")
	place.story.panel.tap()
	place.story.panel.tap()
	assert_eq(place.story.staging.shot.get("qui", ""), "nale")
	place.story._end(false)
	assert_false(place.story.cast.shows("nale"))


func test_essomba_walks_to_the_door_and_resumes_from_his_saved_position() -> void:
	var state := Boot.debug_state("prologue")
	state.place = "salle_du_trone"
	state.position = Vector3(-5.2, 0, 1)
	ChapterCards.mark_seen(state.flags)
	HeroNames.flags = state.flags
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(5)
	var body := place.story.cast.member("essomba_fete")
	var start := body.position
	CastWalk3D.run(place, {"id": "essomba_fete", "vers": [0, 8.6], "vitesse": 2.4})
	var motion := place.get_node("Marche_essomba_fete") as CastWalk3D
	motion.set_process(false)
	motion._process(1.0)
	assert_gt(body.position.z, start.z + 1.0, "la marche ne reste plus une attente immobile")
	assert_almost_eq(body.position.y, place.layout.ground_y(body.position.x, body.position.z), 0.001)
	var at := body.position
	var loaded := GameState.from_dict(JSON.parse_string(JSON.stringify(state.to_dict())))
	HeroNames.flags = loaded.flags
	var resumed := Place.create(loaded)
	resumed.child_entered_tree.connect(func(node: Node) -> void:
		if node is CastWalk3D: node.process_mode = Node.PROCESS_MODE_DISABLED)
	add_child_autofree(resumed)
	# Vérifier la restauration avant la première image de déplacement supplémentaire.
	await wait_physics_frames(4)
	var restored := resumed.get_node("Marche_essomba_fete") as CastWalk3D
	restored.set_process(false)
	assert_almost_eq(restored.body.position.z, at.z, 0.001, "on ne repart pas du centre de la salle")
	restored._process(10.0)
	assert_almost_eq(restored.body.position.z, 8.6, 0.001)
	CastWalk3D.forget(resumed.story, "prologue_03")
	assert_false(loaded.flags.has(CastWalk3D.RESUME_FLAG))


func test_the_king_falls_offscreen_without_any_strike_being_played() -> void:
	var state := Boot.debug_state("prologue")
	state.place = "salle_du_trone"
	state.position = Vector3(-5.2, 0, 1)
	state.flags["eclairage"] = "nuit"
	ChapterCards.mark_seen(state.flags)
	HeroNames.flags = state.flags
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(5)
	place.shots_enabled = true
	ScenePerformance.play(place.story, "roi_hors_champ")
	var take := place.get_node("Interpretation") as ScenePerformance
	take.set_process(false)
	assert_eq(take.actors.size(), 2)
	var essomba: Node3D = take.actors.essomba.body
	assert_not_null(essomba.find_child("Arme_sabre", true, false), "une vraie arme liée à la main")
	take._apply(1.5)
	await wait_physics_frames(3)
	for who: String in take.actors:
		var face: Vector3 = take.actors[who].pose.last_face
		assert_false(take.camera.is_position_in_frustum(face), "le coup reste hors champ : " + who)
	assert_eq(str(take.actors.ndoumbe.model.player.assigned_animation), "combat/chute")
	place.story.staging._talk_until["ndoumbe"] = 0.0
	place.story.staging._process(0.1)
	assert_eq(str(take.actors.ndoumbe.model.player.assigned_animation), "combat/chute",
		"la fin du bavardage ne remet pas le roi debout")
	assert_ne(str(take.actors.essomba.model.player.assigned_animation), "combat/frappe_sabre")
	take._apply(3.2)
	await wait_physics_frames(3)
	take._apply(3.2)
	var fallen: Vector3 = take.actors.ndoumbe.pose.last_face
	assert_lt(fallen.y, 0.9, "le roi ne reste pas debout après la menace")
	var royal_pose := take.actors.ndoumbe.pose as PerformancePose
	for side: String in ["Left", "Right"]:
		assert_lt(float(royal_pose.last_contact_error[side]), 0.08, "le bras atteint son repos sans étirement : " + side)
		assert_lt((royal_pose.last_points[side + "Hand"] as Vector3).y, 0.5, "la main repose près du sol : " + side)
	assert_true(take.camera.is_position_in_frustum(fallen), "le plan final montre la conséquence")
	take.settle()
	assert_false(place.state.flags.get("recit.prologue_06", false), "la prise ne valide pas l'histoire à la place du récit")
	var direction: Dictionary = place.story.catalog.scene("prologue_06").steps.filter(
		func(step: Dictionary) -> bool: return step.has("cible_visuelle"))[0]
	place.story.cast.refresh()
	place.story.staging._on_line(direction)
	assert_eq(place.story.staging.shot.get("qui", ""), "awa", "la témoin annoncée est réellement montrée")
	assert_null(place.story.staging._voice, "une didascalie ne fait parler aucune bouche")


func test_a_saved_tableau_restores_without_replaying_the_film_or_the_dialogue() -> void:
	var state := Boot.debug_state("prologue")
	state.place = "salle_du_trone"
	state.position = Vector3(-5.2, 0, 1)
	state.flags["eclairage"] = "nuit"
	ChapterCards.mark_seen(state.flags)
	HeroNames.flags = state.flags
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(5)
	for line in 2:
		place.story.panel.tap()
		place.story.panel.tap()
		place.story._process(2.1)
	var text := str(place.story.runner.current().get("texte", ""))
	assert_true(text.begins_with("(De l'autre côté"), "la vraie scène a passé sa prise")
	assert_eq(str(state.flags[ScenePerformance.TABLEAU_FLAG].prise), "roi_hors_champ")
	var loaded := GameState.from_dict(JSON.parse_string(JSON.stringify(state.to_dict())))
	HeroNames.flags = loaded.flags
	var resumed := Place.create(loaded)
	resumed.shots_enabled = true
	add_child_autofree(resumed)
	await wait_physics_frames(6)
	var take := resumed.get_node("Interpretation") as ScenePerformance
	assert_false(take.playing, "pas de second film à la reprise")
	assert_null(take.camera)
	assert_eq(str(resumed.story.runner.current().get("texte", "")), text)
	assert_lt(float(take.actors.ndoumbe.pose.last_face.y), 0.9, "le roi reste tombé après la sauvegarde")
	resumed.story._end(false)
	assert_false(loaded.flags.has(ScenePerformance.TABLEAU_FLAG), "l'état visuel temporaire part avec la scène")


func test_the_guard_is_filmed_without_a_duplicate_and_disappears_after_the_fight() -> void:
	var state := Boot.debug_state("prologue")
	state.place = "jardins_fleuve"
	state.position = Vector3(0, 0, 10)
	state.flags["eclairage"] = "nuit"
	ChapterCards.mark_seen(state.flags)
	HeroNames.flags = state.flags
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(5)
	var field := place.get_node("Rencontres") as EncounterField
	assert_eq(field.guards.size(), 1)
	var guards: Array = field.guards[0].figures
	assert_eq(guards.size(), 2, "les deux vrais adversaires, aucun troisième soldat de dialogue")
	var body := StagingCast.find(place, place.story.cast, "soldat_lance")
	assert_false(body.is_empty())
	assert_ne(body.frame, place.player.model)
	assert_true(StagingCast.visible_ids(place, place.story.cast).has("soldat_lance"))
	place.story.staging._on_line({"dit": "soldat_lance", "texte": "Halte !", "humeur": "colere"})
	assert_eq(place.story.staging.shot.get("qui", ""), "soldat_lance")
	for guard: Node3D in guards: guard.visible = false
	assert_true(StagingCast.find(place, place.story.cast, "soldat_lance").is_empty(),
		"on ne filme pas les doublures cachées pendant le combat")
	assert_false(StagingCast.visible_ids(place, place.story.cast).has("soldat_lance"))
	for guard: Node3D in guards: guard.queue_free()
	field.guards.clear()
	await wait_process_frames(2)
	assert_true(place.story.staging._body("soldat_lance").is_empty(), "aucun acteur libéré repris après combat")
	place.story.staging._on_line({"dit": "fatou", "texte": "Courez !"})
	assert_eq(place.story.staging.shot.get("qui", ""), "fatou", "le dialogue reprend après le retrait des soldats")
	place.story.staging._on_finished("prologue_08")
	assert_true(place.story.staging._talk_until.is_empty(), "fin de scène sans référence au soldat détruit")


func test_nales_last_words_are_restrained_and_her_last_breath_precedes_the_announcement() -> void:
	var scene := StoryCatalog.shared().scene("prologue_07")
	var death := -1
	var announcement := -1
	for i in scene.steps.size():
		var step: Dictionary = scene.steps[i]
		if step.get("dit") == "nale": assert_eq(str(step.get("geste", "absent")), "")
		if step.get("id") == "nale_dernier_souffle": death = i
		if step.get("dit") == "fatou": announcement = i
	assert_gt(death, 0)
	assert_gt(announcement, death)
	var state := Boot.debug_state("prologue")
	state.flags.merge({"eclairage": "nuit", "recit.prologue_04": true, "recit.prologue_06": true}, true)
	state.position = Vector3(0, 0, -3)
	ChapterCards.mark_seen(state.flags)
	HeroNames.flags = state.flags
	var place := Place.create(state)
	add_child_autofree(place)
	place.story.set_process(false)
	place.story.set_physics_process(false)
	await wait_physics_frames(4)
	await ScenePerformance.play(place.story, "nale_dernier_souffle")
	await wait_physics_frames(3)
	var take := place.get_node("Interpretation") as ScenePerformance
	var model: CharacterModel = take.actors.nale.model
	assert_true(model.has_meta("garde_pose"))
	assert_false(model.player.is_playing(), "le corps ne se relève pas pour la prochaine réplique")
	assert_lt((take.actors.nale.pose as PerformancePose).last_face.y, 0.9, "le visage est bien au sol")
	assert_almost_eq(FaceLife.of(model).closed_lids,1.0,.01,"les yeux restent fermés après le dernier souffle")
	assert_eq(place.story.cast.members.filter(func(m: Dictionary) -> bool:
		return m.who == "fatou" and (m.body as Node3D).visible).size(), 1)
	assert_has(take.witnesses, "kame", "Kamé réagit sans créer un double de son corps")
