extends GutTest
## Cinématiques en motion design ([MotionReel]) : ligne de temps, fondus, cadrages, lignes
## écrites mot à mot, titre, et validation des données (dont l'intro du jeu).


func _reel(extra: Dictionary = {}) -> MotionReel:
	var data := {
		"id": "essai", "fondu": 1.0,
		"plans": [
			{"id": "a", "image": "res://a.webp", "duree": 6.0,
				"camera": {"de": [1.0, 0.0, 0.0], "a": [1.2, 0.05, 0.0]},
				"lignes": [{"texte": "Il était une fois.", "debut": 0.5, "fin": 4.0}]},
			{"id": "b", "image": "res://b.webp", "duree": 6.0},
		],
		"titre": {"texte": "Titre", "duree": 4.0},
	}
	data.merge(extra, true)
	return MotionReel.from_dict(data)


func test_shots_overlap_by_the_fade() -> void:
	var r := _reel()
	assert_eq(Array(r.starts), [0.0, 5.0], "le second commence une seconde avant la fin du premier")
	assert_almost_eq(r.shots_end(), 11.0, 0.001)
	assert_almost_eq(r.duration(), 15.0, 0.001, "titre compris")


func test_frame_crossfades_two_shots() -> void:
	var r := _reel()
	var f := r.frame(5.5)
	assert_eq(f.plans.size(), 2, "deux tableaux pendant le fondu")
	assert_eq(int(f.plans[0].index), 0, "l'ancien derrière")
	assert_eq(float(f.plans[0].alpha), 1.0, "l'ancien reste plein sous le nouveau")
	assert_almost_eq(float(f.plans[1].alpha), 0.5, 0.001, "le nouveau à mi-fondu")


func test_opens_from_black_and_last_shot_fades_to_title() -> void:
	var r := _reel()
	assert_eq(float(r.frame(0.0).plans[0].alpha), 0.0, "on part du noir")
	assert_almost_eq(float(r.frame(10.5).plans[0].alpha), 0.5, 0.001, "le dernier s'efface")
	var title := r.frame(11.0 + 2.0)
	assert_true(title.plans.is_empty())
	assert_gt(float(title.titre), 0.0, "le titre monte")
	assert_eq(float(r.frame(11.3).titre), 0.0, "un temps de noir avant le titre")
	assert_true(r.frame(15.0).fini)
	assert_false(r.frame(14.9).fini)


func test_camera_eases_between_its_two_framings() -> void:
	var shot: Dictionary = _reel().shots[0]
	var start := MotionReel.camera(shot, 0.0)
	var end := MotionReel.camera(shot, 1.0)
	var middle := MotionReel.camera(shot, 0.5)
	assert_almost_eq(float(start.zoom), 1.0, 0.001)
	assert_almost_eq(float(end.zoom), 1.2, 0.001)
	assert_almost_eq(float(middle.zoom), 1.1, 0.001)
	assert_almost_eq((end.offset as Vector2).x, 0.05, 0.001)
	var early := MotionReel.camera(shot, 0.1)
	assert_lt(float(early.zoom) - 1.0, 0.02 * 1.0, "départ en douceur (courbe lissée)")


func test_words_appear_one_after_another() -> void:
	var line := {"texte": "Il était une fois.", "debut": 1.0, "fin": 5.0}
	var before := MotionReel.line_state(line, 0.9)
	assert_eq(float(before.alpha), 0.0)
	var s := MotionReel.line_state(line, 1.1)
	var words: PackedFloat32Array = s.mots
	assert_eq(words.size(), 4)
	assert_gt(words[0], words[1], "le premier mot devance le second")
	assert_gt(words[1], words[2])
	var all_in := MotionReel.line_state(line, 3.0)
	for p in all_in.mots:
		assert_eq(p, 1.0, "tous les mots posés")
	assert_almost_eq(float(MotionReel.line_state(line, 4.75).alpha), 0.5, 0.001, "la ligne s'efface en bloc")


