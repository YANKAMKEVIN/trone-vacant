extends GutTest
## Course lancée de Kamé ([PlayerMotor.track_sprint]).

const DT: float = 1.0 / 60.0


func _run(motor: PlayerMotor, seconds: float, allowed: bool, wind: bool, speed: float) -> void:
	for i in int(seconds / DT):
		motor.track_sprint(true, allowed, wind, speed, DT)


func test_sprint_needs_time_and_the_right_hero() -> void:
	var motor := PlayerMotor.load_default()
	_run(motor, 0.4, true, false, motor.run_speed)
	assert_false(motor.sprinting())
	assert_eq(motor.target_speed(Vector2.UP, true), motor.run_speed)
	_run(motor, 1.0, true, false, motor.run_speed)
	assert_eq(motor.target_speed(Vector2.UP, true), motor.sprint_speed)
	motor.track_sprint(true, false, false, motor.run_speed, DT)
	assert_false(motor.sprinting(), "interdit : la course retombe")


func test_wind_makes_it_faster_and_a_wall_stops_it() -> void:
	var motor := PlayerMotor.load_default()
	_run(motor, 1.5, true, true, motor.run_speed)
	assert_eq(motor.target_speed(Vector2.UP, true), motor.wind_speed)
	assert_gt(motor.wind_speed, motor.sprint_speed)
	motor.track_sprint(true, true, true, 0.2, DT)
	assert_false(motor.sprinting(), "bloqué contre un mur")
	assert_eq(motor.target_speed(Vector2.UP * 0.5, false), motor.walk_speed * 0.5 / motor.run_stick, "la marche ne change pas")
