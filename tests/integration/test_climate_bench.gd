extends GutTest
## Banc d'essai du climat : un lieu en plein air prend son ciel, son soleil, son brouillard et
## sa météo des données, suit le niveau de graphismes et tient le budget de chaque niveau.

var place: Place


func _bench(region: String, moment: String) -> Place:
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/banc_climat.json"))
	var bench := Place.create(state)
	bench.climate_override = {"region": region, "moment": moment}
	add_child_autofree(bench)
	return bench


func after_each() -> void:
	Graphics.apply(Graphics.tiers.pick(OS.get_model_name(), false))


func test_bench_is_open_to_the_sky() -> void:
	place = _bench("capitale", "jour")
	assert_null(place.get_node_or_null("Salle/Plafond"), "pas de plafond en plein air")
	assert_false((place.get_node("Salle/MurNord").get_child(0) as MeshInstance3D).visible,
		"bords invisibles")
	assert_null(place.get_node_or_null("Lumieres/Ambiance"), "l'ambiance vient du climat")
	assert_not_null(place.get_node_or_null("Climat/Soleil"))
	var environment := (place.get_node("Climat/Ambiance") as WorldEnvironment).environment
	assert_eq(environment.background_mode, Environment.BG_SKY)
	assert_eq(place.climate.region, "capitale")


func test_bench_edges_still_hold_the_player() -> void:
	place = _bench("capitale", "jour")
	place.player.global_position = Vector3(0, 0, 28.5)
	place.player.forced_input = Vector2(0, -1)
	await wait_physics_frames(90)
	assert_lt(place.player.global_position.z, 30.0, "le bord invisible retient Kamé")


func test_night_has_a_moon() -> void:
	place = _bench("hautes_terres", "nuit")
	assert_not_null(place.get_node_or_null("Climat/Lune"))


func test_mist_lakes_morning_shows_mist_and_keeps_fog_on_low_tier() -> void:
	Graphics.apply("haut")
	place = _bench("lacs_de_brume", "matin")
	Graphics.apply_to_scene(place)
	assert_gt(place.get_node("Climat/Meteo").get_child_count(), 0, "nappes de brume")
	Graphics.apply("bas")
	Graphics.apply_to_scene(place)
	var environment := (place.get_node("Climat/Ambiance") as WorldEnvironment).environment
	assert_true(environment.fog_enabled, "la brume reste au niveau bas")
	assert_eq(place.get_node("Climat/Meteo").get_child_count(), 0, "plus de nappes au niveau bas")


func test_clear_day_fog_follows_the_tier() -> void:
	place = _bench("capitale", "jour")
	Graphics.apply("bas")
	Graphics.apply_to_scene(place)
	var environment := (place.get_node("Climat/Ambiance") as WorldEnvironment).environment
	assert_false(environment.fog_enabled, "un brouillard léger se coupe au niveau bas")


func test_rain_thins_when_the_player_lowers_the_tier() -> void:
	Graphics.apply("haut")
	place = _bench("lacs_de_brume", "jour")
	var rain := place.get_node("Climat/Meteo/Pluie") as GPUParticles3D
	var full := rain.amount
	Graphics.apply("bas")
	rain = place.get_node("Climat/Meteo/Pluie") as GPUParticles3D
	assert_lt(rain.amount, full)


func test_weather_follows_kame() -> void:
	place = _bench("lacs_de_brume", "jour")
	place.player.global_position = Vector3(6, 0, -4)
	await wait_process_frames(2)
	var weather := place.get_node("Climat/Meteo") as Node3D
	assert_almost_eq(weather.global_position.x, 6.0, 0.01)
	assert_almost_eq(weather.global_position.z, -4.0, 0.01)


func test_lightning_flashes_then_goes_dark() -> void:
	place = _bench("collines_de_fer", "soir")
	var sky := place.sky
	var flash := sky.get_node("Eclair") as DirectionalLight3D
	sky._time = 0.0
	sky._process(0.1)
	assert_true(flash.visible, "l'éclair luit au début de la période")
	sky._process(1.0)
	assert_false(flash.visible, "puis le ciel retombe")


func test_busiest_weather_fits_every_tier_budget() -> void:
	# Le moment le plus chargé en particules et en nappes, toutes régions confondues.
	var cat := ClimateCatalog.shared()
	var busiest := ["", "", -1]
	for region: String in cat.regions:
		for moment in cat.moments:
			var profile := SkyProfile.build(ClimateResolver.resolve(cat, region, "", moment, 1), "haut")
			var load_ := 0
			for effect: Dictionary in profile.effets:
				load_ += int(effect.get("quantite", 0)) + int(effect.get("nappes", 0)) * 100
			if load_ > int(busiest[2]):
				busiest = [region, moment, load_]
	place = _bench(busiest[0], busiest[1])
	var budget := PerfBudget.load_default()
	for tier in Graphics.tiers.order:
		Graphics.apply(tier)
		Graphics.apply_to_scene(place)
		var stats := SceneStats.collect(place)
		assert_eq(budget.overruns(tier, stats), [] as Array[String],
			"%s:%s au niveau %s : %s" % [busiest[0], busiest[1], tier, stats])


func test_saved_moment_sets_the_sky_and_launch_option_wins() -> void:
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/banc_climat.json"))
	state.moment = "nuit"
	place = Place.create(state)
	add_child_autofree(place)
	assert_eq(place.climate.moment, "nuit", "le moment de la partie")
	var forced := Place.create(state)
	forced.climate_override = {"moment": "matin"}
	add_child_autofree(forced)
	assert_eq(forced.climate.moment, "matin", "l'option de lancement l'emporte")