func test_frame_lists_the_line_of_its_shot() -> void:
	var f := _reel().frame(2.0)
	assert_eq(f.lignes.size(), 1)
	assert_eq(str(f.lignes[0].texte), "Il était une fois.")
	assert_true(_reel().frame(4.5).lignes.is_empty(), "finie avant la fin du tableau")


func test_problems_catch_bad_data() -> void:
	assert_eq(_reel().problems().size(), 0, "le banc est bon")
	var short_line := _reel({"plans": [{"id": "a", "duree": 6.0,
		"lignes": [{"texte": "Une ligne beaucoup trop longue pour le temps donné.", "debut": 0.5, "fin": 1.5}]}]})
	assert_true(" ".join(short_line.problems()).contains("trop court"))
	var edge := _reel({"plans": [{"id": "a", "duree": 6.0, "camera": {"de": [1.0, 0.2, 0.0], "a": [1.1, 0.0, 0.0]}}]})
	assert_true(" ".join(edge.problems()).contains("sort de l'image"), "jamais le bord du tableau")
	var long := _reel({"plans": [{"id": "a", "duree": 95.0}]})
	assert_true(" ".join(long.problems()).contains("vision"), "90 s au plus (règle 6)")
	var overlap := _reel({"plans": [{"id": "a", "duree": 12.0, "lignes": [
		{"texte": "Un.", "debut": 0.5, "fin": 4.0}, {"texte": "Deux.", "debut": 3.0, "fin": 6.0}]}]})
	assert_true(" ".join(overlap.problems()).contains("chevauchent"))


func test_intro_data_is_valid_and_fits_the_vision() -> void:
	var intro := MotionReel.load_reel("intro")
	assert_eq(intro.id, "intro")
	assert_eq(Array(intro.problems()), [], "l'intro passe la validation")
	assert_between(intro.duration(), 45.0, MotionReel.MAX_DURATION_S)
	assert_eq(intro.shots.size(), 8, "huit tableaux")
	assert_false(intro.music.is_empty(), "la musique du trône")
	assert_false(AudioCatalog.load_default().music(intro.music).is_empty(), "musique connue du catalogue")
	for s in intro.shots:
		assert_true(ResourceLoader.exists(str(s.image)), "tableau %s présent" % s.id)


func test_intro_follows_new_game_in_title_data() -> void:
	assert_eq(str(TitleModel.data().get("intro", "")), "intro")


func test_tap_completes_line_then_moves_on() -> void:
	var r := _reel()
	var done_at := MotionReel.line_complete_at(r.shots[0].lignes[0])
	assert_almost_eq(r.tap_target(1.0), done_at, 0.001, "ligne en cours : tout le texte d'un coup")
	assert_almost_eq(r.tap_target(done_at + 0.1), r.starts[1], 0.001, "ligne écrite : tableau suivant")
	assert_almost_eq(r.tap_target(r.starts[1] + 1.0), r.shots_end(), 0.001, "dernier tableau : le titre")
	assert_eq(r.tap_target(r.shots_end() + 1.0), r.shots_end() + 1.0, "au titre : rien")


func test_tap_skips_to_the_next_shot_after_the_line_is_written() -> void:
	var r := _reel({"plans": [{"id": "a", "image": "", "duree": 12.0, "lignes": [
		{"texte": "Un deux", "debut": 0.5, "fin": 4.0}, {"texte": "Trois quatre", "debut": 5.0, "fin": 9.0}]},
		{"id": "b", "image": "", "duree": 6.0}]})
	var first := MotionReel.line_complete_at(r.shots[0].lignes[0])
	assert_almost_eq(r.tap_target(1.0), first, 0.001, "premier appui : la ligne s'achève")
	assert_almost_eq(r.tap_target(first + 0.2), r.starts[1], 0.001, "second appui : l'image suivante")
