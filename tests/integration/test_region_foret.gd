extends GutTest
## Région continue de la Forêt des Racines (tools/region/foret.py) : relief lu d'avance, chemins
## praticables, pont de racines, eau qui descend de la source au gué. Le parcours entier est joué par le bot
## (`tools/bot.sh foret_region --depart=foret_region`).

const PLACE: String = "foret_region"
const MAX_SLOPE: float = 0.8


func _piece(layout: RoomLayout, id: String) -> Dictionary:
	return layout.data.batisses.filter(func(b: Dictionary) -> bool: return b.id == id)[0]


func test_map_and_start_match_the_lisiere() -> void:
	var layout := RoomLayout.load_place(PLACE)
	assert_not_null(layout.region)
	assert_almost_eq(layout.region.half() * 2.0, layout.size.x, 0.01)
	assert_almost_eq(layout.ground_y(0.0, 141.0), 9.0, 0.3)
	assert_almost_eq(layout.ground_y(6.0, 5.0), 2.0, 0.3, "Ekok est à plat")


func test_bot_path_is_never_too_steep() -> void:
	var layout := RoomLayout.load_place(PLACE)
	var route := BotRoute.load_route(PLACE)
	var deck := _piece(layout, "pont_racines")
	for i in range(1, route.waypoints.size()):
		var a := route.waypoints[i - 1]
		var b := route.waypoints[i]
		var count := maxi(1, ceili(a.distance_to(b)))
		for k in count:
			var p := a.lerp(b, float(k) / count)
			var q := a.lerp(b, float(k + 1) / count)
			# Le tablier franchit la rivière : contrôlé plus bas.
			if absf(p.x - deck.position[0]) < 13.0 and absf(p.y - deck.position[2]) < 3.0:
				continue
			var rise := absf(layout.ground_y(q.x, q.y) - layout.ground_y(p.x, p.y))
			assert_lt(rise / maxf(p.distance_to(q), 0.01), MAX_SLOPE, "pente en %s" % p)


## Trouvé par le bot : le sentier arrivait à côté du tablier, et le héros tombait dans la rivière.
func test_root_bridge_is_level_with_its_path() -> void:
	var layout := RoomLayout.load_place(PLACE)
	var deck := _piece(layout, "pont_racines")
	var top := float(deck.position[1])  # le dessus du tablier est à z = 0 de la pièce
	var middle := Vector2(deck.position[0], deck.position[2])
	assert_lt(layout.ground_y(middle.x, middle.y), top - 4.0, "la rivière passe dessous")
	for side: float in [-1.0, 1.0]:
		var edge := middle.x + side * (float(deck.taille[0]) / 2.0 - 0.2)
		for away: float in [-1.0, 0.0, 1.0]:
			assert_between(top - layout.ground_y(edge, middle.y + away), 0.0, 0.09, "berge en x = %s" % edge)


## L'histoire de l'eau : elle descend du barrage au gué d'Ekok, puis sort au sud.
func test_river_runs_down_from_the_dam_to_the_ford() -> void:
	var layout := RoomLayout.load_place(PLACE)
	var dam := _piece(layout, "barrage")
	assert_gt(layout.ground_y(-145.0, -14.0), layout.ground_y(-116.0, -14.0) + 3.0, "l'eau est retenue plus haut")
	assert_gt(float(dam.position[1]) + 5.4, layout.ground_y(-145.0, -14.0) - 0.5)
	assert_gt(layout.ground_y(-102.0, -1.0), layout.ground_y(-34.0, 66.0))
	assert_gt(layout.ground_y(-34.0, 66.0), layout.ground_y(-44.0, 140.0))


## Lignes de vue comptées aux deux niveaux : la lisière, Ekok, le vieux fromager, le ravin, le sommet (toute la forêt).
func test_forest_keeps_its_budget() -> void:
	var budget := PerfBudget.load_default()
	for tier: String in ["moyen", "haut"]:
		Graphics.apply(tier)
		var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/foret_region.json"))
		var place := Place.create(state)
		add_child_autofree(place)
		await wait_physics_frames(6)
		Graphics.apply_to_scene(place)
		for spot: Vector2 in [Vector2(0, 141), Vector2(0, 34), Vector2(96, 56), Vector2(-88, -2), Vector2(2, -102)]:
			var eye := Vector3(spot.x, place.layout.ground_y(spot.x, spot.y) + 3.0, spot.y)
			var stats := SceneStats.collect(place, eye)
			gut.p("%s %s : %s" % [tier, spot, stats])
			assert_eq(budget.overruns(tier, stats), [] as Array[String], "%s %s" % [tier, spot])
		place.free()
