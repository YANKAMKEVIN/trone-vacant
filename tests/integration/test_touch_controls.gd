extends GutTest
## Les commandes tactiles couvrent l'écran et font marcher le joueur au pouce gauche.
## Bug S24 du 9 décembre : sous un CanvasLayer, le contrôle restait à 0 × 0 et tous les doigts
## partaient à la caméra.

var place: Place


func before_each() -> void:
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/salle_du_trone.json"))
	place = Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(2)


func _touch(index: int, at: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = at
	event.pressed = pressed
	place.stick._input(event)


func _drag(index: int, at: Vector2, relative: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = index
	event.position = at
	event.relative = relative
	place.stick._input(event)


func test_controls_cover_the_screen() -> void:
	var view := place.get_viewport().get_visible_rect().size
	assert_eq(place.stick.size, view)
	assert_gt(place.stick.rest_center().x, 0.0)
	assert_lt(place.stick.rest_center().x, view.x / 2)


func test_right_thumb_turns_the_camera_only() -> void:
	var view := place.get_viewport().get_visible_rect().size
	var yaw := place.camera_rig.yaw
	var at := Vector2(view.x * 0.8, view.y * 0.5)
	_touch(1, at, true)
	_drag(1, at + Vector2(120, 0), Vector2(120, 0))
	assert_eq(place.stick.vector, Vector2.ZERO)
	assert_ne(place.camera_rig.yaw, yaw)


func test_right_thumb_tilts_the_camera_within_limits() -> void:
	# Retour de Kevin sur S24 (9 décembre) : la caméra ne s'inclinait pas.
	var view := place.get_viewport().get_visible_rect().size
	var rig := place.camera_rig
	var start := rig.pitch
	var at := Vector2(view.x * 0.8, view.y * 0.5)
	_touch(1, at, true)
	_drag(1, at + Vector2(0, -60), Vector2(0, -60))
	assert_gt(rig.pitch, start, "glisser vers le haut fait regarder plus haut")
	assert_almost_eq(rig.arm.rotation.x, rig.pitch, 0.0001)
	_drag(1, at, Vector2(0, -5000))
	assert_almost_eq(rig.pitch, deg_to_rad(float(rig.settings.pitch_max_deg)), 0.0001)
	# Retour de Kevin sur S24 (22 décembre) : la caméra ne permettait pas de voir le ciel.
	assert_almost_eq(rig.arm.rotation.x, deg_to_rad(float(rig.settings.bras_max_deg)), 0.0001, "jamais sous le sol")
	var forward := -rig.camera.global_basis.z
	assert_gt(forward.y, 0.4, "la caméra seule lève les yeux vers le ciel")
	_drag(1, at, Vector2(0, 5000))
	assert_almost_eq(rig.pitch, deg_to_rad(float(rig.settings.pitch_min_deg)), 0.0001, "jamais à la verticale")


func test_left_thumb_moves_the_player() -> void:
	var view := place.get_viewport().get_visible_rect().size
	var start := place.player.global_position
	var at := Vector2(view.x * 0.2, view.y * 0.7)
	_touch(0, at, true)
	_drag(0, at + Vector2(0, -200), Vector2(0, -200))
	assert_gt(place.stick.vector.y, 0.5, "le joystick penche vers l'avant")
	await wait_physics_frames(30)
	assert_gt(start.distance_to(place.player.global_position), 0.3, "le joueur avance")
	_touch(0, at + Vector2(0, -200), false)
	assert_eq(place.stick.vector, Vector2.ZERO)
