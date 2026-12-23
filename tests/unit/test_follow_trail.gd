extends GutTest
## Les pas du héros, que suivent ses compagnons (logique pure, [FollowTrail]).

var trail: FollowTrail


func before_each() -> void:
	trail = FollowTrail.load_default()


func test_reset_lays_a_straight_trail_behind_the_hero() -> void:
	trail.reset(Vector3(1, 0, 2), Vector3.BACK)
	assert_almost_eq(trail.slot(0).distance_to(Vector3(1, 0, 2 + trail.gap)), 0.0, 1e-4)
	assert_almost_eq(trail.slot(1).distance_to(Vector3(1, 0, 2 + 2 * trail.gap)), 0.0, 1e-4)


func test_followers_walk_in_the_hero_footsteps_around_a_corner() -> void:
	trail.reset(Vector3.ZERO, Vector3.BACK)
	# Le héros va vers −z, puis tourne à droite (+x) au coin (0, −3).
	var at := Vector3.ZERO
	for i in 30:
		at += Vector3(0, 0, -0.1)
		trail.record(at)
	for i in 10:
		at += Vector3(0.1, 0, 0)
		trail.record(at)
	# Le premier suiveur, à 1,4 m derrière, est encore dans l'allée : x = 0.
	var first := trail.slot(0)
	assert_almost_eq(first.x, 0.0, 1e-4, "il ne coupe pas le coin")
	assert_almost_eq(first.z, -3.0 + (trail.gap - 1.0), 0.05)


func test_trail_keeps_only_what_it_needs() -> void:
	trail.reset(Vector3.ZERO, Vector3.BACK)
	var at := Vector3.ZERO
	for i in 400:
		at += Vector3(0.05, 0, 0)
		trail.record(at)
	var length := 0.0
	for i in range(1, trail.points.size()):
		length += trail.points[i].distance_to(trail.points[i - 1])
	assert_true(length <= trail.keep_length() + trail.spacing + 0.05, "%.2f m gardés" % length)
	assert_true(trail.points.size() < 60, "%d points" % trail.points.size())


func test_follow_speed_slows_at_its_place_and_catches_up() -> void:
	assert_eq(trail.follow_speed(0.1, 0.0, 0.1), 0.0, "à sa place : immobile")
	var speed := 0.0
	for i in 60:
		speed = trail.follow_speed(5.0, speed, 1.0 / 60.0)
	assert_almost_eq(speed, trail.max_speed, 1e-4, "en retard : il court, sans dépasser le plafond")
	assert_true(trail.max_speed > 3.73, "plus vite que la course de Kamé : il rattrape")


func test_teleport_beyond_the_limit() -> void:
	assert_false(trail.too_far(trail.teleport - 0.1))
	assert_true(trail.too_far(trail.teleport + 0.1))


func test_point_behind_on_an_empty_or_short_trail() -> void:
	var empty := FollowTrail.new()
	assert_eq(empty.point_behind(3.0), Vector3.ZERO)
	empty.record(Vector3(2, 0, 2))
	assert_true(empty.points.size() > 1, "première trace posée derrière")


func test_make_way_steps_aside_when_the_hero_comes_back() -> void:
	var at := Vector3(0, 0, -1.0)
	var aside := trail.make_way(at, Vector3.ZERO, Vector2(0, -1.2))
	assert_ne(aside, at, "le héros vient sur lui : il s'écarte")
	assert_almost_eq(absf(aside.x), trail.side_step, 1e-4, "sur le côté, hors du passage")
	assert_eq(trail.make_way(at, Vector3.ZERO, Vector2(0, 1.2)), at, "le héros s'éloigne : rien")
	assert_eq(trail.make_way(at, Vector3.ZERO, Vector2.ZERO), at, "héros arrêté : rien")
	var far := Vector3(0, 0, -3)
	assert_eq(trail.make_way(far, Vector3.ZERO, Vector2(0, -1.2)), far, "loin : rien")
	var beside := Vector3(1.5, 0, -0.5)
	assert_eq(trail.make_way(beside, Vector3.ZERO, Vector2(0, -1.2)), beside, "déjà à côté : rien")
	assert_true(trail.make_way(Vector3(-0.2, 0, -0.8), Vector3.ZERO, Vector2(0, -1)).x < 0.0,
		"il s'écarte du côté où il est déjà")


func test_a_companion_between_camera_and_hero_steps_aside() -> void:
	# Vu sur le S24 : un compagnon collé devant la caméra cachait les jambes de Kamé.
	var trail := FollowTrail.new()
	var behind := Vector3(0, 0, 1.4)  # caméra derrière le héros (angle 0)
	var right := trail.clear_view(behind, Vector3.ZERO, 0.0, 1.0)
	assert_almost_eq(right, Vector3(trail.view_gap, 0, 1.4), Vector3.ONE * 0.001)
	assert_almost_eq(trail.clear_view(behind, Vector3.ZERO, 0.0, -1.0).x, -trail.view_gap, 0.001)
	var ahead := Vector3(0, 0, -1.4)
	assert_eq(trail.clear_view(ahead, Vector3.ZERO, 0.0, 1.0), ahead, "devant le héros : rien ne change")
	var wide := Vector3(2.0, 0, 1.4)
	assert_eq(trail.clear_view(wide, Vector3.ZERO, 0.0, 1.0), wide, "déjà hors du regard")
