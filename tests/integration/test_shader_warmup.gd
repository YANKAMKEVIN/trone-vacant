extends GutTest
## Préparation des shaders (bug S24 du 9 décembre : l'image se figeait de 0,2 à 1,6 s quand un
## matériau entrait dans le champ pour la première fois).

var place: Place


func before_each() -> void:
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/salle_du_trone.json"))
	place = Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(2)


func test_viewpoints_look_all_around_the_nave() -> void:
	var views := ShaderWarmup.viewpoints(place.layout)
	assert_eq(views.size(), 3 * ShaderWarmup.DIRECTIONS)
	var half := place.layout.size / 2.0
	var facing := {}
	for view in views:
		assert_true(absf(view.origin.z) < half.z and absf(view.origin.x) < half.x, "dans la salle")
		var forward := -view.basis.z
		assert_lt(forward.y, 0.0, "regarde un peu vers le sol")
		facing[Vector2(forward.x, forward.z).normalized().snapped(Vector2(0.1, 0.1))] = true
	assert_eq(facing.size(), ShaderWarmup.DIRECTIONS, "toutes les directions")


func test_warmup_hides_the_room_then_gives_control_back() -> void:
	var warmup := ShaderWarmup.create(place)
	add_child(warmup)
	await wait_process_frames(2)
	assert_not_null(warmup.get_node_or_null("Voile"), "voile pendant la préparation")
	assert_false(place.player.is_physics_processing(), "le joueur attend")
	await wait_for_signal(warmup.finished, 10.0)
	assert_true(place.camera_rig.camera.current, "la caméra suiveuse reprend la main")
	assert_true(place.player.is_physics_processing())
	assert_null(place.get_node_or_null("CameraPreparation"))
