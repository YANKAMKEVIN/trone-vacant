extends GutTest
## La nage dans le banc d'essai ([PlayerSwim]) : on entre dans l'eau en marchant, on nage au
## joystick, on sort par la berge douce ou par le quai.


func _place() -> Place:
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/banc_nage.json"))
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	place.player.camera_yaw = 0.0
	return place


func test_the_bench_has_water() -> void:
	var place: Place = await _place()
	assert_true(place.player.swim.rules.has_water())
	assert_almost_eq(place.player.swim.rules.surface_at(Vector2(0, 0)), -0.45, 0.01)
	assert_true(place.layout.field().swim_open(Vector2(0, -0.5)), "l'eau entre les rives est ouverte")
	assert_false(place.layout.field().swim_open(Vector2(10, 10)), "ailleurs, le bord du tracé retient")


## Bug du 11 décembre : la dalle d'eau est posée sur le relief sous son centre ; la nage doit
## flotter à la surface dessinée, pas à la hauteur brute de la donnée.
func test_swim_surface_is_the_drawn_water() -> void:
	var place: Place = await _place()
	var water := place.find_child("lac", true, false) as Node3D
	assert_not_null(water, "la dalle d'eau est dessinée")
	var top := water.global_position.y + 0.02  # dalle de 4 cm, centrée
	assert_almost_eq(place.player.swim.rules.surface_at(Vector2(0, 0)), top, 0.01)


func test_walk_in_swim_across_and_climb_onto_the_quay() -> void:
	var place: Place = await _place()
	var hero := place.player
	hero.forced_input = Vector2(0, 1)
	var swam := false
	var lowest := 99.0
	var climbed := false
	var alma_swam := false
	for i in 600:
		await wait_physics_frames(1)
		swam = swam or hero.swim.swimming
		climbed = climbed or str(hero.gesture.get("kind", "")) == "sortir"
		if place.followers != null and not place.followers.followers.is_empty():
			alma_swam = alma_swam or str(place.followers.followers[0].gait) == "swim"
		lowest = minf(lowest, hero.global_position.y)
		if hero.global_position.z < -8.5:
			break
	gut.p("plus bas %.2f, arrivé en %s" % [lowest, hero.global_position])
	assert_true(swam, "il a nagé")
	assert_true(hero.model.swim_weight == 0.0, "hors de l'eau, la nage ne joue plus")
	assert_true(climbed, "il sort sur le quai par le geste « sortir »")
	assert_true(alma_swam, "Alma nage derrière lui")
	assert_gt(lowest, -0.45 - 0.9, "il flotte, il ne coule pas au fond")
	assert_lt(hero.global_position.z, -7.5, "sorti sur la rive nord par le quai")
	assert_almost_eq(hero.global_position.y, 0.0, 0.1, "sur la rive nord")
	assert_false(hero.swim.swimming)


func test_back_out_by_the_gentle_bank() -> void:
	var place: Place = await _place()
	var hero := place.player
	hero.global_position = Vector3(0, -1.17, -2.0)
	hero.swim.swimming = true
	hero.forced_input = Vector2(0, -1)  # vers le sud, la berge en pente douce
	for i in 400:
		await wait_physics_frames(1)
		if hero.global_position.z > 6.0:
			break
	assert_false(hero.swim.swimming, "sorti de l'eau")
	assert_gt(hero.global_position.z, 5.0, "remonté sur la rive sud par la rampe")
	assert_almost_eq(hero.global_position.y, 0.0, 0.1)


func test_shallow_water_is_walked() -> void:
	var rules := SwimRules.load_default()
	rules.set_zones([{"surface": "eau", "centre": [0, 0], "taille": [10, 10], "y": 0.0}])
	assert_false(rules.swims(-0.5, 0.0), "50 cm d'eau : on marche")
	assert_true(rules.swims(-1.2, 0.0), "1,2 m : on nage")
	assert_true(is_nan(rules.surface_at(Vector2(8, 0))), "hors de l'eau")
	assert_true(rules.can_climb_out(0.6, 0.0) and not rules.can_climb_out(1.4, 0.0), "quai bas oui, mur non")



## Bug du 11 décembre : la tête doit rester hors de l'eau (dalle opaque), en nageant comme sur place.
func test_head_stays_above_the_water() -> void:
	for push: Vector2 in [Vector2(0, 1), Vector2.ZERO]:
		var place: Place = await _place()
		var hero := place.player
		hero.global_position = Vector3(0, -1.03, -2.0)
		hero.swim.swimming = true
		hero.forced_input = push
		await wait_physics_frames(90)
		var surface := hero.swim.rules.surface_at(Vector2(0, -2))
		var skeleton: Skeleton3D = hero.model.skeleton
		var neck := skeleton.global_transform * skeleton.get_bone_global_pose(
			skeleton.find_bone("mixamorig_Neck")).origin
		assert_almost_eq(neck.y, surface, 0.2, "nuque à fleur d'eau (poussée %s)" % push)
		place.queue_free()
		await wait_physics_frames(2)
