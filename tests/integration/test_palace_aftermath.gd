extends GutTest
## Les morts restent dans le vrai lieu après le récit et au rechargement, sans bloquer le héros.
var names: Dictionary
func before_each() -> void: names = HeroNames.flags
func after_each() -> void: HeroNames.flags = names

func _place(saved: GameState = null) -> Place:
	var state := saved if saved != null else Boot.debug_state("chapitre14_palais_region")
	state.place = "antichambre_trone"
	state.flags["ch14.palais"] = "porte"
	state.flags["ch14.ngono"] = "morte"
	state.flags["ch14.ebongue"] = "mort"
	state.position = Vector3(.5,0,4.4)
	ChapterCards.mark_seen(state.flags)
	HeroNames.flags = state.flags
	var place := Place.create(state)
	add_child_autofree(place)
	place.shots_enabled = false
	await wait_physics_frames(12)
	return place

func _tableaux(place: Place) -> Array:
	return place.get_children().filter(func(node: Node) -> bool:
		return node is ScenePerformance and node.id == "antichambre_corps" and not node.is_queued_for_deletion())

func _check(place: Place) -> void:
	assert_eq(_tableaux(place).size(),1,"un seul tableau, mêmes modèles")
	if _tableaux(place).size()!=1: return
	var take: ScenePerformance = _tableaux(place)[0]
	assert_false(place.story.is_playing(),"aucun faux récit pour restaurer les corps")
	assert_false(place.state.flags.has(ScenePerformance.TABLEAU_FLAG))
	assert_false(place.state.flags.has(StoryRunner.RESUME_FLAG))
	for who: String in ["ngono","ebongue"]:
		assert_true(place.story.cast.shows(who),who+" reste dans la pièce")
		var pose: PerformancePose = take.actors[who].pose
		assert_gt((pose.last_points.Head as Vector3).y,.09)
		assert_lt((pose.last_points.Head as Vector3).y,.3)
		var face := FaceLife.of(take.actors[who].model)
		assert_almost_eq(face.closed_lids,1.,.001)
		var collider := (take.actors[who].body as Node3D).get_node("Collision") as CollisionShape3D
		assert_true(collider.shape is BoxShape3D,"pas de capsule debout invisible")
		if collider.shape is BoxShape3D:
			assert_lt((collider.shape as BoxShape3D).size.y,.6)
			assert_gt((collider.shape as BoxShape3D).size.z,.7)

func test_dead_bodies_restore_with_low_colliders_without_replaying_the_scene() -> void:
	_check(await _place())

func test_refresh_and_another_scene_do_not_duplicate_or_release_the_bodies() -> void:
	var place := await _place()
	for i in 3: place.story.cast.refresh()
	place.story.catalog = StoryCatalog.new()
	place.story.catalog._scenes["essai_apres"] = StoryScene.from_data({"id":"essai_apres","etapes":[
		{"dit":"kame","texte":"Nous devons continuer."}]})
	place.story.play("essai_apres")
	place.story._next()
	await wait_physics_frames(6)
	_check(place)

func test_save_and_reload_keep_party_and_restore_the_same_corpses() -> void:
	var place := await _place()
	var party := place.state.party.to_dict()
	var restored := GameState.from_dict(SaveEnvelope.unwrap(SaveEnvelope.wrap(place.state.to_dict(),8)).payload)
	place.free()
	var loaded := await _place(restored)
	_check(loaded)
	assert_true(loaded.state.party.to_dict()==party,"aucun gain ni coût de restauration")

func test_the_2d_actor_conditions_are_preserved() -> void:
	var flags := {"ch14.palais":"porte","ch14.ngono":"morte","ch14.ebongue":"mort"}
	for actor: Dictionary in StoryCatalog.actors("antichambre_trone"):
		if actor.get("personnage") in ["ngono","ebongue"]:
			assert_false(StoryScene.holds(str(actor.get("si","")),flags),"la 2D garde sa condition actuelle")
			assert_true(StoryScene.holds(str(actor.get("si_3d","")),flags))

func test_restoration_under_a_later_dialogue_does_not_replace_its_checkpoint() -> void:
	var place := await _place()
	for take in _tableaux(place): take.free()
	place.story.catalog = StoryCatalog.new()
	place.story.catalog._scenes["essai_reprise"] = StoryScene.from_data({"id":"essai_reprise","etapes":[
		{"dit":"kame","texte":"Nous devons continuer."}]})
	place.story.play("essai_reprise")
	place.story.cast.refresh()
	await wait_physics_frames(8)
	assert_eq(_tableaux(place).size(),1)
	assert_false(place.state.flags.has(ScenePerformance.TABLEAU_FLAG),"un corps de décor ne remplace pas le tableau narratif")
	assert_eq(str(place.state.flags[StoryRunner.RESUME_FLAG].scene),"essai_reprise")
	place.story._next()
	await wait_physics_frames(4)
	_check(place)
