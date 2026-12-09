extends GutTest
## Le guet des ennemis visibles : qui voit qui, et l'ouverture du combat qui en découle.

const SETTINGS: Dictionary = {"portee": 6.0, "demi_angle_deg": 35.0, "balayage_deg": 0.0,
	"contact": 1.4, "dos_deg": 110.0}


## Un guetteur à l'origine qui regarde vers +z (yaw = π).
func _watch() -> EncounterWatch:
	return EncounterWatch.create(Vector2.ZERO, PI, SETTINGS)


func test_sees_in_front_within_range_only() -> void:
	var w := _watch()
	assert_true(w.sees(Vector2(0, 5)))
	assert_true(w.sees(Vector2(1, 4)), "dans le cône")
	assert_false(w.sees(Vector2(0, 7)), "trop loin")
	assert_false(w.sees(Vector2(4, 1)), "hors du cône")
	assert_false(w.sees(Vector2(0, -3)), "derrière lui")


func test_seen_facing_him_is_normal() -> void:
	# Kamé descend vers lui (il regarde vers −z, yaw 0).
	assert_eq(_watch().step(0.1, Vector2(0, 5), 0.0), "normal")


func test_seen_with_back_turned_is_ambush() -> void:
	assert_eq(_watch().step(0.1, Vector2(0, 5), PI), "embuscade")


func test_touching_him_unseen_is_advantage() -> void:
	var w := _watch()
	assert_eq(w.step(0.1, Vector2(0, -3), 0.0), "", "derrière lui, pas encore au contact")
	assert_eq(w.step(0.1, Vector2(0, -1.2), 0.0), "avantage")


func test_gaze_sweeps_with_time() -> void:
	var w := EncounterWatch.create(Vector2.ZERO, PI, {"balayage_deg": 40.0, "balayage_periode": 4.0})
	var side := Vector2(4, 2.5)
	assert_false(w.sees(side), "au repos, il regarde droit devant")
	w.time = 1.0
	assert_true(w.sees(side), "un quart de période plus tard, le balayage l'atteint")
	w.time = 3.0
	assert_false(w.sees(side), "puis il regarde de l'autre côté")


func test_direction_matches_godot_forward() -> void:
	assert_almost_eq(EncounterWatch.direction(0.0), Vector2(0, -1), Vector2(0.001, 0.001))
	assert_almost_eq(EncounterWatch.direction(PI / 2), Vector2(-1, 0), Vector2(0.001, 0.001))
