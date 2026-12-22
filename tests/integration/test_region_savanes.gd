extends GutTest
## Région continue des Hautes Savanes en volumes gris (tools/region/savanes.py) : relief lu d'avance,
## chemins praticables, combats sur du plat, pont à hauteur, budget. Le parcours entier est joué par
## le bot (`tools/bot.sh savanes_region --depart=savanes_region`).

const PLACE: String = "savanes_region"
## Au-delà, le corps du héros glisse (45°) ; on garde une marge.
const MAX_SLOPE: float = 0.8


func after_each() -> void:
	Graphics.apply(Graphics.tiers.pick(OS.get_model_name(), false))


func _layout() -> RoomLayout:
	return RoomLayout.load_place(PLACE)


func test_map_is_read_and_rejects_a_broken_file() -> void:
	var layout := _layout()
	assert_not_null(layout.region)
	assert_true(layout.has_relief())
	assert_almost_eq(layout.region.half() * 2.0, layout.size.x, 0.01)
	assert_almost_eq(layout.ground_y(0.0, 141.0), 24.0, 0.3, "le haut du col")
	assert_null(RegionMap.from_data({"id": "vide", "cote": 3, "hauteurs": "", "matieres": ""}))
	assert_push_error("Région illisible")


func test_bot_path_is_never_too_steep() -> void:
	var layout := _layout()
	var route := BotRoute.load_route(PLACE)
	for i in range(1, route.waypoints.size()):
		var a := route.waypoints[i - 1]
		var b := route.waypoints[i]
		var count := maxi(1, ceili(a.distance_to(b)))
		for k in count:
			var p := a.lerp(b, float(k) / count)
			var q := a.lerp(b, float(k + 1) / count)
			# Le pont franchit le ravin : son tablier est contrôlé plus bas.
			if absf(p.x - 75.5) < 12.0 and absf(p.y) < 3.0:
				continue
			var rise := absf(layout.ground_y(q.x, q.y) - layout.ground_y(p.x, p.y))
			assert_lt(rise / maxf(p.distance_to(q), 0.01), MAX_SLOPE, "pente en %s" % p)


func test_fights_stand_on_level_ground() -> void:
	var layout := _layout()
	for entry: Dictionary in DataFile.load_dict(EncounterField.PATH % PLACE).rencontres:
		var at := Vector2(entry.terrain.centre[0], entry.terrain.centre[1])
		for i in 12:
			var edge := at + Vector2.RIGHT.rotated(TAU * i / 12.0) * 5.0
			assert_almost_eq(layout.ground_y(edge.x, edge.y), layout.ground_y(at.x, at.y), 0.25, str(entry.id))


## Trouvé par le bot : le tablier s'était posé au fond du ravin, puis un rebord arrêtait le héros.
func test_bridge_spans_the_ravine_level_with_its_banks() -> void:
	var layout := _layout()
	var deck: Dictionary = layout.data.batisses.filter(func(b: Dictionary) -> bool: return b.id == "pont")[0]
	var top := float(deck.position[1])
	assert_true(bool(deck.absolu))
	assert_lt(layout.ground_y(75.0, 0.0), top - 3.0, "le vide est dessous")
	for x: float in [64.5, 86.5]:
		assert_almost_eq(layout.ground_y(x, 0.0), top, 0.08, "berge en x = %s" % x)


## Décor modelé : plus de volume gris visible, et chaque pièce a sa version lointaine.
func test_every_piece_is_modelled_and_has_a_far_version() -> void:
	var layout := _layout()
	var grey: Array = layout.data.blocs.filter(func(b: Dictionary) -> bool: return not bool(b.get("cache", false)))
	assert_eq(grey.map(func(b: Dictionary) -> String: return b.id), [], "aucun volume provisoire")
	for kind in KitWind.TYPES:
		assert_true(ResourceLoader.exists(KitWind.DIR % (kind + "_loin")), kind)


