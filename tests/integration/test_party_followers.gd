extends GutTest
## Les compagnons suivent le héros en exploration ([PartyFollowers]).

const DT: float = 1.0 / 60.0


func _state(active: Array[String]) -> GameState:
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/banc_foyer.json"))
	state.party.active = active
	state.party.chief = "kame"
	return state


func _place(state: GameState) -> Place:
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	return place


func test_companions_list_skips_the_chief_and_models_without_body() -> void:
	var party := PartyState.new()
	party.chief = "kame"
	party.active = ["kame", "alma", "fatou", "tidiane"] as Array[String]
	var fighters := BattleCatalog.shared().fighters
	assert_eq(PartyFollowers.companions(party, fighters, 2), ["alma", "fatou"] as Array[String])
	party.active = ["kame"] as Array[String]
	assert_eq(PartyFollowers.companions(party, fighters, 2), [] as Array[String])


func test_hero_alone_has_no_followers() -> void:
	var place: Place = await _place(_state(["kame"] as Array[String]))
	assert_null(place.followers)


func test_companions_walk_behind_the_hero_and_stop_with_him() -> void:
	var place: Place = await _place(_state(["kame", "alma", "fatou"] as Array[String]))
	assert_not_null(place.followers)
	assert_eq(place.followers.followers.size(), 2, "Alma et Fatou")
	var hero := place.player
	# Le héros arrive tourné de côté, puis part droit devant : ses compagnons doivent se tourner.
	hero.set_facing(2.4)
	place.followers.snap()
	var start := hero.global_position
	hero.forced_input = Vector2(0, 1)
	await wait_seconds(1.6)
	hero.forced_input = Vector2.ZERO
	# Le héros finit sa course sur l'arrêt joué (0,65 s), puis ses compagnons le rejoignent.
	await wait_seconds(2.2)
	var moved := hero.global_position.distance_to(start)
	assert_true(moved > 1.0, "le héros a avancé de %.1f m" % moved)
	for rank in 2:
		var f: Dictionary = place.followers.followers[rank]
		var body: Node3D = f.body
		var distance := Vector2(body.global_position.x - hero.global_position.x,
			body.global_position.z - hero.global_position.z).length()
		# Dans ses pas, ou décalé sur le côté pour ne pas le cacher à la caméra.
		var trail := place.followers.trail
		var expected := trail.gap * (rank + 1)
		var aside := Vector2(expected, trail.view_gap).length()
		assert_between(distance, expected - 0.6, aside + 0.6, "%s à %.1f m" % [f.id, distance])
		assert_eq(f.gait, "idle", "%s s'arrête avec lui" % f.id)
		# Regarde où va le héros (bug vu sur la capture : Sika marchait à reculons).
		var gap := absf(wrapf(float(f.yaw) - hero.facing, -PI, PI))
		assert_true(gap < 0.3, "%s regarde dans le sens de la marche (écart %.2f rad, yaw %.2f, héros %.2f)" % [f.id, gap, f.yaw, hero.facing])


func test_followers_vanish_with_the_hero() -> void:
	var place: Place = await _place(_state(["kame", "alma"] as Array[String]))
	place.player.visible = false
	await wait_physics_frames(2)
	assert_false(place.followers.visible, "combat sur place : ils s'effacent aussi")


func test_followers_catch_up_after_a_teleport() -> void:
	var place: Place = await _place(_state(["kame", "alma"] as Array[String]))
	place.player.global_position += Vector3(0, 0, -20)
	await wait_physics_frames(3)
	var body: Node3D = place.followers.followers[0].body
	assert_true(body.global_position.distance_to(place.player.global_position) < 2.5,
		"reprend sa place sans traverser la carte")


func test_hero_turning_back_does_not_walk_through_companions() -> void:
	# Vu sur la capture : le héros arrive tourné, repart dans l'autre sens et traverse Sika.
	var place: Place = await _place(_state(["kame", "alma"] as Array[String]))
	var hero := place.player
	hero.set_facing(PI)
	place.followers.snap()
	hero.forced_input = Vector2(0, 1)
	var closest := INF
	for i in 150:
		await wait_physics_frames(1)
		var body: Node3D = place.followers.followers[0].body
		closest = minf(closest, Vector2(body.global_position.x - hero.global_position.x,
			body.global_position.z - hero.global_position.z).length())
	assert_true(closest > 0.4, "le compagnon s'écarte (au plus près %.2f m)" % closest)


