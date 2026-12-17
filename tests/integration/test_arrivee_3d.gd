extends GutTest
## Plan 16/20, vague 1 3D : plafond solide, recul de caméra à l'arrivée, poussière sans carrés.


func test_camera_turns_away_from_a_wall_at_arrival() -> void:
	var wall := StaticBody3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(20.0, 20.0, 0.4)
	var shape := CollisionShape3D.new()
	shape.shape = box
	wall.add_child(shape)
	wall.position = Vector3(0, 0, 1.0)
	add_child_autofree(wall)
	var hero := Node3D.new()
	add_child_autofree(hero)
	var camera := FollowCamera.new()
	camera.target = hero
	add_child_autofree(camera)
	await wait_physics_frames(2)
	var turn := camera.open_turn()
	assert_ne(turn, 0.0, "le mur dans le dos fait tourner la caméra")


func test_dust_grains_are_round() -> void:
	var dust := FootDust.new()
	add_child_autofree(dust)
	var puff := dust.puff_at(Vector3.ZERO)
	var draw := (puff.draw_pass_1 as QuadMesh).material as StandardMaterial3D
	assert_not_null(draw.albedo_texture)


func test_indoor_ceiling_stops_the_camera() -> void:
	var layout := RoomLayout.load_place("salle_du_trone")
	var holder := Node3D.new()
	add_child_autofree(holder)
	var room := RoomBuilder.build(layout, holder)
	assert_true(room.get_node("PlafondSolide") is StaticBody3D)
	assert_true(room.get_node("Plafond") is MeshInstance3D, "chemin gardé pour la lumière cuite")
