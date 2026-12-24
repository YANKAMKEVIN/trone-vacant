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