func test_recruited_companion_is_present_for_the_next_line_without_a_reload() -> void:
	var place: Place = await _place(_state(["kame", "ndeye"] as Array[String]))
	var previous: Node3D = place.followers.followers[0].body
	place.story.catalog = StoryCatalog.new()
	place.story.catalog._scenes["qa_recrutement"] = StoryScene.from_data({
		"id": "qa_recrutement", "etapes": [
			{"evenement": "rejoint", "combattant": "coumba"},
			{"dit": "coumba", "texte": "Je viens."}]})
	assert_true(place.story.play("qa_recrutement"))
	await wait_process_frames(3)
	assert_eq(place.followers.followers.size(), 2, "Coumba rejoint aussi l’exploration")
	var body := StagingCast.find(place, place.story.cast, "coumba")
	assert_false(body.is_empty(), "son vrai corps existe pour sa prochaine réplique")
	assert_eq(str(place.story.staging.shot.get("qui", "")), "coumba",
		"on filme celle qui parle, sans attendre un changement de carte")
	assert_same(place.followers.followers[0].body, previous,
		"Ndèye garde son corps et sa position de suivi")


func test_first_recruitment_creates_followers_and_departure_removes_them() -> void:
	var place: Place = await _place(_state(["kame"] as Array[String]))
	place.story.catalog = StoryCatalog.new()
	place.story.catalog._scenes["qa_arrivee_depart"] = StoryScene.from_data({
		"id": "qa_arrivee_depart", "etapes": [
			{"evenement": "rejoint", "combattant": "coumba"},
			{"dit": "coumba", "texte": "Je viens."},
			{"evenement": "quitte", "combattant": "coumba"},
			{"dit": "kame", "texte": "À bientôt."}]})
	place.story.play("qa_arrivee_depart")
	await wait_process_frames(3)
	assert_not_null(place.followers, "le héros était seul dans ce lieu")
	if place.followers == null: return
	assert_eq(place.followers.followers.size(), 1)
	var departed: Node3D = place.followers.followers[0].body
	place.story.panel.tap()
	place.story.panel.tap()
	await wait_process_frames(3)
	assert_eq(place.followers.followers.size(), 0)
	assert_false(is_instance_valid(departed), "le compagnon parti ne reste pas dans le décor")


func test_a_speaking_fourth_companion_gets_a_body_and_the_party_order_returns_afterwards() -> void:
	var flags := HeroNames.flags
	var place := await _place(_state(["kame", "alma", "fatou", "tamo"] as Array[String]))
	var follower: Node3D = place.followers.followers[0].body
	var at := follower.global_position
	var scene := StoryScene.new()
	scene.id = "qa_compagnons_parlants"
	scene.steps.assign([{"dit":"tamo", "texte":"Les vallées l’ont vu."}])
	place.story.runner = StoryRunner.new(scene, place.state.flags)
	place.story.scene_started.emit(scene.id)
	for who in ["tamo", "fatou", "tamo"]:
		place.story.line_presented.emit({"dit":who, "texte":"Je suis ici.", "cible_visuelle":""})
		assert_eq(place.followers.followers.size(), 2, "la limite des suiveurs est conservée")
		assert_false(StagingCast.find(place, place.story.cast, who).is_empty(), "%s a son corps parlant" % who)
		assert_eq(place.story.staging.shot.get("qui", ""), who, "la caméra filme le locuteur")
		assert_eq(place.story.staging.shot.get("plan", ""), "rapproche", "le nouveau locuteur est lisible")
		assert_eq(place.story.staging._glide, 0.0, "coupe sur le locuteur, sans apparition dans la glissée")
		assert_eq(place.followers.followers[0].body, follower, "le compagnon déjà présent reste le même")
		assert_eq(follower.global_position, at, "il ne se téléporte pas pendant le changement")
	place.story.scene_finished.emit(scene.id)
	assert_eq(place.followers.followers.map(func(f: Dictionary) -> String: return str(f.id)), ["alma", "fatou"])
	place.story.scene_started.emit(scene.id)
	place.story.line_presented.emit({"dit":"tamo", "texte":"Je suis ici.", "plan":"large"})
	assert_eq(place.story.staging.shot.get("plan", ""), "large", "un plan explicite reste respecté")
	place.story.scene_finished.emit(scene.id)
	HeroNames.flags = flags


func test_a_reserve_companion_can_speak_without_changing_the_combat_party() -> void:
	var state := _state(["kame", "alma", "fatou"] as Array[String])
	state.party.reserve = ["tamo"] as Array[String]
	var active := state.party.active.duplicate()
	var reserve := state.party.reserve.duplicate()
	var place := await _place(state)
	assert_true(PartyFollowers.focus_in(place, "tamo"))
	assert_false(StagingCast.find(place, place.story.cast, "tamo").is_empty())
	assert_eq(state.party.active, active, "le dialogue ne remplace aucun combattant actif")
	assert_eq(state.party.reserve, reserve, "le recrutement et la réserve restent intacts")
	PartyFollowers.focus_in(place, "")
	assert_eq(place.followers.followers.map(func(f: Dictionary) -> String: return str(f.id)), ["alma", "fatou"])
	var alone := _state(["kame"] as Array[String])
	alone.party.reserve = ["tamo"] as Array[String]
	var solo := await _place(alone)
	assert_eq(solo.followers.followers.size(), 0, "la réserve ne suit pas en exploration")
	assert_true(PartyFollowers.focus_in(solo, "tamo"))
	assert_eq(solo.followers.followers.size(), 1)
	PartyFollowers.focus_in(solo, "")
	assert_eq(solo.followers.followers.size(), 0, "le héros repart seul")


