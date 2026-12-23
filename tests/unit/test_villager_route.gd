extends GutTest
## Trajet d'un habitant ([VillagerRoute]) : une fonction du temps, qui boucle et s'arrête à ses points.


func _route() -> VillagerRoute:
	return VillagerRoute.create({"trajet": [[0, 0, 2], [4, 0, 0], [4, 3, 1]], "allure": 1.0})


func test_walks_then_rests_and_loops() -> void:
	var route := _route()
	assert_almost_eq(route.length_s, 2.0 + 4.0 + 3.0 + 1.0 + 5.0, 0.001)
	assert_false(route.sample(1.0).marche)
	var walking := route.sample(4.0)
	assert_true(walking.marche)
	assert_almost_eq((walking.position as Vector2).x, 2.0, 0.001)
	assert_eq(walking.direction, Vector2.RIGHT)
	assert_eq(route.sample(4.0 + route.length_s).position, walking.position)


func test_never_jumps() -> void:
	var route := _route()
	var before: Vector2 = route.sample(0.0).position
	for i in 400:
		var now: Vector2 = route.sample(i * 0.1).position
		assert_lt(now.distance_to(before), 0.11)
		before = now
