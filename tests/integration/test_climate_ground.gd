extends GutTest
## Le milieu sous les pieds de Kamé : vitesse, droit de courir et guet des ennemis, d'après les
## zones posées dans le lieu, le milieu entier et la météo du moment.

var place: Place


func _bench(region: String, moment: String, start: String = "banc_climat") -> Place:
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/%s.json" % start))
	var bench := Place.create(state)
	bench.climate_override = {"region": region, "moment": moment}
	add_child_autofree(bench)
	return bench


func _stand(at: Vector2, run: bool = false) -> void:
	place.player.global_position = Vector3(at.x, 0, at.y)
	place.player.running = run
	place.ground.refresh()


func test_room_without_climate_changes_nothing() -> void:
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/salle_du_trone.json"))
	place = Place.create(state)
	add_child_autofree(place)
	assert_null(place.ground)
	assert_eq(place.watch_range(6.0), 6.0)


func test_mud_and_dry_bed_change_the_speed() -> void:
	place = _bench("capitale", "jour")
	_stand(Vector2(14, 8))
	assert_eq(place.ground.zones, ["boue"] as Array[String])
	assert_almost_eq(place.player.speed_scale, 0.7, 0.001)
	_stand(Vector2(0, -1))
	assert_almost_eq(place.player.speed_scale, 1.15, 0.001, "lit à sec")
	_stand(Vector2(0, 18))
	assert_eq(place.player.speed_scale, 1.0, "hors zone")


func test_rope_bridge_forbids_running_only_in_the_wind() -> void:
	place = _bench("hautes_terres", "jour")
	_stand(Vector2(14, -14))
	assert_false(place.player.run_allowed, "vent fort sur le pont de corde")
	place.queue_free()
	place = _bench("capitale", "jour")
	_stand(Vector2(14, -14))
	assert_true(place.player.run_allowed, "sans vent, on court")


func test_tall_grass_hides_a_walker_not_a_runner() -> void:
	place = _bench("capitale", "jour")
	_stand(Vector2(-14, 8))
	assert_almost_eq(place.watch_range(6.0), 2.5, 0.001, "on marche dans les herbes")
	_stand(Vector2(-14, 8), true)
	assert_almost_eq(place.watch_range(6.0), 6.0, 0.001, "qui court se fait voir")


func test_mist_halves_the_watch() -> void:
	place = _bench("lacs_de_brume", "matin")
	_stand(Vector2(0, 18))
	assert_almost_eq(place.watch_range(6.0), 3.0, 0.001)
	_stand(Vector2(-14, 8))
	assert_almost_eq(place.watch_range(6.0), 1.25, 0.001, "herbes et brume : le plafond, puis la moitié")


func test_kame_really_slows_down_in_the_mud() -> void:
	place = _bench("capitale", "jour")
	var open := await _walk(Vector2(0, 18))
	var mud := await _walk(Vector2(14, 12))
	assert_almost_eq(mud / open, 0.7, 0.05, "%s m dans la boue, %s m ailleurs" % [mud, open])


func _walk(from: Vector2) -> float:
	place.player.global_position = Vector3(from.x, 0, from.y)
	place.player.velocity = Vector3.ZERO
	place.player.forced_input = Vector2(0, 1)
	await wait_physics_frames(30)
	var start := place.player.global_position
	await wait_physics_frames(30)
	place.player.forced_input = Vector2.ZERO
	var distance := place.player.global_position.distance_to(start)
	await wait_physics_frames(30)
	return distance


func test_guards_on_the_bench_watch_through_the_climate() -> void:
	place = _bench("capitale", "jour", "banc_climat_guet")
	var field := place.get_node("Rencontres") as EncounterField
	assert_eq(field.guards.size(), 1, "un groupe de gardes")
	place.player.global_position = Vector3(-14, 0, 12)
	await wait_physics_frames(3)
	var watch: EncounterWatch = field.guards[0]["watch"]
	assert_almost_eq(watch.sight_range, 2.5, 0.001, "Kamé marche (immobile) dans les herbes")


func test_outdoor_place_plays_its_ambience_and_follows_the_weather() -> void:
	place = _bench("lacs_de_brume", "matin")
	assert_not_null(place.ambience)
	assert_eq(place.ambience.playing("milieu"), "eau_lac")
	place.ambience.set_conditions(ClimateResolver.resolve(ClimateCatalog.shared(), "lacs_de_brume",
		"", "jour", 6))
	assert_eq(place.ambience.playing("meteo"), "pluie_forte", "l'averse arrive")


func test_throne_room_has_no_climate_ambience() -> void:
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/salle_du_trone.json"))
	place = Place.create(state)
	add_child_autofree(place)
	assert_null(place.ambience)
