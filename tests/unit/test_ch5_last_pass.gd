extends GutTest
## Chapitre 5, dernière passe : Nafi parle sur la place, du côté opposé à Koffi ; « Une jeune » a un
## corps de jeune femme ; les feux du conseil brûlent dans un brasero ; chacun parle à son tempo.

func _cast() -> Dictionary:
	var found := {}
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/recit/declencheurs/savanes_region.json"))
	for member: Dictionary in data.acteurs:
		found[str(member.id)] = member
	return found

func test_nafi_stands_on_the_square_across_from_koffi() -> void:
	var cast := _cast()
	for phase: String in ["conseil", "serment"]:
		var nafi := Vector2(cast[phase + "_nafi"].position[0], cast[phase + "_nafi"].position[1])
		var koffi := Vector2(cast[phase + "_koffi"].position[0], cast[phase + "_koffi"].position[1])
		assert_lt(nafi.x, 0.0, "%s : à l'ouest du héros" % phase)
		assert_gt(koffi.x, 0.0, "%s : Koffi à l'est" % phase)
		assert_lt(nafi.y, 7.0, "%s : plus devant le fût du grenier" % phase)
		assert_lt(nafi.distance_to(Vector2(2, 7.5)), 5.0, "%s : dans le cercle de parole" % phase)
		for id: String in cast:
			if id == phase + "_nafi" or not id.begins_with(phase + "_"): continue
			var other := Vector2(cast[id].position[0], cast[id].position[1])
			assert_gt(nafi.distance_to(other), 0.8, "%s : pas dans %s" % [phase, id])

func test_the_young_voice_has_a_young_womans_body() -> void:
	var body := str(_cast()["conseil_jeune"].corps)
	var model := str((CharacterModel.entry_of(body)).get("model", ""))
	assert_string_contains(model, "fatou", "corps de jeune femme (%s)" % body)

func test_council_fires_burn_in_a_brazier() -> void:
	var place: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/lieux/savanes_region.json"))
	var seen := 0
	for fire: Dictionary in place.feux_recit:
		if not str(fire.id).begins_with("conseil_"): continue
		seen += 1
		assert_true(ResourceLoader.exists(str((fire.get("support", {}) as Dictionary).get("model", ""))), str(fire.id))
	assert_eq(seen, 2)

func test_two_speakers_do_not_share_one_tempo() -> void:
	var a := CharacterModel.create("koffi")
	var b := CharacterModel.create("lancier_casque")
	add_child_autofree(a)
	add_child_autofree(b)
	if not (a.entry.get("clips", {}) as Dictionary).has("talk") or not (b.entry.get("clips", {}) as Dictionary).has("talk"):
		pending("pas de clip de parole sur ces corps")
		return
	DialogueGesture.speak(a, "talk", "koffi")
	DialogueGesture.speak(b, "talk", "soldat_lance")
	assert_ne(a.player.get_playing_speed(), b.player.get_playing_speed())
