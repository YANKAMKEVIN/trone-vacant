extends GutTest
## Eau vive (sections `ruisseaux` et `nappes`) : un ruban qui suit sa courbe et ne remonte jamais
## vers l'aval, des coordonnées en mètres pour que le courant défile à la même vitesse partout,
## un seul appel de dessin par ligne, sans collision.


func _flat_ground(_x: float, _z: float) -> float:
	return 0.0


func test_ribbon_follows_its_curve_with_two_banks() -> void:
	var points := WaterRibbon.samples([[0.0, 0.0, 1.0], [0.0, -6.0, 1.0]], 0.0, _flat_ground)
	var strip := WaterRibbon.strip(points, 2.0)
	var vertices: PackedVector3Array = strip.vertices
	assert_eq(vertices.size(), points.size() * 2, "deux rives par échantillon")
	assert_eq((strip.indices as PackedInt32Array).size(), (points.size() - 1) * 6)
	assert_almost_eq(vertices[0].distance_to(vertices[1]), 2.0, 0.001, "largeur du ruban")
	assert_almost_eq(vertices[0].y, 1.0, 0.001, "hauteur donnée par le point")
	var uv: PackedVector2Array = strip.uv
	assert_almost_eq(uv[-1].y, 6.0, 0.05, "le long du courant, en mètres")
	assert_almost_eq((strip.uv2 as PackedVector2Array)[-1].y, 1.0, 0.001)


func test_water_never_climbs_downstream() -> void:
	var bumpy := func(x: float, _z: float) -> float: return sin(x) * 2.0 - x * 0.1
	var points := WaterRibbon.samples([[0.0, 0.0], [10.0, 0.0], [20.0, 2.0]], 0.4, bumpy)
	for i in range(1, points.size()):
		assert_true(points[i].y <= points[i - 1].y + 0.0001, "échantillon %d" % i)
	assert_eq(WaterRibbon.downhill(PackedFloat32Array([1.0, 2.0, 0.5, 0.7])),
		PackedFloat32Array([1.0, 1.0, 0.5, 0.5]))


func test_sheet_covers_its_rectangle_at_its_height() -> void:
	var sheet := WaterRibbon.sheet({"centre": [2.0, -3.0], "taille": [10.0, 6.0], "y": -0.4})
	var lo := Vector3(INF, INF, INF)
	var hi := -lo
	for v: Vector3 in sheet.vertices:
		lo = lo.min(v)
		hi = hi.max(v)
	assert_almost_eq(lo.x, -3.0, 0.001)
	assert_almost_eq(hi.z, 0.0, 0.001)
	assert_almost_eq(lo.y, -0.4, 0.001)
	assert_almost_eq(hi.y, -0.4, 0.001)


func test_each_water_line_is_one_mesh_without_collision() -> void:
	for id in ["cour_novices", "terrasses_source", "gorge_echos", "chemin_pelerins", "kossa", "digue_kossa"]:
		var layout := RoomLayout.load_place(id)
		var root := Node3D.new()
		add_child_autofree(root)
		var node := RunningWater.build(layout, root)
		var lines: int = layout.data.get("ruisseaux", []).size() + layout.data.get("nappes", []).size()
		assert_gt(lines, 0, "%s : de l'eau vive" % id)
		assert_eq(node.get_child_count(), lines, id)
		for child in node.get_children():
			assert_true(child is MeshInstance3D, "%s/%s" % [id, child.name])
			assert_gt((child as MeshInstance3D).mesh.get_surface_count(), 0, "%s/%s" % [id, child.name])
		assert_eq(node.find_children("*", "CollisionShape3D", true, false).size(), 0, id)


func test_rain_rings_follow_the_weather() -> void:
	assert_eq(RunningWater.rain_amount([]), 0.0)
	assert_almost_eq(RunningWater.rain_amount([{"famille": "pluie", "quantite": 450}]), 0.5, 0.001)
	assert_eq(RunningWater.rain_amount([{"famille": "nappes", "quantite": 900}]), 0.0)
	var root := Node3D.new()
	add_child_autofree(root)
	var node := RunningWater.build(RoomLayout.load_place("digue_kossa"), root)
	RunningWater.rain(node, [{"famille": "pluie", "quantite": 900}])
	for child in node.get_children():
		var m := (child as MeshInstance3D).material_override as ShaderMaterial
		assert_eq(float(m.get_shader_parameter("rain")), 1.0, child.name)
