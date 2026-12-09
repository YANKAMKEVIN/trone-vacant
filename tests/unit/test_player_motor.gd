extends GutTest

var motor: PlayerMotor


func before_each() -> void:
	motor = PlayerMotor.load_default()


func test_dead_zone_and_rescale() -> void:
	assert_eq(motor.shape_input(Vector2(0.1, 0.0)), Vector2.ZERO)
	assert_almost_eq(motor.shape_input(Vector2(1.0, 0.0)).length(), 1.0, 1e-6)
	assert_almost_eq(motor.shape_input(Vector2(3.0, 4.0)).length(), 1.0, 1e-6, "longueur bornée")
	assert_true(motor.shape_input(Vector2(0.2, 0.0)).length() < 0.1, "pas de saut au bord")


func test_walk_then_run() -> void:
	assert_eq(motor.target_speed(Vector2.ZERO, false), 0.0)
	assert_almost_eq(motor.target_speed(Vector2(0.45, 0.0), false), motor.walk_speed * 0.5, 1e-6)
	assert_eq(motor.target_speed(Vector2(1.0, 0.0), false), motor.run_speed, "joystick au bout")
	assert_eq(motor.target_speed(Vector2(0.3, 0.0), true), motor.run_speed, "touche de course")


func test_acceleration_is_progressive() -> void:
	var v := motor.step_velocity(Vector2.ZERO, Vector2(0, 1), false, 0.0, 1.0 / 60.0)
	assert_almost_eq(v.length(), motor.acceleration / 60.0, 1e-5)
	assert_true(v.y < 0.0, "vers l'avant = −z quand la caméra regarde vers −z")
	var stop := motor.step_velocity(Vector2(0, -1), Vector2.ZERO, false, 0.0, 1.0)
	assert_eq(stop, Vector2.ZERO)


func test_world_direction_follows_camera() -> void:
	assert_almost_eq(PlayerMotor.world_direction(Vector2(0, 1), 0.0), Vector2(0, -1), Vector2.ONE * 1e-6)
	assert_almost_eq(PlayerMotor.world_direction(Vector2(1, 0), 0.0), Vector2(1, 0), Vector2.ONE * 1e-6)
	assert_almost_eq(PlayerMotor.world_direction(Vector2(0, 1), PI / 2), Vector2(-1, 0), Vector2.ONE * 1e-6)


func test_facing_and_turning() -> void:
	assert_almost_eq(PlayerMotor.facing_yaw(Vector2(0, -1)), 0.0, 1e-6)
	assert_almost_eq(absf(PlayerMotor.facing_yaw(Vector2(0, 1))), PI, 1e-6)
	var turned := motor.turn_toward(3.0, -3.0, 1.0 / 60.0)
	assert_true(turned > 3.0, "passe par le plus court chemin (à travers ±π)")
	assert_almost_eq(motor.turn_toward(0.0, 0.1, 1.0), 0.1, 1e-6, "sans dépasser la cible")


func test_ground_that_forbids_running_caps_at_walking() -> void:
	assert_eq(motor.target_speed(Vector2(1.0, 0.0), true, false), motor.walk_speed,
		"pont de corde sous le vent : marche au plus vite")
	assert_false(motor.runs(Vector2(0, 1), true, false))
	assert_true(motor.runs(Vector2(0, 1), false), "joystick au bout")
	assert_false(motor.runs(Vector2(0, 0.5), false), "à mi-course, on marche")
	assert_false(motor.runs(Vector2.ZERO, true), "à l'arrêt, on ne court pas")


func test_ground_scales_the_speed() -> void:
	var v := Vector2.ZERO
	for i in 120:
		v = motor.step_velocity(v, Vector2(0, 1), false, 0.0, 1.0 / 60.0, true, 0.7)
	assert_almost_eq(v.length(), motor.run_speed * 0.7, 0.01, "la boue ralentit")
