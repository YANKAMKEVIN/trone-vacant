extends GutTest
## Cartons de chapitre ([ChapterCards]) et ce que les tableaux portent en plus ([MotionCards]) :
## quand un carton est dû, ce qu'il montre, la carte du voyage, les règles de lisibilité.


func test_data_has_no_problem() -> void:
	assert_eq(ChapterCards.problems(), PackedStringArray(), "cartons.json")


func test_every_chapter_but_the_prologue_has_a_card() -> void:
	for c in Chapters.all():
		var id := str(c.id)
		if id == "prologue":
			assert_true(ChapterCards.entry(id).is_empty(), "l'intro ouvre le prologue")
		else:
			assert_false(ChapterCards.entry(id).is_empty(), "carton du %s" % id)


func test_card_is_due_once_per_chapter() -> void:
	var flags := {"prologue.fini": true}
	assert_eq(ChapterCards.due(flags), "chapitre1", "le chapitre 1 commence")
	flags[ChapterCards.FLAG] = "chapitre1"
	assert_eq(ChapterCards.due(flags), "", "déjà montré")
	flags["chapitre1.fini"] = true
	assert_eq(ChapterCards.due(flags), "chapitre2", "chapitre suivant")


func test_new_game_has_no_card() -> void:
	assert_eq(ChapterCards.due({}), "", "le prologue n'a pas de carton")


func test_mark_seen_silences_the_current_chapter() -> void:
	var flags := {"prologue.fini": true, "chapitre1.fini": true, "ch3.etape": "reve"}
	ChapterCards.mark_seen(flags)
	assert_eq(flags[ChapterCards.FLAG], "chapitre3")
	assert_eq(ChapterCards.due(flags), "")


func test_card_names_the_chapter() -> void:
	var reel := ChapterCards.reel("chapitre5")
	var found := {}
	for s in reel.shots:
		for c in MotionCards.cards_of(s):
			found = c
	assert_eq(str(found.get("sur", "")), "Chapitre 5")
	assert_eq(str(found.get("titre", "")), "La première province")
	assert_lt(reel.duration(), 15.0, "un carton reste court")


func test_journey_starts_at_the_old_region_and_ends_at_the_new() -> void:
	var reel := ChapterCards.reel("chapitre5")
	var map: Dictionary = reel.shots[0].carte
	var points: Array = (map.routes[0] as Dictionary).points
	assert_almost_eq(Vector2(points[0][0], points[0][1]), ChapterCards.spot("monts_voiles"), Vector2.ONE * 0.5)
	assert_almost_eq(Vector2(points[-1][0], points[-1][1]), ChapterCards.spot("hautes_savanes"), Vector2.ONE * 0.5)
	assert_gt(points.size(), 8, "un trajet courbe, pas un trait droit")


func test_eleventh_chapter_draws_both_twins_converging() -> void:
	var map: Dictionary = ChapterCards.reel("chapitre11").shots[0].carte
	assert_eq((map.routes as Array).size(), 2)
	var heroes := (map.routes as Array).map(func(r: Dictionary) -> String: return str(r.heros))
	assert_has(heroes, "kame")
	assert_has(heroes, "sika")


func test_route_draws_over_time_and_names_light_up() -> void:
	var reel := ChapterCards.reel("chapitre7")
	var early: Dictionary = reel.frame(0.3).carte
	var late: Dictionary = reel.frame(5.0).carte
	assert_lt(float(early.progres), 0.05, "le trajet n'a pas commencé")
	assert_almost_eq(float(late.progres), 1.0, 0.001, "le trajet est tracé")
	assert_eq(float((early.noms as Array)[1].alpha), 0.0, "l'arrivée attend le trajet")
	assert_eq(float((late.noms as Array)[1].alpha), 1.0, "l'arrivée s'allume")


func test_camera_glides_toward_the_journey_without_leaving_the_picture() -> void:
	var cam := ChapterCards.camera_toward(Vector2(900, 100), 1.22)
	var room := (1.22 - 1.0) * 0.5
	assert_lt(float(cam[1]), 0.0, "vers la droite : l'image glisse à gauche")
	assert_true(absf(cam[1]) <= room + 0.0001 and absf(cam[2]) <= room + 0.0001)


func test_card_words_rise_one_after_another() -> void:
	var state := MotionCards.card_state({"sur": "Chapitre 9", "titre": "Le Grand Fleuve", "debut": 1.0, "fin": 6.0}, 1.5)
	var words: PackedFloat32Array = state.mots
	assert_eq(words.size(), 3)
	assert_gt(words[0], words[2], "le premier mot devance le dernier")
	assert_eq(float(MotionCards.card_state({"titre": "x", "debut": 1.0, "fin": 3.0}, 3.5).alpha), 0.0, "fini")


func test_problems_catch_unreadable_or_overlapping_cards() -> void:
	var shot := {"id": "t", "duree": 6.0, "cartons": [
		{"sur": "Chapitre 1", "titre": "Un titre bien trop long pour tenir sur un carton gravé", "debut": 0.5, "fin": 1.0},
		{"titre": "Deux", "debut": 0.8, "fin": 3.0}]}
	var found := " ".join(MotionCards.problems("t", shot, 1.0))
	assert_string_contains(found, "trop long")
	assert_string_contains(found, "trop court")
	assert_string_contains(found, "chevauchent")


func test_curve_bends_between_stops() -> void:
	var stops: Array[Vector2] = [Vector2(0, 0), Vector2(100, 0)]
	var pts := ChapterCards.curve(stops)
	assert_eq(pts[0], Vector2(0, 0))
	assert_almost_eq(pts[-1], Vector2(100, 0), Vector2.ONE * 0.01)
	assert_ne(pts[pts.size() / 2].y, 0.0, "la route s'arrondit")
