extends GutTest
## Le récit nomme Tidiane, l'équipe son profil guerrier et le modèle sa version adulte.

func _place() -> Place:
	var state := Boot.debug_state("chapitre7")
	state.flags["recit.ch7_01_piste"] = true
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(5)
	return place


func test_the_actual_adult_companion_is_framed_for_tidiane_lines() -> void:
	var place := await _place()
	assert_has(StagingCast.visible_ids(place, place.story.cast), "tidiane")
	var staging := place.story.staging
	staging._on_started("ch7_01_piste")
	var steps: Array = DataFile.load_dict("res://data/recit/scenes/ch7_01_piste.json").etapes
	var checked := 0
	for step: Dictionary in steps:
		if str(step.get("dit", "")) != "tidiane":
			continue
		staging._on_line(step)
		assert_eq(str(staging.shot.get("qui", "")), "tidiane", "filmer le locuteur, pas Kamé")
		var body := StagingCast.find(place, place.story.cast, "tidiane")
		assert_false(body.is_empty(), "le vrai compagnon adulte est retrouvé")
		if not body.is_empty():
			assert_eq((body.frame as CharacterModel).id, "tidiane_adulte")
		checked += 1
	assert_eq(checked, 2)


func test_hidden_companions_are_not_resurrected_by_a_story_identity() -> void:
	var place := await _place()
	for f: Dictionary in place.followers.followers:
		if str(f.id) == "tidiane_guerrier":
			(f.body as Node3D).hide()
	assert_true(StagingCast.find(place, place.story.cast, "tidiane").is_empty())


func test_profile_and_figure_ids_keep_resolving_the_same_body() -> void:
	var place := await _place()
	var profile := StagingCast.find(place, place.story.cast, "tidiane_guerrier")
	var figure := StagingCast.find(place, place.story.cast, "tidiane_adulte")
	assert_false(profile.is_empty())
	assert_eq(profile.get("frame"), figure.get("frame"))


func test_the_native_fixture_uses_the_same_visible_adult_speaker() -> void:
	var helper := load("res://tools/capture/capture_dialogue_frames_impl.gd").new() as RefCounted
	var place: Place = await helper.make_adult_party(get_tree())
	autofree(place)
	for kind: String in ["rapproche", "gros_plan", "epaule"]:
		helper.show_line(place, "tidiane", kind)
		assert_eq(str(place.story.staging.shot.get("qui", "")), "tidiane")
		assert_eq(str(place.story.staging.shot.get("plan", "")), kind, "le compagnon fait face au héros")
	assert_false(place.story.is_playing(), "aucune arrivée ne parasite la preuve ciblée")
