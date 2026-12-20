extends GutTest
## Le son des lieux 2D. Bug du 14/12 : la musique de l'écran titre jouait partout, sans ambiance,
## sans feu ni bruit de pas.


func after_each() -> void:
	Audio.stop_music()
	Audio.current_music = ""


func _place(id: String, flags: Dictionary = {}) -> Place2D:
	var state := GameState.new()
	state.place = id
	state.flags.merge(flags, true)
	var place := Place2D.create(state)
	add_child_autofree(place)
	return place


func _sounds(place: Place2D) -> PlaceSound2D:
	return place.get_node("Sons") as PlaceSound2D


func test_each_region_replaces_the_title_music() -> void:
	Audio.on_place("salle_du_trone")
	_place("foret_brumes")
	assert_eq(Audio.current_music, "monts_voiles_jour")
	_place("sentier_brumes")
	assert_eq(Audio.current_music, "monts_voiles_nuit")
	_place("foret_fleuve", {"eclairage": "nuit"})
	assert_eq(Audio.current_music, "capitale_nuit")


func test_river_forest_is_heard() -> void:
	var sounds := _sounds(_place("foret_fleuve"))
	assert_eq(sounds.ambience.playing("vie"), "insectes_nuit")
	assert_eq(sounds.find_children("Feu_*", "AudioStreamPlayer2D", false, false).size(), 6, "six torches crépitent")
	var river := sounds.find_children("Eau_*", "AudioStreamPlayer2D", false, false)
	assert_eq(river.size(), 1, "le fleuve")
	assert_true((river[0] as AudioStreamPlayer2D).autoplay)
	assert_gt((river[0] as AudioStreamPlayer2D).max_distance, 200.0, "entendu de loin")


func test_steps_are_counted_once_each() -> void:
	var place := _place("foret_brumes")
	var sounds := _sounds(place)
	assert_eq(sounds.steps, "pas_terre")
	var figure := place.hero.figure
	figure.set_motion(Vector2.RIGHT, true)
	figure.advance(figure.stride() * 2.5)
	assert_eq(figure.steps_done(), 2)
	sounds._process(0.016)
	assert_eq(sounds._last_step, 2)
	figure.set_motion(Vector2.RIGHT, false)
	sounds._process(0.016)
	assert_eq(sounds._last_step, 0, "à l'arrêt, le compte repart")


## Tout lieu peint a son sol, et chaque son cité existe.
func test_every_painted_place_is_heard() -> void:
	for id in DirAccess.get_directories_at("res://assets/deux_d/lieux"):
		var entry := PlaceSound2D.entry(id)
		assert_false(Audio.catalog.sound(str(entry.get("pas", ""))).is_empty(), "pas : %s" % id)
		assert_false(Audio.catalog.music_for(id, PlaceSound2D.conditions(id, GameState.new())).is_empty(), "musique : %s" % id)
		for point: Dictionary in entry.get("points", []):
			assert_true((AmbienceMix.data().boucles as Dictionary).has(str(point.boucle)), "%s : %s" % [id, point.boucle])


## Pas et ambiances faits par synthèse (20/12) : chaque sol a ses quatre variantes, chaque lieu cité les entend.
func test_synthesised_grounds_and_loops_are_heard() -> void:
	for sol in ["pas_eau", "pas_pierre", "pas_metal", "pas_boue", "pas_sable"]:
		assert_eq((Audio.catalog.sound(sol).get("fichiers", []) as Array).size(), 4, sol)
	for pair: Array in [["gue_deux_rives", "pas_eau"], ["geoles_palais", "pas_pierre"], ["grand_fourneau", "pas_metal"],
			["digue_kossa", "pas_boue"], ["salines", "pas_sable"]]:
		assert_eq(PlaceSound2D.entry(pair[0]).get("pas"), pair[1], pair[0])
	for pair: Array in [["plaine_siege", 1], ["geoles_palais", 1], ["chambre_scellee", 2], ["porte_fleuve", 2]]:
		var loops := _sounds(_place(pair[0])).find_children("Eau_*", "AudioStreamPlayer2D", false, false)
		assert_eq(loops.size(), pair[1], "boucles posées dans %s" % pair[0])


## Enregistrement du 14/12 : les coups, la musique et les ambiances ajoutés saturaient la sortie.
func test_master_output_is_limited() -> void:
	var limiter := AudioServer.get_bus_effect(0, 0) as AudioEffectHardLimiter
	assert_not_null(limiter, "limiteur sur la sortie")
	assert_true(AudioServer.is_bus_effect_enabled(0, 0))
	assert_lte(limiter.ceiling_db, -1.0)
