extends GutTest
## Rais de lumière : un rai de soleil ne brille ni la nuit, ni au bout de la forêt (vu sur les captures du 24/12).


func _rays(moment: String) -> int:
	var parent := Node3D.new()
	add_child_autofree(parent)
	var shaft := {"id": "rai", "moments": ["matin", "jour"], "portee": 55}
	return LightShafts.build([shaft, {"id": "lune"}], parent, moment).get_child_count()


func test_sun_ray_is_gone_at_night() -> void:
	assert_eq(_rays("matin"), 2)
	assert_eq(_rays("nuit"), 1, "seul le rayon sans moment reste")
	assert_eq(_rays(""), 2, "sans climat, tout est posé")


func test_reach_is_given_to_the_material() -> void:
	var node: Node3D = autofree(LightShafts.place({"portee": 55}))
	var volume := node.get_child(0) as MeshInstance3D
	assert_eq(volume.material_override.get_shader_parameter("reach"), 55.0)
