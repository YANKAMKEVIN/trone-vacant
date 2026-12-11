extends GutTest
## Calcul de la correction des pieds ouverts (logique pure, [FootAlignment]).

const SHIN := Vector3(0, -1, 0)


func _toe(out_deg: float, side: float) -> Vector3:
	var a := deg_to_rad(out_deg)
	return Vector3(side * sin(a), 0, cos(a)) * 0.15


func test_outward_angle_counts_outside_as_positive() -> void:
	assert_almost_eq(rad_to_deg(FootAlignment.outward_angle(_toe(20, 1), 1)), 20.0, 1e-3)
	assert_almost_eq(rad_to_deg(FootAlignment.outward_angle(_toe(20, -1), -1)), 20.0, 1e-3)
	assert_almost_eq(rad_to_deg(FootAlignment.outward_angle(_toe(-5, 1), 1)), -5.0, 1e-3)


func test_no_correction_under_the_limit() -> void:
	assert_eq(FootAlignment.correction(SHIN, _toe(4, 1), 1, deg_to_rad(6), PI), 0.0)
	assert_eq(FootAlignment.correction(SHIN, _toe(-10, -1), -1, deg_to_rad(6), PI), 0.0)


func test_correction_brings_the_toe_back_to_the_limit() -> void:
	for side in [1.0, -1.0]:
		var toe := _toe(25, side)
		var angle := FootAlignment.correction(SHIN, toe, side, deg_to_rad(6), PI)
		var fixed := Basis(SHIN.normalized(), angle) * toe
		assert_almost_eq(rad_to_deg(FootAlignment.outward_angle(fixed, side)), 6.0, 0.01)
		assert_almost_eq(absf(rad_to_deg(angle)), 19.0, 0.01, "plus court chemin")


func test_correction_works_on_a_slanted_shin_and_pointed_foot() -> void:
	var shin := Vector3(0.1, -1, 0.3)
	var toe := Vector3(0.08, -0.09, 0.06)  # pied tendu en l'air, pointe ouverte
	var angle := FootAlignment.correction(shin, toe, 1, deg_to_rad(6), PI)
	var fixed := Basis(shin.normalized(), angle) * toe
	assert_true(rad_to_deg(FootAlignment.outward_angle(fixed, 1)) <= 6.01)


func test_correction_is_bounded() -> void:
	var angle := FootAlignment.correction(SHIN, _toe(80, 1), 1, deg_to_rad(6), deg_to_rad(30))
	assert_almost_eq(absf(angle), deg_to_rad(30), 1e-6)


func test_degenerate_vectors_give_no_correction() -> void:
	assert_eq(FootAlignment.correction(Vector3.ZERO, _toe(40, 1), 1, 0.1, 1.0), 0.0)
	assert_eq(FootAlignment.outward_angle(Vector3.ZERO, 1), 0.0)


func test_ankle_angle_is_about_sixty_five_when_standing() -> void:
	var toe := Vector3(0, -0.07, 0.15)
	assert_almost_eq(rad_to_deg(FootAlignment.ankle_angle(SHIN, toe)), 65.0, 0.5)


func test_lift_raises_a_pointed_foot_to_the_minimum() -> void:
	var toe := Vector3(0, -0.14, 0.05)  # pied tendu, presque dans le prolongement du tibia
	var lifted := FootAlignment.lift(SHIN, toe, deg_to_rad(45))
	assert_true(lifted.angle > 0.0)
	var raised: Vector3 = Basis(lifted.axis, lifted.angle) * toe
	assert_almost_eq(rad_to_deg(FootAlignment.ankle_angle(SHIN, raised)), 45.0, 0.01)
	assert_true(raised.z > toe.z, "la pointe remonte vers l'avant")


func test_lift_leaves_a_relaxed_foot_alone() -> void:
	assert_eq(FootAlignment.lift(SHIN, Vector3(0, -0.07, 0.15), deg_to_rad(45)).angle, 0.0)
	assert_eq(FootAlignment.lift(SHIN, SHIN, deg_to_rad(45)).angle, 0.0, "vecteurs alignés : rien")
	assert_eq(FootAlignment.ankle_angle(Vector3.ZERO, SHIN), 0.0)