func test_a_close_shot_avoids_another_companions_animated_head() -> void:
	var flags := HeroNames.flags
	var place := await _place(_state(["kame", "alma", "fatou", "tamo"] as Array[String]))
	var staging := place.story.staging
	staging._on_started("qa_tete")
	staging._on_line({"dit":"tamo", "texte":"Les vallées l’ont vu."})
	var pose := staging.shot.duplicate()
	var other := StagingCast.find(place, place.story.cast, "alma")
	var follower: Node3D = place.followers.followers[0].body
	follower.global_position += (pose.oeil as Vector3) - StagingCast.face_of(other, 1.48)
	var face := StagingCast.face_of(other, 1.48)
	var obstruction := staging._ray(pose.face, pose.oeil)
	assert_false(obstruction.is_empty(), "la tête animée compte malgré l’absence de collider")
	var solved := staging._unblocked(pose, pose.face, "rapproche", pose.face + Vector3.FORWARD, 1.0)
	assert_true((solved.oeil as Vector3).distance_to(face) > 0.42, "la caméra sort du crâne voisin")
	assert_true(float(solved.fov) <= 65.0, "le visage garde un champ raisonnable")
	staging._on_finished("qa_tete")
	HeroNames.flags = flags


func test_followers_do_not_cross_the_dialogue_camera_and_resume_afterwards() -> void:
	var flags := HeroNames.flags
	var place := await _place(_state(["kame", "alma", "fatou"] as Array[String]))
	place.story.catalog = StoryCatalog.new()
	place.story.catalog._scenes["qa_pause"] = StoryScene.from_data({
		"id":"qa_pause", "etapes":[{"dit":"alma", "texte":"Attends."}]})
	var body: Node3D = place.followers.followers[0].body
	body.global_position += Vector3(1.0, 0.0, 0.0)
	var at := body.global_position
	assert_true(place.story.play("qa_pause"))
	await wait_physics_frames(30)
	assert_eq(body.global_position, at, "le compagnon ne traverse pas le plan pendant la réplique")
	place.story.panel.tap()
	place.story.panel.tap()
	await wait_physics_frames(60)
	assert_true(body.global_position.distance_to(at) > 0.1, "le suivi reprend après la scène")
	HeroNames.flags = flags


func test_a_staged_speaker_does_not_create_a_duplicate_follower() -> void:
	var flags := HeroNames.flags
	var place := await _place(_state(["kame", "alma", "fatou", "tamo"] as Array[String]))
	place.story.cast._add("qa_tamo", "tamo", {"position":[2, 0], "corps":"tamo"})
	place.story.cast.refresh()
	assert_true(place.story.cast.shows("tamo"))
	PartyFollowers.focus_in(place, "tamo")
	assert_eq(place.followers.followers.map(func(f: Dictionary) -> String: return str(f.id)), ["alma", "fatou"])
	assert_false(StagingCast.find(place, place.story.cast, "tamo").is_empty())
	HeroNames.flags = flags


func test_an_unknown_or_departed_speaker_is_not_added_to_the_party() -> void:
	var flags := HeroNames.flags
	var place := await _place(_state(["kame", "alma", "fatou"] as Array[String]))
	PartyFollowers.focus_in(place, "tamo")
	assert_eq(place.followers.followers.map(func(f: Dictionary) -> String: return str(f.id)), ["alma", "fatou"])
	assert_true(StagingCast.find(place, place.story.cast, "tamo").is_empty())
	HeroNames.flags = flags


func test_a_staged_sika_replaces_her_alma_model_follower_before_the_camera_reads_it() -> void:
	var flags := HeroNames.flags
	var place := await _place(_state(["kame", "sika", "fatou"] as Array[String]))
	var follower: Node3D = place.followers.followers[0].body
	assert_true(follower.visible)
	place.story.cast._add("qa_sika", "sika", {"position":[1, 0], "corps":"alma_adulte"})
	place.story.cast.refresh()
	assert_false(PartyFollowers.focus_in(place, "sika"), "le corps est déjà posé par le récit")
	assert_false(follower.visible, "son modèle nommé Alma ne crée pas une deuxième Sika")
	var frame: Node3D = StagingCast.find(place, place.story.cast, "sika").frame
	assert_true(place.story.cast.is_ancestor_of(frame), "le cadrage choisit immédiatement le corps de scène")
	place.story.cast.members.back().si = "absente"
	place.story.cast.refresh()
	PartyFollowers.focus_in(place, "")
	assert_true(follower.visible, "le même corps d’exploration revient après la pose")
	HeroNames.flags = flags
