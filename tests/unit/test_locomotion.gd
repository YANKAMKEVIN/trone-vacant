extends GutTest
## Mélange repos / marche / course et phase de pas commune (logique pure).

var loco: Locomotion


func before_each() -> void:
	loco = Locomotion.load_default()


func test_weights_sum_to_one_and_follow_speed() -> void:
	for speed in [0.0, 0.1, 0.5, 1.2, 2.0, 3.7, 5.0]:
		var w := loco.weights(speed)
		assert_almost_eq(w.idle + w.walk + w.run, 1.0, 1e-6, "somme à %s m/s" % speed)
	assert_eq(loco.weights(0.0).idle, 1.0, "à l'arrêt : repos seul")
	assert_almost_eq(loco.weights(loco.natural_speed("walk")).walk, 1.0, 1e-6, "marche pure")
	assert_almost_eq(loco.weights(loco.natural_speed("run")).run, 1.0, 1e-6, "course pure")


func test_natural_speeds_come_from_strides() -> void:
	assert_almost_eq(loco.natural_speed("walk"), loco.stride.walk.distance / loco.stride.walk.duration, 1e-6)
	assert_almost_eq(loco.natural_speed("run"), loco.stride.run.distance / loco.stride.run.duration, 1e-6)
	assert_true(loco.natural_speed("run") > loco.natural_speed("walk") * 2.0)


func test_phase_advances_with_distance_travelled() -> void:
	var speed := loco.natural_speed("walk")
	var phase := 0.0
	for i in 30:
		phase = loco.advance_phase(phase, speed, 1.0 / 60.0)
	assert_almost_eq(phase, 0.5, 1e-4, "une demi-seconde de marche = un demi-cycle")
	assert_almost_eq(loco.advance_phase(0.9, speed, 0.2), 0.1, 1e-4, "la phase reboucle")


func test_phase_rests_when_idle() -> void:
	assert_eq(loco.advance_phase(0.3, 0.0, 1.0), 0.3, "au repos, la phase ne bouge pas")


func test_walk_and_run_share_the_same_pose_at_a_phase() -> void:
	assert_almost_eq(loco.clip_time("walk", 0.0), loco.stride.walk.offset * loco.stride.walk.duration, 1e-6)
	assert_almost_eq(loco.clip_time("run", 0.5),
		fposmod(0.5 + loco.stride.run.offset, 1.0) * loco.stride.run.duration, 1e-6)


func test_smooth_curve() -> void:
	assert_eq(Locomotion.smooth(1.0, 2.0, 0.5), 0.0)
	assert_eq(Locomotion.smooth(1.0, 2.0, 2.5), 1.0)
	assert_almost_eq(Locomotion.smooth(1.0, 2.0, 1.5), 0.5, 1e-6)
	assert_eq(Locomotion.smooth(2.0, 2.0, 2.0), 1.0, "bornes confondues")


func test_motor_speeds_match_the_animations() -> void:
	var motor := PlayerMotor.load_default()
	assert_almost_eq(motor.walk_speed, loco.natural_speed("walk"), 0.02,
		"marche à fond = rythme d'origine de l'animation")
	assert_almost_eq(motor.run_speed, loco.natural_speed("run"), 0.02,
		"course = rythme d'origine de l'animation")
