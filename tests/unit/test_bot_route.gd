extends GutTest

const DT := 1.0 / 60.0


func _route(points: Array, extra := {}) -> BotRoute:
	var data := {"place": "t", "waypoints": points, "arrive_radius": 0.3, "timeout_s": 5.0, "stuck_s": 1.0}
	data.merge(extra, true)
	return BotRoute.from_data(data)


func test_follows_waypoints_until_arrived() -> void:
	var route := _route([[0, -2], [2, -2]])
	var at := Vector2.ZERO
	for i in 600:
		var dir := route.steer(at, DT)
		if route.status != BotRoute.Status.RUNNING:
			break
		at += dir * 3.0 * DT
	assert_eq(route.status, BotRoute.Status.ARRIVED)
	assert_true(at.distance_to(Vector2(2, -2)) <= 0.3)


func test_stuck_when_no_progress() -> void:
	var route := _route([[0, -5]])
	for i in 120:
		route.steer(Vector2.ZERO, DT)
	assert_eq(route.status, BotRoute.Status.STUCK)
	assert_eq(route.status_name(), "STUCK")


func test_timeout() -> void:
	var route := _route([[0, -50]], {"stuck_s": 100.0})
	var at := Vector2.ZERO
	for i in 400:
		at += route.steer(at, DT) * 0.5 * DT
	assert_eq(route.status, BotRoute.Status.TIMEOUT)


func test_to_stick_inverts_world_direction() -> void:
	for yaw in [0.0, 0.7, -2.1, PI]:
		var stick := Vector2(0.3, 0.8).normalized()
		var world := PlayerMotor.world_direction(stick, yaw)
		assert_almost_eq(BotRoute.to_stick(world, yaw), stick, Vector2.ONE * 1e-5)


func test_real_route_loads() -> void:
	var route := BotRoute.load_route("salle_du_trone")
	assert_eq(route.place, "salle_du_trone")
	assert_true(route.waypoints.size() >= 2)
	assert_has(route.expect_flags, "salle_du_trone.trone_approche")
