extends GutTest
## Tracé des routes ([TrailLayout], [TrailField]) : courbes qui passent par leurs points,
## praticable, hauteurs, paliers, règles de validation, bords fermés, semis hors des voies.

const BASIC := {
	"voies": [
		{"id": "route", "role": "principale", "largeur": 2.0, "accotement": 1.0,
			"points": [[0, 10, 0], [4, 0, 1.0], [0, -10, 2.0]]},
		{"id": "impasse", "role": "cul_de_sac", "depuis": "route", "largeur": 1.6, "accotement": 0.6,
			"points": [[4.5, 0, 1.0], [9, -2, 1.0]]},
	],
	"clairieres": [{"id": "palier", "centre": [0, -10], "rayon": 3.0, "y": 2.0}],
	"herbes": [{"id": "touffe", "centre": [6, 3], "rayon": 1.5}],
	"talus": {"hauteur": 2.0, "largeur": 4.0, "bruit": 0.0},
	"marge": 4.0,
}


func _trail(source: Dictionary = BASIC) -> TrailLayout:
	return TrailLayout.from_data(source)


func test_curve_passes_through_every_point() -> void:
	var points: Array[Vector3] = [Vector3(0, 0, 0), Vector3(3, 1, 4), Vector3(-2, 2, 8)]
	var samples := TrailLayout.catmull_rom(points, 0.5)
	for p in points:
		var nearest := INF
		for s in samples:
			nearest = minf(nearest, s.distance_to(p))
		assert_almost_eq(nearest, 0.0, 0.001, "la courbe passe par %s" % p)
	assert_eq(samples[0], points[0])
	assert_eq(samples[-1], points[-1])


func test_samples_are_close_together() -> void:
	var v := _trail().voie("route")
	var samples: PackedVector3Array = v.samples
	for i in range(1, samples.size()):
		assert_lt(samples[i].distance_to(samples[i - 1]), 1.0)


func test_walkable_inside_the_corridor_only() -> void:
	var trail := _trail()
	assert_true(trail.walkable(Vector2(0, 10), 0.5), "sur la route")
	assert_true(trail.walkable(Vector2(8.5, -1.8), 0.3), "au bout de l'impasse")
	assert_true(trail.walkable(Vector2(0, -10), 2.5), "dans la clairière")
	assert_false(trail.walkable(Vector2(-6, 0)), "loin de la route")
	assert_true(trail.segment_walkable(Vector2(0, 10), Vector2(1.5, 6), 0.3))
	assert_false(trail.segment_walkable(Vector2(0, 10), Vector2(-6, 0), 0.3))


func test_height_follows_the_way() -> void:
	var trail := _trail()
	assert_almost_eq(float(trail.probe(Vector2(0, 10)).y), 0.0, 0.01)
	assert_almost_eq(float(trail.probe(Vector2(4, 0)).y), 1.0, 0.05)
	assert_almost_eq(float(trail.probe(Vector2(0, -10)).y), 2.0, 0.01)
	var field := TrailField.build(trail, Vector2(30, 30))
	assert_almost_eq(field.height_at(Vector2(4, 0)), 1.0, 0.05)
	assert_gt(field.height_at(Vector2(-12, 0)), 1.5, "le talus monte hors de la route")


func test_plateau_is_flat_and_slope_is_not() -> void:
	var trail := _trail()
	assert_true(trail.flat(Vector2(0, -10), 2.5), "la clairière est un palier")
	assert_false(trail.flat(Vector2(2, 5), 2.0), "la route monte")


func test_grass_patch() -> void:
	var trail := _trail()
	assert_true(trail.in_grass(Vector2(6.5, 3)))
	assert_false(trail.in_grass(Vector2(0, 10)))


func test_valid_trail_has_no_problem() -> void:
	assert_eq(_trail().validate(Vector2(30, 30)), [] as Array[String])


func test_validation_catches_mistakes() -> void:
	var source := BASIC.duplicate(true)
	source.voies.append({"id": "mur", "role": "escalier", "points": [[0, 0, 0], [0, 2, 3.0]]})
	source.voies.append({"id": "perdue", "role": "fourche", "depuis": "route",
		"points": [[-8, 8], [-9, 9]]})
	source.voies.append({"id": "seconde", "role": "principale", "points": [[0, 0], [0, 40]]})
	var problems := " | ".join(TrailLayout.from_data(source).validate(Vector2(30, 30)))
	assert_string_contains(problems, "rôle inconnu")
	assert_string_contains(problems, "pente trop forte")
	assert_string_contains(problems, "ne part pas de route")
	assert_string_contains(problems, "sort du lieu")
	assert_string_contains(problems, "une seule route principale")


func test_border_contour_is_closed() -> void:
	var field := TrailField.build(_trail(), Vector2(30, 30))
	var segments := field.contour()
	assert_gt(segments.size(), 20)
	# Chaque extrémité de segment est partagée par un autre segment : le bord n'a pas de trou.
	var ends := {}
	for p in segments:
		var key := Vector2i(roundi(p.x * 1000.0), roundi(p.y * 1000.0))
		ends[key] = int(ends.get(key, 0)) + 1
	for key: Vector2i in ends:
		assert_eq(ends[key] % 2, 0, "extrémité isolée en %s" % key)
	for p in segments:
		assert_almost_eq(field.sample(field.f, p), 0.0, 0.05, "le bord est sur f = 0")


func test_scatter_stays_off_the_way_and_is_stable() -> void:
	var field := TrailField.build(_trail(), Vector2(30, 30))
	var first := field.scatter(Vector2(0.5, 3.0), 2.0, 4)
	assert_gt(first.size(), 5)
	assert_eq(field.scatter(Vector2(0.5, 3.0), 2.0, 4), first, "même graine, même semis")
	for p in first:
		assert_gt(float(field.trail.probe(Vector2(p.x, p.z)).f), 0.3, "rien sur le praticable")


func test_ravine_digs_the_visible_ground_under_a_bridge() -> void:
	var source := BASIC.duplicate(true)
	source.voies.append({"id": "pont", "role": "pont", "depuis": "impasse", "suspendu": true,
		"largeur": 1.6, "accotement": 0.1, "points": [[8.5, -1.8, 1.0], [13, -1.8, 1.0]]})
	source["ravins"] = [{"id": "r", "points": [[11, 10], [11, -12]], "largeur": 3.0, "profondeur": 5.0}]
	var field := TrailField.build(TrailLayout.from_data(source), Vector2(40, 30))
	var under := Vector2(11, -1.8)
	assert_almost_eq(field.height_at(under), 1.0, 0.05, "on marche sur le pont")
	assert_lt(field.sample(field.ground, under), -2.0, "la ravine se voit dessous")


func test_room_layout_reads_the_trail() -> void:
	var layout := RoomLayout.load_place("sentier_brumes")
	assert_not_null(layout.trail)
	assert_eq(layout.validate(), [] as Array[String])
	assert_almost_eq(layout.ground_y(0.0, 30.0), 0.0, 0.05, "le pied du sentier")
	assert_gt(layout.ground_y(0.0, -26.0), 5.0, "le parvis de l'École est en haut")
	assert_almost_eq(RoomLayout.load_place("salle_du_trone").ground_y(1.0, 2.0), 0.0, 0.0001,
		"une salle sans tracé reste à plat")
