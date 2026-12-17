extends GutTest
## Architecture réelle, budget statique et accès du chapitre : pas un fond peint.


func _court() -> Node3D:
	var parent := Node3D.new()
	add_child_autofree(parent)
	return RoomBuilder.build(RoomLayout.load_place("cour_armes"), parent)


func test_court_builds_real_architecture_and_reuses_registered_materials() -> void:
	var room := _court()
	var court := room.get_node("CourEkondo") as Node3D
	assert_not_null(court)
	assert_true(court.has_node("Porte/terre"))
	assert_true(court.has_node("Galerie/chaume"))
	assert_true(court.has_node("Dallage/DallesJointoyees"))
	assert_true(court.has_node("Enceinte/energie"))
	var pavement := court.get_node("Dallage/DallesJointoyees") as MeshInstance3D
	assert_gt(pavement.mesh.get_faces().size(), 1000)
	assert_true((pavement.material_override as StandardMaterial3D).normal_enabled)
	assert_false(RoomLayout.load_place("cour_armes").data.has("lumiere_cuite"),
		"L'ancienne cuisson ne doit pas éclairer la nouvelle géométrie")


func test_east_exit_and_central_duel_keep_their_clearance() -> void:
	var room := _court()
	var architecture := room.get_node("CourEkondo") as Node3D
	for node in architecture.find_children("*", "CollisionShape3D", true, false):
		var collision := node as CollisionShape3D
		var shape := collision.shape as BoxShape3D
		var local_box := AABB(-shape.size / 2.0, shape.size)
		for sample in [Vector3(9.6, 1, 0), Vector3(9.6, 1, 0.9),
				Vector3(0, 1, -1), Vector3(-2.1, 1, 1.2), Vector3(2.1, 1, 1.4)]:
			assert_false(local_box.has_point(collision.to_local(room.to_global(sample))),
				"Passage ou aire du duel bloqué par " + str(collision.get_parent().name))
	var props := RoomLayout.load_place("cour_armes").data.props as Array
	assert_false(props.any(func(p: Dictionary) -> bool: return str(p.id).begins_with("frappe_")),
		"Les poteaux qui coupaient les lignes de vue sont retirés")


func test_architecture_is_batched_and_fits_medium_geometry_budget() -> void:
	var room := _court()
	var geometry := SceneStats.collect(room)
	print("COUR EKONDO statistiques statiques : ", geometry)
	# Réserve explicite pour les personnages, le ciel et les ombres, pas une mesure de FPS.
	assert_lt(int(geometry.draw_calls), 160)
	assert_lt(int(geometry.triangles), 220000)
	var architecture := room.get_node("CourEkondo")
	assert_lt(architecture.find_children("*", "MeshInstance3D", true, false).size(), 30)


func test_new_masonry_leaves_all_story_and_battle_positions_clear() -> void:
	var room := _court()
	var points := PlaceChecks.passage_points("cour_armes", "res://data/bot/chapitre1.json")
	for slot in PlaceChecks.battle_slots("cour_armes"):
		points.append(slot.point)
	for collider: CollisionShape3D in room.get_node("CourEkondo").find_children(
			"*", "CollisionShape3D", true, false):
		for point in points:
			assert_false(PlaceChecks.overlaps(collider, point, PlaceChecks.FIGHTER_RADIUS),
				"Nouvelle maçonnerie sur un accès/acteur/combattant : " + str(point))
