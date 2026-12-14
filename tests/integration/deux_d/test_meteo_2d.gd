extends GutTest
## Météo des lieux peints ([Weather2D]) : celle du récit, la même qu'en 3D ; rien en intérieur ;
## un éclair éclaire tout le lieu, feux peints compris ; chaque météo du climat sait se dessiner.

func after_each() -> void:
	Audio.stop_music()
	Audio.current_music = ""


func _place(id: String, lighting: String = "", moment: String = "") -> Place2D:
	var state := GameState.new()
	state.place = id
	state.moment = moment
	if not lighting.is_empty():
		state.flags[Place.LIGHTING_FLAG] = lighting
	var place := Place2D.create(state)
	add_child_autofree(place)
	return place


func _ids(place: Place2D) -> Array:
	var weather := place.get_node_or_null("Meteo") as Weather2D
	return [] if weather == null else weather.effects.map(func(e: Dictionary) -> String: return str(e.id))


func test_each_place_shows_the_weather_of_the_story() -> void:
	assert_eq(_ids(_place("ecole_monts", "", "matin")), ["brume_froide"])
	assert_eq(_ids(_place("ecole_monts", "", "jour")), [], "grand jour : ciel clair")
	assert_eq(_ids(_place("grande_cour", "fete")), [], "la fête, au soir")
	assert_eq(_ids(_place("grande_cour", "nuit")), ["eclairs_chaleur"], "la nuit du coup")
	assert_eq(_ids(_place("refuge_maitres")), [], "rien en intérieur")


func test_lightning_lights_the_painted_fires_with_the_place() -> void:
	var place := _place("grande_cour", "nuit")
	await wait_frames(2)
	var weather := place.get_node("Meteo") as Weather2D
	var light := place.get_node("Eclairage") as CanvasModulate
	var rest := light.color
	weather._time = 0.17
	weather._process(0.0)
	assert_gt(light.color.get_luminance(), rest.get_luminance() + 0.1)
	for fire in place.get_node("Ambiance").find_children("Feu_*", "Polygon2D", false, false):
		var ambient: Vector3 = ((fire as Polygon2D).material as ShaderMaterial).get_shader_parameter("ambient")
		assert_almost_eq(ambient, Vector3(light.color.r, light.color.g, light.color.b), Vector3.ONE * 0.001, "pas de carré sombre")
	weather._time = 3.0
	weather._process(0.0)
	assert_almost_eq(light.color.get_luminance(), rest.get_luminance(), 0.001, "puis la nuit revient")


func test_every_weather_of_the_climate_draws_something() -> void:
	for id: String in SkyProfile.render_data().meteo:
		var found := Weather2D.effects_of({"meteo": [id], "lumiere": {}}, "haut")
		if found.is_empty():
			assert_eq(str(SkyProfile.render_data().meteo[id].famille), "voile", id)
			continue
		var node := Weather2D.create(found, Vector2(1920, 1080), 1.0)
		add_child_autofree(node)
		assert_gt(node.get_child_count(), 0, id)


func test_low_tier_and_indoors_stay_light() -> void:
	assert_eq(Weather2D.effects_of({"meteo": ["brume_froide", "fumee"], "lumiere": {}}, "bas"), [] as Array[Dictionary])
	assert_eq(Weather2D.effects_of({"meteo": ["averse"], "lumiere": {}, "interieur": true}, "haut"), [] as Array[Dictionary])
