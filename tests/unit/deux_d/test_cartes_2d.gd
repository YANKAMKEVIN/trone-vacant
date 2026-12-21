extends GutTest
## Chaque carte du jeu 2D (`data/deux_d/lieux/`) : saine, peinte, départ libre, et chaque
## déclencheur et acteur du récit posé hors des murs ; les déclencheurs qu'on va chercher sont
## atteignables depuis le départ.


func _maps() -> Array[MapLayout2D]:
	var out: Array[MapLayout2D] = []
	for file in DirAccess.get_files_at(MapLayout2D.ROOT):
		if file.ends_with(".json"):
			out.append(MapLayout2D.load_place(file.get_basename()))
	return out


func test_there_is_at_least_one_map() -> void:
	assert_gt(_maps().size(), 0)


func test_maps_are_sound_and_painted() -> void:
	for map in _maps():
		assert_eq(map.problems, [] as Array[String], map.id)
		assert_true(FileAccess.file_exists("res://data/lieux/%s.json" % map.id),
			"%s : le lieu du récit existe" % map.id)
		assert_false(map.layers.is_empty(), "%s : peinte" % map.id)
		for layer in map.layers:
			assert_true(ResourceLoader.exists(str(layer.image)), "%s : %s" % [map.id, layer.image])
		assert_false(map.blocked(map.spawn), "%s : départ hors des murs" % map.id)
		assert_false(str(map.place_data().get("nom", "")).is_empty(), "%s : nom repris du récit" % map.id)


func test_story_spots_are_reachable() -> void:
	for map in _maps():
		var grid := WalkGrid.build(map, Hero2D.BODY_RADIUS)
		for trigger in map.place_triggers(StoryCatalog.triggers(map.id)):
			if trigger.get("arrivee", false):
				continue
			var spot := map.to_px(Vector2(trigger.position[0], trigger.position[1]))
			assert_false(grid.path(map.spawn, spot).is_empty(), "%s : %s atteignable" % [map.id, trigger.id])
			var reach_px := (ContextTarget.new().reach + float(trigger.get("rayon", 0.0))) * map.scale.y
			var stand := grid.center(grid.nearest_free(spot))
			assert_lt(stand.distance_to(spot), reach_px, "%s : on peut se tenir près de %s" % [map.id, trigger.id])
		for actor in map.place_actors(StoryCatalog.actors(map.id)):
			var at := map.to_px(Vector2(actor.position[0], actor.position[1]))
			assert_false(map.blocked(at), "%s : acteur %s hors des murs (%s)" % [map.id, actor.id, at])


func test_story_triggers_of_each_map_are_all_placed_on_the_painting() -> void:
	# Un déclencheur qu'on va chercher et que le plan pose hors de la carte doit être replacé.
	for map in _maps():
		for trigger in map.place_triggers(StoryCatalog.triggers(map.id)):
			if trigger.get("arrivee", false):
				continue
			var spot := map.to_px(Vector2(trigger.position[0], trigger.position[1]))
			assert_true(Rect2(Vector2.ZERO, map.size).has_point(spot), "%s : %s sur la carte" % [map.id, trigger.id])


func test_story_arrivals_are_inside_the_map_and_free() -> void:
	# La Gorge des échos : le retour du chapitre 3 (« cour_novices@0.5,-24.0 ») posait Sika à l'entrée au lieu du
	# fond, et la meute du chapitre 4 se sautait.
	for map in _maps():
		var told: Dictionary = map.data.get("arrivees_recit", {})
		for key: String in told:
			var at := Vector2(float(told[key][0]), float(told[key][1]))
			assert_false(map.blocked(at), "%s : arrivée du récit %s hors des murs" % [map.id, key])
	var gorge := MapLayout2D.load_place("gorge_echos")
	var from_story := gorge.arrival("cour_novices", [0.5, -24.0])
	assert_ne(from_story, gorge.spawn, "retour du chapitre 3 : le fond de la Gorge, pas l'entrée")


func test_arrivals_are_free_and_away_from_doors() -> void:
	# Bug du bot 2D (École des Monts) : une arrivée posée contre la porte qu'on vient de passer
	# offrait aussitôt OUVRIR, et le bot faisait l'aller-retour sans fin.
	var reach := ContextTarget.new().reach
	for map in _maps():
		var arrivals: Dictionary = map.data.get("arrivees", {})
		for from_place: String in arrivals:
			var at := map.arrival(from_place, null)
			assert_false(map.blocked(at), "%s : arrivée depuis %s hors des murs" % [map.id, from_place])
			var at_m := map.to_m(at)
			for trigger in map.place_triggers(StoryCatalog.triggers(map.id)):
				if str(trigger.get("verbe", "")) != "OUVRIR":
					continue
				var spot := Vector2(trigger.position[0], trigger.position[1])
				assert_gt(at_m.distance_to(spot), reach + float(trigger.get("rayon", 0.0)),
					"%s : arrivée depuis %s loin de la porte %s" % [map.id, from_place, trigger.id])
