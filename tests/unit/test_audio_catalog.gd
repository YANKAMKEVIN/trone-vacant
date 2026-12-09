extends GutTest
## Catalogue des sons (`data/audio/audio.json`) : chaque référence existe, les événements du jeu
## trouvent leur son, les pas tombent au bon moment du cycle, rien ne se répète deux fois de suite.

var catalog: AudioCatalog


func before_each() -> void:
	catalog = AudioCatalog.load_default()


func test_catalog_has_no_problem() -> void:
	assert_eq(catalog.problems(), [] as Array[String])


func test_problems_are_reported() -> void:
	var bad := AudioCatalog.from_dict({"bus": {"effets": "Effets"},
		"musiques": {"x": {"fichier": "res://absent.ogg"}},
		"sons": {"y": {"fichiers": [], "bus": "nulle_part"}},
		"combat": {"musique": "z", "evenements": {"degats": "w"}}})
	var problems := bad.problems()
	assert_has(problems, "musique x : fichier absent res://absent.ogg")
	assert_has(problems, "son y : bus inconnu")
	assert_has(problems, "son y : aucun fichier")
	assert_has(problems, "musique inconnue : z")
	assert_has(problems, "son inconnu : w")


func test_every_scene_of_the_slice_has_its_music() -> void:
	assert_eq(catalog.place_music("salle_du_trone"), "salle_du_trone")
	assert_eq(catalog.battle_music(), "combat")
	assert_eq(catalog.battle_ending("victoire"), "victoire")
	assert_eq(catalog.battle_ending("defaite"), "defaite")
	assert_true(catalog.music("salle_du_trone").boucle)
	assert_true(catalog.music("combat").boucle)
	assert_false(catalog.music("victoire").boucle)


func test_battle_events_find_their_sound() -> void:
	assert_eq(catalog.battle_event({"type": "degats", "montant": 12}, false), "coup")
	assert_eq(catalog.battle_event({"type": "degats", "montant": 30, "critique": true}, true), "coup_critique")
	assert_eq(catalog.battle_event({"type": "degats", "montant": 0}, false), "garde")
	assert_eq(catalog.battle_event({"type": "soin", "montant": 8}, true), "soin")
	assert_eq(catalog.battle_event({"type": "tombe"}, false), "ko")
	assert_eq(catalog.battle_event({"type": "tour"}, true), "ui_tour")
	assert_eq(catalog.battle_event({"type": "tour"}, false), "")
	assert_eq(catalog.battle_event({"type": "effet"}, false), "")


func test_touch_feedback_has_a_sound() -> void:
	assert_eq(catalog.feedback("toucher"), "ui_valider")
	assert_eq(catalog.feedback("coup_recu"), "")


func test_steps_fall_twice_per_cycle() -> void:
	assert_eq(catalog.steps_between(0.9, 0.1), 1, "passe le pas de 0")
	assert_eq(catalog.steps_between(0.1, 0.4), 0)
	assert_eq(catalog.steps_between(0.4, 0.5), 1, "pile sur le pas")
	assert_eq(catalog.steps_between(0.5, 0.6), 0, "le pas de départ ne compte pas deux fois")
	assert_eq(catalog.steps_between(0.3, 0.3), 0, "à l'arrêt")
	var total := 0
	var phase := 0.0
	for i in 100:
		var next := fposmod(phase + 0.037, 1.0)
		total += catalog.steps_between(phase, next)
		phase = next
	assert_eq(total, 7, "3,7 cycles = 7 pas")


func test_variants_never_repeat_twice_in_a_row() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var last := ""
	for i in 50:
		var file := catalog.pick_file("pas_marbre", rng)
		assert_ne(file, last)
		last = file
	assert_eq(catalog.pick_file("inconnu", rng), "")


func test_pitch_stays_in_its_range() -> void:
	var rng := RandomNumberGenerator.new()
	for i in 50:
		var pitch := catalog.pick_pitch("coup", rng)
		assert_between(pitch, 0.94, 1.06)
	assert_eq(catalog.pick_pitch("ko", rng), 1.0)


func test_audio_files_fit_the_mobile_budget() -> void:
	var budget: Dictionary = catalog.data.budget
	var total := 0
	for id: String in catalog.data.musiques:
		var size := _size(String(catalog.music(id).fichier))
		assert_true(size <= int(budget.musique_max_ko) * 1024, "%s : %d o" % [id, size])
		total += size
	for id: String in catalog.data.sons:
		for path in catalog.sound(id).fichiers:
			var size := _size(String(path))
			assert_true(size <= int(budget.son_max_ko) * 1024, "%s : %d o" % [path, size])
			total += size
	assert_true(total <= int(budget.total_max_mo) * 1024 * 1024, "total %d o" % total)


func test_music_loops_and_lengths() -> void:
	var theme: AudioStreamOggVorbis = load(String(catalog.music("salle_du_trone").fichier))
	var fight: AudioStreamOggVorbis = load(String(catalog.music("combat").fichier))
	# Seize mesures de 12/8 à 81 (noire) et vingt-quatre à 114 : la boucle tombe sur la mesure.
	assert_almost_eq(theme.get_length(), 16 * 24 * 60.0 / 81.0 / 4.0, 0.03)
	assert_almost_eq(fight.get_length(), 24 * 24 * 60.0 / 114.0 / 4.0, 0.03)
	var win: AudioStreamOggVorbis = load(String(catalog.music("victoire").fichier))
	assert_between(win.get_length(), 4.0, 10.0, "un jingle reste court")


func _size(path: String) -> int:
	var file := FileAccess.open(path, FileAccess.READ)
	return file.get_length() if file != null else 0