## La prairie suit le héros : des cases autour de lui, aucune au loin, rien sur les chemins ; le mil en rangs.
func test_grass_follows_the_hero_and_leaves_the_road_bare() -> void:
	Graphics.apply("moyen")
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/savanes_region.json"))
	var place := Place.create(state)
	add_child_autofree(place)
	var grass := place.get_node("Herbes") as RegionGrass
	grass._process(0.0)
	for spot: Vector2 in [Vector2(-60, 40), Vector2(23, 51)]:
		grass.refresh(spot, 999)
		assert_gt(grass.get_child_count(), 4, "de l'herbe ou du mil en %s" % spot)
		for key: Vector2i in grass.cells:
			assert_lt(((Vector2(key) + Vector2.ONE * 0.5) * RegionGrass.CELL).distance_to(spot), grass.reach + 26.0)
	assert_gt(grass.ground(Vector2(0, 45)).r, 0.6, "la route de la porte sud est battue")
	assert_gt(grass.ground(Vector2(23, 51)).g, 0.6, "le champ est cultivé")
	assert_gt(grass.ground(Vector2(75, 12)).b, 0.6, "le lit du ravin est en sable")


## Un acacia ou une pièce posée sur la route arrêterait le héros.
func test_road_is_clear_of_pieces() -> void:
	var layout := _layout()
	var route := BotRoute.load_route(PLACE)
	for spec: Dictionary in layout.data.batisses:
		if spec.type in ["enceinte_vent", "porte_vent", "pont_vent", "grand_grenier"]:
			continue
		var at := Vector2(spec.position[0], spec.position[2])
		var shape: Dictionary = KitWind.SHAPES.get(spec.type, {})
		var radius := float(shape.get("rayon", 0.0)) * float(spec.taille[0]) / float(shape.get("largeur", 1.0))
		for i in range(1, route.waypoints.size()):
			var near := Geometry2D.get_closest_point_to_segment(at, route.waypoints[i - 1], route.waypoints[i])
			assert_gt(near.distance_to(at), radius + 0.35, "%s sur la route" % spec.id)


func test_region_keeps_its_budget() -> void:
	var budget := PerfBudget.load_default()
	for tier: String in ["moyen", "haut"]:
		Graphics.apply(tier)
		var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/savanes_region.json"))
		var place := Place.create(state)
		add_child_autofree(place)
		await wait_physics_frames(6)
		Graphics.apply_to_scene(place)
		# Vue depuis cinq endroits : le col, la place, le pont, le sommet du Vent, le Grand Grenier.
		for spot: Vector2 in [Vector2(0, 141), Vector2(0, 10), Vector2(75, 0), Vector2(-131, -12), Vector2(0, -93)]:
			var eye := Vector3(spot.x, place.layout.ground_y(spot.x, spot.y) + 3.0, spot.y)
			var stats := SceneStats.collect(place, eye)
			gut.p("%s %s : %s" % [tier, spot, stats])
			assert_eq(budget.overruns(tier, stats), [] as Array[String], "%s %s" % [tier, spot])
		place.free()


## Décision de Kevin du 22 décembre : Alma plane, Kamé court.
func test_kame_sprints_across_a_region_and_his_party_keeps_up() -> void:
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/savanes_region.json"))
	state.position = Vector3(0, 0, 30)
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(4)
	var hero := place.player
	assert_true(hero.sprint_allowed)
	hero.forced_input = Vector2(0, 1)
	hero.forced_run = true
	await wait_physics_frames(30)
	assert_false(hero.motor.sprinting(), "il faut d'abord courir un moment")
	await wait_physics_frames(75)
	assert_true(hero.motor.sprinting())
	assert_gt(hero.ground_speed(), hero.motor.sprint_speed, "le Vent appris le porte plus vite")
	for f: Dictionary in place.followers.followers:
		assert_lt((f.body as Node3D).global_position.distance_to(hero.global_position), 7.0, str(f.id))
	hero.forced_input = Vector2.ZERO
	await wait_physics_frames(10)
	assert_false(hero.motor.sprinting(), "la course retombe à l'arrêt")
