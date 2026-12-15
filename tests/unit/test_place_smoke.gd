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
	assert_gt(data.fumees.size(), 2)
