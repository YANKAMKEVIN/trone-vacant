extends GutTest
## Fumées des lieux ([PlaceSmoke], `data/monde/fumees.json`) : un panache par point, dans le décor
## dense, rien quand le lieu n'en a pas.


func _holder() -> Node3D:
	var holder := Node3D.new()
	add_child_autofree(holder)
	return holder


func test_no_point_no_plume() -> void:
	var node := PlaceSmoke.build([], _holder())
	assert_eq(node.get_child_count(), 0)
	assert_false(node.is_in_group(TrailDressing.DENSE_GROUP))


func test_one_plume_per_point_in_the_dense_group() -> void:
	var points := [{"id": "a", "position": [1.0, 4.0, 2.0]}, {"id": "b", "position": [-3.0, 3.0, 0.0]}]
	var node := PlaceSmoke.build(points, _holder())
	assert_eq(node.get_child_count(), 2)
	assert_true(node.is_in_group(TrailDressing.DENSE_GROUP), "masqué au niveau bas")
	var plume := node.get_child(0) as GPUParticles3D
	assert_eq(plume.position, Vector3(1, 4, 2))
	assert_eq(plume.amount, int(PlaceSmoke.data().particules))
	assert_gt(plume.preprocess, 0.0, "la fumée est déjà levée à l'arrivée")


func test_smoke_drifts_with_the_wind_and_stays_light() -> void:
	var plume := PlaceSmoke.build([{"id": "a", "position": [0, 0, 0]}], _holder()).get_child(0) as GPUParticles3D
	var material := plume.process_material as ParticleProcessMaterial
	assert_gt(Vector2(material.gravity.x, material.gravity.z).length(), 0.1, "emportée par le vent")
	assert_lt(plume.amount, 20, "budget S21")
	assert_eq(plume.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)


func test_kelenga_has_smoke_from_its_huts() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/lieux/kelenga.json"))
	# Les cases à toit-fleur n'ont pas de fumée (un cristal ouvre leur toit) : seules les deux maisons fument.
	assert_eq(data.fumees.size(), 2)


func test_every_declared_plume_is_inside_its_place_and_budgeted() -> void:
	var total := 0
	for file in DirAccess.get_files_at("res://data/lieux"):
		if not file.ends_with(".json"):
			continue
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/lieux/" + file))
		var points: Array = data.get("fumees", [])
		if points.is_empty():
			continue
		assert_true(bool(data.get("plein_air", false)), file + " : fumées en plein air")
		assert_lt(points.size(), 9, file + " : au plus 8 panaches (budget S21)")
		var half_w := float(data.size.width) / 2.0 + 1.0
		var half_d := float(data.size.depth) / 2.0 + 1.0
		for point: Dictionary in points:
			var at: Array = point.position
			assert_eq(at.size(), 3, file + " " + str(point.id))
			assert_lt(absf(float(at[0])), half_w, file + " " + str(point.id) + " x")
			assert_lt(absf(float(at[2])), half_d, file + " " + str(point.id) + " z")
			total += 1
	assert_gt(total, 20, "les villages et les foyers fument")
