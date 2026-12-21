extends GutTest
## Cartes du jeu 2D ([MapLayout2D]) : lecture, plan mètres ↔ px, replacement des déclencheurs
## et des acteurs du récit, murs, arrivées.


func _map() -> MapLayout2D:
	return MapLayout2D.from_dict({
		"id": "essai", "taille": [1000, 800],
		"plan": {"origine": [500, 400], "echelle": [100, 50]},
		"murs": [[[0, 0], [1000, 0], [1000, 100], [0, 100]]],
		"depart": {"position": [500, 700], "regard_deg": 90},
		"declencheurs": {"b": {"position": [300, 300], "rayon": 0.5}, "c": {"absent": true}},
		"arrivees": {"ailleurs": [900, 700]},
		"arrivees_recit": {"ailleurs@0.5,-24.0": [400, 600]},
	})


func test_reads_a_map() -> void:
	var map := _map()
	assert_eq(map.problems, [] as Array[String])
	assert_eq(map.size, Vector2(1000, 800))
	assert_eq(map.walls.size(), 1)
	assert_eq(map.spawn, Vector2(500, 700))
	assert_almost_eq(map.spawn_yaw, PI / 2.0, 0.001)


func test_plan_round_trip() -> void:
	var map := _map()
	assert_eq(map.to_px(Vector2(2, -4)), Vector2(700, 200))
	assert_eq(map.to_m(Vector2(700, 200)), Vector2(2, -4))


func test_story_triggers_follow_the_plan_unless_moved() -> void:
	var story: Array[Dictionary] = [
		{"id": "a", "position": [1.0, 2.0], "rayon": 1.0, "recit": "x"},
		{"id": "b", "position": [9.0, 9.0], "rayon": 1.0, "recit": "y"},
		{"id": "c", "position": [0.0, 0.0], "rayon": 1.0, "recit": "z"},
	]
	var placed := _map().place_triggers(story)
	assert_eq(placed.size(), 2, "« absent » retire le déclencheur")
	assert_eq(placed[0].position, [1.0, 2.0], "sans replacement, la position du récit reste")
	assert_eq(placed[1].position, [-2.0, -2.0], "replacé en px puis rendu en mètres")
	assert_eq(placed[1].rayon, 0.5)
	assert_eq(story[1].position, [9.0, 9.0], "le récit partagé n'est jamais modifié")


func test_walls_and_edges_block() -> void:
	var map := _map()
	assert_true(map.blocked(Vector2(500, 50)))
	assert_true(map.blocked(Vector2(-1, 400)))
	assert_false(map.blocked(Vector2(500, 400)))


func test_arrival_prefers_the_named_entry() -> void:
	var map := _map()
	assert_eq(map.arrival("ailleurs", [0, 0]), Vector2(900, 700))
	assert_eq(map.arrival("autre", [1.0, 2.0]), Vector2(600, 500))
	assert_eq(map.arrival("autre", null), Vector2(500, 700))


func test_broken_map_reports_problems() -> void:
	var map := MapLayout2D.from_dict({"murs": [[[0, 0], [1, 1]]], "couches": [{}]})
	assert_true(map.problems.size() >= 3, str(map.problems))


func test_walk_grid_finds_a_path_around_a_wall() -> void:
	var map := MapLayout2D.from_dict({"id": "g", "taille": [600, 600],
		"murs": [[[0, 280], [480, 280], [480, 320], [0, 320]]]})
	var grid := WalkGrid.build(map, 10.0)
	var path := grid.path(Vector2(100, 100), Vector2(100, 500))
	assert_gt(path.size(), 2)
	for point in path:
		assert_false(map.blocked(point), "le chemin évite le mur : %s" % point)
	assert_gt(path[path.size() / 2].x, 480.0 - 24.0, "il contourne par la droite")


func test_zoom_defaults_to_one_and_is_read() -> void:
	assert_eq(_map().zoom, 1.0, "sans zoom : la peinture à 1:1")
	var narrow := MapLayout2D.from_dict({"id": "etroit", "taille": [1143, 2048], "zoom": 2.0})
	assert_eq(narrow.zoom, 2.0)
	var broken := MapLayout2D.from_dict({"id": "nul", "taille": [100, 100], "zoom": 0})
	assert_eq(broken.zoom, 1.0)
	assert_false(broken.problems.is_empty(), "un zoom nul est signalé")


func test_figure_size_defaults_to_one_and_is_read() -> void:
	assert_eq(_map().figure_size, 1.0)
	var big := MapLayout2D.from_dict({"id": "salle", "taille": [100, 100], "taille_figures": 1.4})
	assert_almost_eq(big.figure_size, 1.4, 0.001)
	var broken := MapLayout2D.from_dict({"id": "nul", "taille": [100, 100], "taille_figures": 0})
	assert_eq(broken.figure_size, 1.0)
	assert_false(broken.problems.is_empty(), "une taille nulle est signalée")


func test_painted_maps_where_bodies_looked_small_are_enlarged() -> void:
	# Kevin : « les personnages paraissent un tout petit peu petits » (salle du trône, portes,
	# jardins, grande cour) : leurs corps suivent la taille des portes et torches peintes.
	for id in ["salle_du_trone", "portes_veilleuses", "jardins_fleuve", "grande_cour"]:
		assert_gt(MapLayout2D.load_place(id).figure_size, 1.2, id)


func test_narrow_places_zoom_to_cover_the_screen() -> void:
	# Contrôle du 14/12 : zones noires autour des lieux plus étroits que l'écran.
	var room := MapLayout2D.load_place("appartements_aube")
	var view := Vector2(2340, 1080)
	var z := room.cover_zoom(view)
	assert_gte(room.size.x * z, view.x, "la peinture couvre la largeur")
	assert_gte(room.size.y * z, view.y, "et la hauteur")
	var wide := MapLayout2D.load_place("grande_cour")
	assert_eq(wide.cover_zoom(view), wide.zoom, "une grande peinture garde son zoom")
	for id in ["couloir_servantes", "foret_fleuve", "sentier_brumes"]:
		var m := MapLayout2D.load_place(id)
		assert_gte(m.size.x * m.cover_zoom(view), view.x, id)


func test_cut_away_room_never_shows_its_black_edges() -> void:
	# Les appartements sont peints en coupe : du noir tout autour. La caméra reste dans le cadre.
	var room := MapLayout2D.load_place("appartements_aube")
	assert_lt(room.frame.size.x, room.size.x, "cadre plus petit que la peinture")
	var z := room.cover_zoom(Vector2(2340, 1080))
	assert_gte(room.frame.size.x * z, 2340.0)
	assert_gte(room.frame.size.y * z, 1080.0)
	assert_eq(MapLayout2D.load_place("grande_cour").frame.size, MapLayout2D.load_place("grande_cour").size, "sans cadre : toute la carte")


func test_story_arrival_beats_place_arrival_only_for_its_own_step() -> void:
	var map := _map()
	assert_eq(map.arrival("ailleurs", [0.5, -24.0]), Vector2(400, 600), "le pas précis du récit a son arrivée")
	assert_eq(map.arrival("ailleurs", [0.5, -23.0]), Vector2(900, 700), "un autre pas garde l'arrivée du lieu")
	assert_eq(map.arrival("ailleurs", null), Vector2(900, 700))
