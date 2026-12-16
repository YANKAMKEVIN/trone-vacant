extends GutTest
## Un second toucher arrivé après la réplique ne doit pas sauter un événement en cours.

func _director() -> StoryDirector:
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/salle_du_trone.json"))
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(2)
	var director := place.story
	director.catalog = StoryCatalog.new()
	director.catalog._scenes["essai_attente"] = StoryScene.from_data({
		"id": "essai_attente", "etapes": [
			{"dit": "kame", "texte": "Va."},
			{"evenement": "essai_un"}, {"evenement": "essai_deux"},
			{"pose": {"essai.termine": true}}, {"dit": "kame", "texte": "Fini."}]})
	return director


func test_late_panel_taps_do_not_skip_two_consecutive_external_events() -> void:
	var director := await _director()
	var started: Array[String] = []
	director.story_event.connect(func(id: String, _step: Dictionary) -> void: started.append(id))
	director.play("essai_attente")
	director.panel.tap()  # achève le texte
	director.panel.tap()  # premier événement
	assert_eq(started, ["essai_un"] as Array[String])
	director.panel.tap()  # toucher tardif sur un panneau désormais caché
	assert_eq(started, ["essai_un"] as Array[String], "le second événement attend le premier")
	assert_false(director.host.state.flags.get("essai.termine", false))
	director.resume()
	assert_eq(started, ["essai_un", "essai_deux"] as Array[String])
	director.panel.advanced.emit()
	assert_false(director.host.state.flags.get("essai.termine", false), "même un ancien signal reste sans effet")
	director.resume()
	assert_true(director.host.state.flags.get("essai.termine", false))
	assert_true(director.panel.visible)
