extends GutTest
## Le témoin caché du prologue n'est pas l'interlocuteur de toutes les répliques des PNJ.

func _throne() -> Place:
	var helper := load("res://tools/capture/capture_throne_frames_impl.gd").new() as RefCounted
	var place: Place = await helper.call("_place", get_tree())
	autofree(place)
	return place


func test_the_king_and_essomba_address_each_other_in_the_actual_scene() -> void:
	var place := await _throne()
	var staging := place.story.staging
	staging._on_started("prologue_03")
	var scene := DataFile.load_dict("res://data/recit/scenes/prologue_03.json")
	var checked := 0
	for step: Dictionary in scene.etapes:
		var speaker := str(step.get("dit", ""))
		if not speaker in ["ndoumbe", "essomba"]:
			continue
		var partner := "essomba" if speaker == "ndoumbe" else "ndoumbe"
		staging._on_line(step)
		assert_eq(str(staging._last_other.get(speaker, "")), partner,
			"la réplique s'adresse au partenaire présent, pas à l'enfant caché")
		var pose: DialoguePose = staging.bodies[speaker].pose
		assert_almost_eq(pose.look_target, staging._face(partner), Vector3.ONE * 0.02)
		checked += 1
	assert_eq(checked, 4)


func test_an_absent_explicit_partner_uses_the_existing_visible_fallback() -> void:
	var place := await _throne()
	place.story.cast.member("essomba_fete").hide()
	var staging := place.story.staging
	staging._on_started("essai")
	staging._on_line({"dit": "ndoumbe", "texte": "Va.", "interlocuteur": "essomba"})
	assert_eq(str(staging._last_other.get("ndoumbe", "")), "kame")


func test_a_speaker_is_never_their_own_explicit_partner() -> void:
	var place := await _throne()
	var staging := place.story.staging
	staging._on_started("essai")
	staging._on_line({"dit": "ndoumbe", "texte": "Va.", "interlocuteur": "ndoumbe"})
	assert_eq(str(staging._last_other.get("ndoumbe", "")), "kame")


func test_a_reply_follows_the_latest_person_who_addressed_the_speaker() -> void:
	var place := await _throne()
	var staging := place.story.staging
	staging._on_started("conversation_a_trois")
	staging._on_line({"dit": "ndoumbe", "texte": "Écoute.", "interlocuteur": "kame"})
	staging._on_line({"dit": "essomba", "texte": "Et moi ?", "interlocuteur": "kame"})
	staging._on_line({"dit": "kame", "texte": "Je t'écoute."})
	assert_eq(str(staging._last_other.get("kame", "")), "essomba",
		"au retour du chapitre 5, Kamé doit répondre à Koffi après Assiatou")
	var pose: DialoguePose = staging.bodies.kame.pose
	assert_almost_eq(pose.look_target, staging._face("essomba"), Vector3.ONE * 0.02)
