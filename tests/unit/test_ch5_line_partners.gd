extends GutTest
## Chapitre 5 : qui parle est à l'image. Le soldat des Falaises a un corps avant son combat,
## et les répliques adressées à Kamé ne passent plus par-dessus la coiffe d'Assiatou.

func _json(path: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(path))

func test_the_cliff_soldier_has_a_body_until_his_fight() -> void:
	var cast: Array = _json("res://data/recit/declencheurs/savanes_region.json").acteurs
	var found := false
	for member: Dictionary in cast:
		if str(member.get("id", "")) != "epreuve_soldat": continue
		found = true
		assert_eq(str(member.personnage), "soldat_lance")
		assert_string_contains(str(member.si), "secret.savanes_inscription")
		assert_string_contains(str(member.si), "!combat.falaises")
		var at := Vector2(member.position[0], member.position[1])
		assert_between(at.distance_to(Vector2(-130.8, -13.0)), 3.0, 7.0, "près du déclencheur, hors de son rayon")
	assert_true(found)

func test_lines_spoken_to_kame_are_framed_towards_him() -> void:
	var wanted := {"ch5_07_conseil": ["Tu as respecté", "Je vais devoir mentir"], "ch5_12_serment": ["Les greniers sont rouverts"]}
	for scene: String in wanted:
		var steps: Array = _json("res://data/recit/scenes/%s.json" % scene).etapes
		for start: String in wanted[scene]:
			var seen := false
			for step: Dictionary in steps:
				if not str(step.get("texte", "")).begins_with(start): continue
				seen = true
				assert_eq(str(step.get("interlocuteur", "")), "kame", start)
			assert_true(seen, start)
