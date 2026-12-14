extends GutTest
## Animaux des lieux peints : décor vivant, sans effet sur le jeu.


func after_each() -> void:
	Audio.stop_music()
	Audio.current_music = ""


func _place(id: String, moment: String = "jour") -> Place2D:
	var state := GameState.new()
	state.place = id
	state.moment = moment
	var place := Place2D.create(state)
	add_child_autofree(place)
	place.story.set_physics_process(false)
	return place


func test_birds_fly_to_the_farthest_spot_and_land() -> void:
	var spots: Array[Vector2] = [Vector2(0, 0), Vector2(900, 0), Vector2(0, 500)]
	var flock := Flock2D.create(spots, 4, 100.0, 7)
	assert_false(flock.advance(0.1, Vector2(600, 400)), "Kamé est loin : ils picorent")
	assert_true(flock.advance(0.1, Vector2(50, 0)), "il approche : envol")
	assert_eq(flock.spot, 1)
	for i in 30:
		flock.advance(0.05, Vector2(50, 0))
	assert_true(flock.birds.any(func(b: Dictionary) -> bool: return float(b.height) > 30.0), "en l'air")
	for i in 200:
		flock.advance(0.05, Vector2(50, 0))
	assert_false(flock.flying())
	for b in flock.birds:
		assert_eq(float(b.height), 0.0)
		assert_lt((b.at as Vector2).distance_to(spots[1]), 120.0)


func test_data_is_sound_in_every_place() -> void:
	for id: String in Fauna2D.data().lieux:
		var layout := MapLayout2D.load_place(id)
		assert_true(layout.problems.is_empty(), id)
		var image := load(str(layout.layers[0].image)) as Texture2D
		var frame := Rect2(Vector2.ZERO, image.get_size()).grow(1.0)
		for group: Dictionary in Fauna2D.data().lieux[id]:
			for zone: Array in group.get("zones", []):
				assert_true(frame.encloses(AmbienceData2D.rect_of(zone)), "%s : zone dans la peinture" % id)
			for p: Array in group.get("sol", []):
				var at := Vector2(float(p[0]), float(p[1])) * layout.size / image.get_size()
				assert_false(layout.blocked(at), "%s : %s posé dans un mur" % [id, p])
			if group.genre == "oiseaux":
				assert_true(Fauna2D.data().especes.has(group.espece))


func test_day_has_birds_and_night_has_none() -> void:
	var day := _place("ecole_monts").get_node("Faune") as Fauna2D
	assert_eq(day.flocks.size(), 1)
	assert_gt((day.get_node("Airs") as Drift2D).troops.size(), 2, "papillons et feuilles")
	var night := _place("ecole_monts", "nuit").get_node("Faune") as Fauna2D
	assert_eq(night.flocks.size(), 0, "la nuit, les oiseaux dorment")


func test_moths_circle_the_torches_and_fish_stay_in_the_pool() -> void:
	var fauna := _place("jardins_fleuve").get_node("Faune") as Fauna2D
	var genres := (fauna.get_node("Airs") as Drift2D).troops.map(func(t: Dictionary) -> String: return t.genre)
	assert_eq(genres.count("phalenes"), 2, "une ronde par torche")
	var pool: Dictionary = (fauna.get_node("Poissons") as Drift2D).troops[0]
	for i in 300:
		assert_true((pool.zone as Rect2).grow(1.0).has_point(Drift2D.wander(pool.zone, 0.4, i * 0.7)))
