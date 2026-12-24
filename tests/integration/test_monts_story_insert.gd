extends GutTest
## La scène du père retrouve sa stèle dans la région continue, à l'altitude réelle du Cercle.


func test_the_written_insert_uses_the_nearby_stone_above_the_clouds() -> void:
	var state := Boot.debug_state("chapitre1_region")
	state.flags["ch1.etape"] = "cercle"
	state.position = Vector3(4.2, 44, -68.2)
	var place := Place.create(state)
	add_child_autofree(place)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var stone := place.get_node_or_null("Salle/Batisses/inscription") as Node3D
	assert_not_null(stone)
	if stone == null: return
	assert_lt(stone.global_position.distance_to(place.player.global_position), 5.0)
	var settings := DataFile.load_dict("res://data/recit/mise_en_scene.json")
	var pose := DialogueLens.insert_pose(place, settings, "inscription", place.player.global_position + Vector3.UP)
	assert_false(pose.is_empty(), "aucun repli silencieux sur le visage de Kamé")
	if pose.is_empty(): return
	assert_gt((pose.oeil as Vector3).y, 44.0, "la caméra reste au-dessus du terrain")
	assert_true(DialogueLens._insert_ray(place, stone, DialogueLens._object_focus(stone).centre, pose.oeil).is_empty())
