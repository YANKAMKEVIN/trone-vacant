extends GutTest
## La végétation des lieux bouge au vent ([WindSway], `data/monde/vent.json`) : seuls les modèles
## listés penchent, doucement, chacun à sa phase ; rien ne bouge s'il n'y a pas de plante.


func _body(x: float) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = Vector3(x, 0, 0)
	add_child_autofree(body)
	return body


func test_only_listed_models_sway() -> void:
	var wind := WindSway.new()
	add_child_autofree(wind)
	assert_true(wind.add(_body(0), "res://assets/decor/nature/fougere.gltf"))
	assert_false(wind.add(_body(1), "res://assets/decor/nature/arbre_mort_1.gltf"))
	assert_false(wind.add(_body(2), "res://assets/decor/prologue/fromager.glb"))
	assert_eq(wind.count(), 1)


func test_plants_lean_gently_and_out_of_phase() -> void:
	var wind := WindSway.new()
	add_child_autofree(wind)
	var a := _body(0)
	var b := _body(7)
	wind.add(a, "res://assets/decor/nature/herbe_haute.gltf")
	wind.add(b, "res://assets/decor/nature/herbe_haute.gltf")
	var most := 0.0
	var differ := false
	for i in 200:
		wind.apply(i * 0.1)
		most = maxf(most, maxf(absf(a.rotation.x), absf(a.rotation.z)))
		if not a.rotation.is_equal_approx(b.rotation):
			differ = true
	assert_gt(most, deg_to_rad(0.5), "elle bouge")
	assert_lt(most, deg_to_rad(8.0), "doucement : jamais plus de 8°")
	assert_true(differ, "chaque plante a sa phase")


func test_every_listed_model_exists() -> void:
	for key: String in WindSway.data().modeles:
		var found := FileAccess.file_exists("res://assets/decor/nature/%s.gltf" % key) \
			or FileAccess.file_exists("res://assets/decor/prologue/%s.glb" % key)
		assert_true(found, key)


func test_wind_node_sits_beside_the_objects() -> void:
	var parent := Node3D.new()
	add_child_autofree(parent)
	var none := PropPlacer.build([], parent)
	assert_null(parent.get_node_or_null("Vent"), "pas de plante, pas de nœud")
	assert_eq(none.get_child_count(), 0)
	var prop := {"id": "f1", "model": "res://assets/decor/nature/fougere.gltf", "height": 0.6,
		"position": [0.0, 0.0, 0.0], "collider": "none"}
	var placed := PropPlacer.build([prop], parent)
	assert_not_null(parent.get_node_or_null("Vent"))
	assert_eq(placed.get_child_count(), 1, "un enfant par objet")
