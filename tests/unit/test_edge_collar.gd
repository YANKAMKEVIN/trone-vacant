extends GutTest
## Le bord naturel (voie C, lot C2) : le tour du lieu est fermé et tourné vers le dehors, la lèvre
## part du sol du bord, rien ne déborde sur le praticable, et la falaise finit dans la mer de nuages.

const HALF := Vector2(12.0, 20.0)

var spec: Dictionary


func before_each() -> void:
	spec = FarLayout.region_data("monts_voiles").bords


func test_outline_goes_round_with_outward_normals() -> void:
	var around := EdgeCollar.outline(HALF)
	assert_gt(around.size(), 40)
	for sample: Dictionary in around:
		var p: Vector2 = sample.point
		var n: Vector2 = sample.normale
		assert_almost_eq(n.length(), 1.0, 0.001)
		assert_true(absf(absf(p.x) - HALF.x) < 0.001 or absf(absf(p.y) - HALF.y) < 0.001, "sur le rectangle : %s" % p)
		assert_gte((p + n).length(), p.length() - 0.001, "normale sortante en %s" % p)


func test_rings_stay_outside_the_ground_and_end_in_the_clouds() -> void:
	var around := EdgeCollar.outline(HALF)
	var ground := PackedFloat32Array()
	ground.resize(around.size())
	ground.fill(1.5)
	var rings := EdgeCollar.rings(HALF, spec, ground, -40.0, 7)
	assert_eq(rings.size(), (spec.anneaux as Array).size())
	for i in around.size():
		assert_almost_eq(rings[0][i].y, 1.5 + float(spec.anneaux[0].hauteur), 0.001, "lèvre au sol du bord")
	for ring in rings:
		for p in ring:
			assert_true(absf(p.x) >= HALF.x - 0.001 or absf(p.z) >= HALF.y - 0.001, "hors du sol : %s" % p)
	for p in rings[-1]:
		assert_lt(p.y, -40.0, "pied dans la mer de nuages")


func test_collar_is_the_same_every_time() -> void:
	var ground := PackedFloat32Array()
	ground.resize(EdgeCollar.outline(HALF).size())
	assert_eq(EdgeCollar.rings(HALF, spec, ground, -40.0, 3), EdgeCollar.rings(HALF, spec, ground, -40.0, 3))
