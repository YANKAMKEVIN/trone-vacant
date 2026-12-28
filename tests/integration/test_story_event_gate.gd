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


func test_visualized_narration_stays_in_history_and_does_not_skip_the_next_choice() -> void:
	var director := await _director()
	var text := "(Une fille marche sur l'eau.)"
	director.catalog._scenes["essai_vision"] = StoryScene.from_data({
		"id": "essai_vision", "etapes": [{"evenement": "essai_un"},
			{"dit": "kame", "texte": text},
			{"choix": [{"texte": "Rester"}, {"texte": "Partir"}]}]})
	var shown: Array[String] = []
	director.line_presented.connect(func(step: Dictionary) -> void: shown.append(StoryScene.kind_of(step)))
	director.play("essai_vision")
	director.resume_visualized()
	assert_eq(director.runner.current_kind(), "choix")
	assert_true(director.choices.visible)
	assert_eq(shown, ["choix"] as Array[String], "pas de répétition du paragraphe après le film")
	assert_eq(director.log.entries.back().texte, text, "le rêve reste relisible")
	director.resume_visualized()
	assert_eq(director.runner.current_kind(), "choix", "un signal tardif ne choisit pas à la place du joueur")


func test_visualized_resume_keeps_an_actual_spoken_line() -> void:
	var director := await _director()
	director.catalog._scenes["essai_voix"] = StoryScene.from_data({
		"id": "essai_voix", "etapes": [{"evenement": "essai_un"},
			{"dit": "kame", "texte": "Je me souviens."}]})
	director.play("essai_voix")
	director.resume_visualized()
	assert_eq(director.runner.current_kind(), "dit")
	assert_true(director.panel.visible, "seule une didascalie déjà montrée peut être passée")


func test_a_played_action_keeps_spoken_words_and_the_complete_canonical_history() -> void:
	var d := await _director()
	var canonical := "(Elle se jette entre son fils et la lame.) Non."
	d.catalog._scenes["essai_mixed"] = StoryScene.from_data({"id":"essai_mixed","etapes":[
		{"evenement":"essai_un"},{"dit":"kame","texte":canonical}]})
	d.play("essai_mixed")
	d.resume_visualized(true)
	assert_eq(d.runner.current().texte,canonical,"la reprise garde son ancre canonique")
	assert_eq(d.log.entries.back().texte,canonical)
	assert_eq(d.panel._pages[0],"Non.","l'action n'est pas racontée une deuxième fois")

func test_the_existing_vision_api_does_not_strip_a_spoken_address() -> void:
	var d := await _director()
	var canonical := "(À Sika.) Je me souviens."
	d.catalog._scenes["essai_address"] = StoryScene.from_data({"id":"essai_address","etapes":[
		{"evenement":"essai_un"},{"dit":"kame","texte":canonical}]})
	d.play("essai_address")
	d.resume_visualized()
	assert_true(d.panel._pages[0].contains("À Sika"),"le mode partiel est explicitement demandé")

func _narrated_take(texts: Array) -> StoryDirector:
	var d := await _director()
	var steps: Array=[{"evenement":"essai_un","id":"prise_demo"}]
	for text: String in texts:steps.append({"dit":"kame","texte":text,"action_montree_par":"prise_demo"})
	d.catalog._scenes["essai_gestes"] = StoryScene.from_data({"id":"essai_gestes","etapes":steps})
	d.play("essai_gestes")
	return d

func test_two_spoken_lines_do_not_repeat_the_same_fully_seen_action() -> void:
	var words := ["(Il glisse.) Tu frappes comme lui.","(Il s’agenouille.) Je n’ai pas su."]
	var d := await _narrated_take(words)
	d.set_meta("prises_vues",{"prise_demo":true})
	d.resume()
	assert_eq(d.panel._pages[0],"Tu frappes comme lui.")
	assert_eq(d.runner.current().texte,words[0],"ancre canonique intacte")
	assert_eq(d.log.entries.back().texte,words[0])
	d._next()
	assert_eq(d.panel._pages[0],"Je n’ai pas su.")
	assert_eq(d.runner.scene.steps[2].texte,words[1],"catalogue partagé intact")

func test_an_unseen_action_keeps_the_accessible_description() -> void:
	var words := "(Il glisse.) Tu frappes comme lui."
	var d := await _narrated_take([words])
	d.resume()
	assert_eq(d.panel._pages[0],words,"prise absente, sautée, reprise ou mouvements réduits : description conservée")

func test_the_transient_seen_record_does_not_leak_into_a_replayed_scene_or_save() -> void:
	var d := await _narrated_take(["(He kneels.) Stay."])
	d.set_meta("prises_vues",{"prise_demo":true})
	d.resume()
	assert_eq(d.panel._pages[0],"Stay.","le texte déjà traduit reste dans sa langue")
	assert_false(d.host.state.flags.has("prises_vues"))
	d._end(false)
	d.play("essai_gestes")
	d.resume()
	assert_eq(d.panel._pages[0],"(He kneels.) Stay.","une nouvelle lecture sans geste conserve la description")
