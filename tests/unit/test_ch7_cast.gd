extends GutTest
## Chapitre 7 : qui parle a un corps. L'intendant Bilé garde en récit le corps de son combat,
## il attend avec le Colosse dans la chambre de foudre, et Abena fait face à qui monte la rejoindre.

const BODY := "garde_essomba"

func _json(path: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(path))

func _actor(place: String, id: String) -> Dictionary:
	for member: Dictionary in _json("res://data/recit/declencheurs/%s.json" % place).acteurs:
		if str(member.get("id", "")) == id: return member
	return {}

func test_bile_wears_his_fight_body_wherever_he_speaks() -> void:
	var models: Dictionary = _json("res://data/personnages/modeles.json")
	var fighters := FileAccess.get_file_as_string("res://data/battle/combattants.json")
	assert_string_contains(fighters, "\"figure\": \"%s\"" % BODY)
	for place: String in ["collines_region", "chambre_foudre"]:
		var bile := _actor(place, "bile")
		assert_false(bile.is_empty(), place)
		assert_eq(str(bile.get("corps", "")), BODY, place)
		assert_true(models.has(str(bile.get("corps", ""))), "un corps du registre, pas une gélule")

func test_the_colossus_stands_in_the_chamber_until_the_chapter_closes() -> void:
	var colossus := _actor("chambre_foudre", "colosse")
	assert_eq(str(colossus.get("corps", "")), "colosse_fer")
	assert_eq(str(colossus.get("si", "")), "ch7.etape=coeur")
	assert_string_contains(FileAccess.get_file_as_string("res://data/recit/personnages.json"), "\"colosse\"")
	var bile := _actor("chambre_foudre", "bile")
	var gap := Vector2(colossus.position[0], colossus.position[1]).distance_to(Vector2(bile.position[0], bile.position[1]))
	assert_gt(gap, 2.5, "l'intendant n'est pas dans le corps du gardien")
	var shown := 0
	for step: Dictionary in _json("res://data/recit/scenes/ch7_11_colosse.json").etapes:
		if str(step.get("interlocuteur", "")) == "colosse": shown += 1
	assert_eq(shown, 2, "le gardien est à l'image quand on parle de lui")

func test_abena_faces_the_path_on_the_ridge() -> void:
	var abena := _actor("collines_region", "abena_crete")
	var yaw := deg_to_rad(float(abena.orientation_deg))
	var facing := Vector2(-sin(yaw), -cos(yaw))
	var to_path := (Vector2(-40.0, 3.4) - Vector2(abena.position[0], abena.position[1])).normalized()
	assert_gt(facing.dot(to_path), .9, "elle regarde qui arrive")
