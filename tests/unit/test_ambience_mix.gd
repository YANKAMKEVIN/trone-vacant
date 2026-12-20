extends GutTest
## Ambiances sonores du climat : quatre couches par région et par moment, la météo qui ajoute
## sa pluie ou son vent, rien en intérieur.

var cat: ClimateCatalog
var sounds: Dictionary


func before_all() -> void:
	cat = ClimateCatalog.shared()
	sounds = AmbienceMix.data()


func _mix(region: String, moment: String) -> Dictionary:
	return AmbienceMix.build(ClimateResolver.resolve(cat, region, "", moment, 1))


func test_every_region_and_moment_has_an_ambience_of_known_sounds() -> void:
	for region: String in cat.regions:
		for moment in cat.moments:
			var entry: Dictionary = sounds.ambiances.get(region, {}).get(moment, {})
			assert_false(entry.is_empty(), "%s, %s" % [region, moment])
			for layer in ["fond", "milieu", "vie"]:
				var id := String(entry.get(layer, ""))
				assert_true(id.is_empty() or sounds.boucles.has(id), "%s %s : %s" % [region, moment, id])
			for shot: String in entry.get("ponctuels", []):
				assert_true(sounds.ponctuels.has(shot), "%s %s : %s" % [region, moment, shot])
			assert_eq(String(cat.regions[region].ambiance[moment]), "%s_%s" % [region, moment],
				"l'ambiance de regions.json est celle de ce moment")


func test_weather_sounds_are_known() -> void:
	for weather: String in sounds.meteo:
		var effect: Dictionary = sounds.meteo[weather]
		var loop := String(effect.get("boucle", ""))
		assert_true(loop.is_empty() or sounds.boucles.has(loop), weather)
		for shot: String in effect.get("ponctuels", []):
			assert_true(sounds.ponctuels.has(shot), weather)


func test_rain_adds_its_layer() -> void:
	var mix := _mix("lacs_de_brume", "jour")
	assert_eq(mix.couches.meteo, "pluie_forte", "l'averse de midi")
	assert_eq(mix.couches.milieu, "eau_lac")
	assert_eq(_mix("lacs_de_brume", "nuit").couches.meteo, "", "nuit sans pluie")


func test_strong_wind_replaces_the_background_wind() -> void:
	var mix := _mix("hautes_terres", "jour")
	assert_eq(mix.couches.meteo, "vent_fort")
	assert_eq(mix.couches.fond, "", "jamais deux vents à la fois")


func test_dry_storm_rumbles_far_away() -> void:
	assert_true("tonnerre_lointain" in _mix("collines_de_fer", "soir").ponctuels)


func test_indoors_is_silent() -> void:
	var conditions := ClimateResolver.resolve(cat, "capitale", "salle_du_trone", "jour", 1)
	var mix := AmbienceMix.build(conditions)
	for layer in AmbienceMix.LAYERS:
		assert_eq(mix.couches[layer], "", layer)
	assert_eq(AmbienceMix.build({}).ponctuels, [] as Array[String])


func test_only_changed_layers_fade() -> void:
	var morning := _mix("lacs_de_brume", "matin")
	var noon := _mix("lacs_de_brume", "jour")
	var changed := AmbienceMix.changed_layers(morning, noon)
	assert_true("meteo" in changed and "vie" in changed)
	assert_false("milieu" in changed, "le lac reste le lac")
	assert_eq(AmbienceMix.changed_layers({}, noon), AmbienceMix.LAYERS, "au départ, tout entre")


func test_every_sound_file_is_imported() -> void:
	for group in ["boucles", "ponctuels"]:
		for id: String in sounds[group]:
			var path := String(sounds[group][id].fichier)
			assert_true(ResourceLoader.exists(path), "%s : %s" % [id, path])


func test_leaving_a_place_fades_its_ambience_out_instead_of_cutting_it() -> void:
	var player := AmbiencePlayer.create(ClimateResolver.resolve(cat, "capitale", "", "jour", 1))
	add_child_autofree(player)
	await wait_physics_frames(2)
	player.fade_out(0.1)
	assert_false(player.is_processing(), "plus de ponctuel pendant le départ")
	await get_tree().create_timer(0.4, true).timeout
	for layer in AmbienceMix.LAYERS:
		var p := player.get_node("Couche_" + layer) as AudioStreamPlayer
		assert_true(not p.playing or p.volume_db <= AmbiencePlayer.SILENT_DB + 0.5, layer)
