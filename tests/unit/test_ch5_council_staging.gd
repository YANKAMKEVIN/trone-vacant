extends GutTest
## Chapitre 5, conseil et serment : un plan de situation, puis un cadre écrit par réplique, pour que
## l'on sache qui parle à qui. Le rêve du serment se referme sur la nuit, pas sur la place en plein jour.

const SCENES := {"ch5_07_conseil": "conseil_place", "ch5_12_serment": "serment_place"}


func _json(path: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(path))

func _takes() -> Dictionary:
	return _json("res://data/recit/interpretation_3d.json").scenes

func test_each_line_after_the_establishing_take_has_its_own_frame() -> void:
	var takes := _takes()
	for scene: String in SCENES:
		var take: Dictionary = takes[SCENES[scene]]
		assert_gt(float(take.plans[0].champ), 40.0, scene + " : un plan large situe tout le monde")
		var placed := false
		var framed := 0
		for step: Dictionary in _json("res://data/recit/scenes/%s.json" % scene).etapes:
			if str(step.get("id", "")) == SCENES[scene]: placed = true
			if not placed or not step.has("dit") or str(step.get("texte", "")).begins_with("(Une fille"): continue
			assert_eq(str(step.get("plan", "")), "insert", scene + " : " + str(step.texte).left(24))
			assert_true(take.inserts.has(str(step.get("objet", ""))), scene + " : cadre de " + str(step.dit))
			assert_eq(str(step.objet), str(step.dit), "le cadre est celui de la personne qui parle")
			framed += 1
		assert_gt(framed, 4, scene)

func test_faces_sit_above_the_dialogue_box_and_everyone_looks_at_someone() -> void:
	var takes := _takes()
	for key: String in ["conseil_place", "conseil_verdict", "conseil_mere", "serment_place", "serment_vers_koffi"]:
		var take: Dictionary = takes[key]
		for who: String in take.inserts:
			var shot: Dictionary = take.inserts[who]
			assert_lt(float(shot.point[1]), float(shot.de[1]) - 0.15, key + "/" + who + " : la caméra vise sous le visage")
		for who: String in take.acteurs:
			var last: Dictionary = take.acteurs[who][take.acteurs[who].size() - 1]
			assert_ne(str(last.get("regard", "")), "", key + " : " + who + " regarde quelqu'un")
	assert_eq(str(takes.conseil_place.acteurs.koffi[0].regard), "assiatou", "Koffi plaide devant Assiatou")
	assert_eq(str(takes.conseil_verdict.acteurs.koffi[0].regard), "kame", "puis il répond à Kamé")
	assert_eq(str(takes.conseil_mere.acteurs.kadi[0].regard), "bouba")

func test_tidiane_has_a_place_so_he_never_stands_in_a_frame() -> void:
	var seen := {}
	for actor: Dictionary in _json("res://data/recit/declencheurs/savanes_region.json").acteurs:
		if str(actor.personnage) == "tidiane": seen[str(actor.si)] = Vector2(actor.position[0], actor.position[1])
	for stage: String in ["ch5.etape=conseil", "ch5.etape=serment"]:
		assert_true(seen.has(stage), stage)
		assert_gt((seen[stage] as Vector2).y, 9.0, "derrière Kamé, hors des champs")

func test_the_dream_closes_on_the_night() -> void:
	var steps: Array = _json("res://data/recit/scenes/ch5_12_serment.json").etapes
	var last: Dictionary = steps[steps.size() - 1]
	assert_eq(str(last.get("moment", "")), "nuit", "« Cette nuit-là » : on se réveille de nuit")
	assert_eq(str(last.get("lieu", "")), "kelenga")
	var card := StoryCard.new()
	add_child_autofree(card)
	assert_almost_eq(card.shade.color.a, 1.0, 0.001, "le carton cache le décor")
	card.hold()
	assert_true(card.is_showing())
	assert_eq(card.line.text, "")
	assert_almost_eq(card.modulate.a, 1.0, 0.001)

func test_the_night_card_keeps_its_black_until_the_dream() -> void:
	var card := StoryCard.new()
	add_child_autofree(card)
	await card.play("Cette nuit-là", 0.1, true)
	assert_true(card.is_showing(), "le noir tient")
	assert_almost_eq(card.modulate.a, 1.0, 0.001)
	assert_almost_eq(card.line.modulate.a, 0.0, 0.001, "seul le texte s'est effacé")
	await card.release()
	assert_false(card.is_showing())
	await card.play("Sept ans plus tard.", 0.1)
	assert_false(card.is_showing(), "un carton ordinaire se lève toujours")
	assert_almost_eq(card.line.modulate.a, 1.0, 0.001)
