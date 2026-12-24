extends GutTest
## Tomber dans la gorge des Hautes Terres ne bloque plus la partie : aucune pente n'en sort, le jeu ramène au dernier chemin (24/12).


func test_the_gorge_brings_the_hero_back() -> void:
	var place := Place.create(Boot.debug_state("terres_region"))
	add_child_autofree(place)
	assert_true(place.layout.region.trapped(Vector2(-52, -10)), "le fond de la gorge est un piège")
	assert_false(place.layout.region.trapped(Vector2(0, 4)), "le village n'en est pas un")
	var rescue: RegionRescue = place.get_node("Remontee")
	place.player.global_position = Vector3(-34, place.layout.ground_y(-34, 4) + 0.05, 4)
	await wait_physics_frames(12)
	var path := rescue.last_path
	assert_lt(Vector2(path.x, path.z).distance_to(Vector2(-34, 4)), 1.0, "le chemin est retenu")
	place.player.global_position = Vector3(-52, place.layout.ground_y(-52, -10) + 0.05, -10)
	await wait_physics_frames(int(60 * (RegionRescue.WAIT + 1.5)))
	assert_eq(rescue.rescues, 1)
	assert_lt(place.player.global_position.distance_to(path), 1.5, "revenu sur le chemin")
