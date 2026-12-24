extends GutTest
## Règles communes aux régions continues (tools/region/atelier.py) : budget aux deux niveaux depuis les points les plus chargés, chemins
## jamais trop raides, pièces connues du jeu. Une région nouvelle s'ajoute à [constant SPOTS].

const SPOTS := {
	"foret_region": [Vector2(0, 141), Vector2(0, 34), Vector2(96, 56), Vector2(-88, -2), Vector2(2, -102)],
	"collines_region": [Vector2(0, 141), Vector2(0, 34), Vector2(62, 2), Vector2(-117, -14), Vector2(0, -74)],
	"fleuve_region": [Vector2(0, 141), Vector2(0, 40), Vector2(-60, 12), Vector2(78, 34), Vector2(90, -20)],
	"monts_region": [Vector2(0, 141), Vector2(0, 40), Vector2(36, 12), Vector2(0, -50), Vector2(-64, 30), Vector2(78, -32), Vector2(-79, -77)],
	"source_region": [Vector2(-58, -30), Vector2(-45, -80), Vector2(-92, -30), Vector2(-83, 46), Vector2(-98, 92), Vector2(24, 14), Vector2(97, 86), Vector2(99, 4)],
	"gue_region": [Vector2(121, 137), Vector2(69, 65), Vector2(35, 8), Vector2(0, 5), Vector2(92, -76), Vector2(-86, -82), Vector2(-72, 108)],
	"capitale_region": [Vector2(0, 134), Vector2(0, 74), Vector2(0, 20), Vector2(0, -14), Vector2(0, -66), Vector2(-54, -56), Vector2(56, -96), Vector2(92, -14), Vector2(-100, 82)],
	"lacs_region": [Vector2(0, 141), Vector2(0, 46), Vector2(68, 14), Vector2(26, -99), Vector2(-65, -16), Vector2(-85, -94)],
	"terres_region": [Vector2(0, 141), Vector2(0, 40), Vector2(70, 0), Vector2(0, -66), Vector2(-98, 12), Vector2(-70, -97)],
}
const MAX_SLOPE: float = 0.8


func test_budget_from_the_busiest_places() -> void:
	var budget := PerfBudget.load_default()
	for region: String in SPOTS:
		for tier: String in ["moyen", "haut"]:
			Graphics.apply(tier)
			var place := Place.create(GameState.from_dict(DataFile.load_dict("res://data/debug_start/%s.json" % region)))
			add_child_autofree(place)
			await wait_physics_frames(6)
			Graphics.apply_to_scene(place)
			for spot: Vector2 in SPOTS[region]:
				var eye := Vector3(spot.x, place.layout.ground_y(spot.x, spot.y) + 3.0, spot.y)
				var stats := SceneStats.collect(place, eye)
				gut.p("%s %s %s : %s" % [region, tier, spot, stats])
				assert_eq(budget.overruns(tier, stats), [] as Array[String], "%s %s %s" % [region, tier, spot])
			place.free()


func test_the_whole_tour_is_never_too_steep() -> void:
	for region: String in SPOTS:
		var layout := RoomLayout.load_place(region)
		var bridges: Array = RegionStory.of(region).get("ponts", [])
		var steps: PackedVector2Array = BotRoute.load_route(region).waypoints
		for i in range(1, steps.size()):
			var far := steps[i - 1].distance_to(steps[i])
			for k in ceili(far / 2.0):
				var a := steps[i - 1].move_toward(steps[i], k * 2.0)
				var b := steps[i - 1].move_toward(steps[i], minf(k * 2.0 + 2.0, far))
				if b.distance_to(a) < 1.0 or bridges.any(func(r: Array) -> bool: return Rect2(r[0] - 3.0, r[1] - 3.0, r[2] - r[0] + 6.0, r[3] - r[1] + 6.0).has_point(a)):
					continue
				assert_lt(absf(layout.ground_y(b.x, b.y) - layout.ground_y(a.x, a.y)) / b.distance_to(a), MAX_SLOPE + 0.12, "%s vers %s" % [region, b])


func test_every_piece_has_its_three_models() -> void:
	for region: String in SPOTS:
		var data := RoomLayout.load_place(region).data
		var kinds := {}
		for piece: Dictionary in data.batisses:
			kinds[str(piece.type)] = true
		for sow: Dictionary in data.semis_region:
			kinds[str(sow.piece)] = true
		for kind: String in kinds:
			for suffix in ["", "_haut", "_loin"]:
				assert_true(ResourceLoader.exists(KitWind.file(kind, suffix)), kind + suffix)
