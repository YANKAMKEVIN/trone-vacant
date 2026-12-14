extends GutTest
## Le fond de combat peint répond aux coups ([BattleEcho2D]).


func _backdrop(id: String) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = load("res://assets/deux_d/combat/%s.webp" % id)
	rect.size = Vector2(1920, 1080)
	add_child_autofree(rect)
	Ambience2D.attach_backdrop(rect, id)
	return rect


func _echo(rect: TextureRect) -> BattleEcho2D:
	return rect.get_node("Ambiance/Echo") as BattleEcho2D


func _material(rect: TextureRect, pattern: String) -> ShaderMaterial:
	return (rect.get_node("Ambiance").find_children(pattern, "Polygon2D", false, false)[0] as Polygon2D).material


func test_a_heavy_blow_whips_leaves_and_opens_the_mist_then_all_settles() -> void:
	var rect := _backdrop("foret_brumes")
	var echo := _echo(rect)
	echo.strike("eclat_lourd", Vector2(0.5, 0.6), Color.WHITE, 1.0, false)
	for i in 10:
		echo._process(0.016)
	var sway := _material(rect, "Souffle_*")
	assert_gt(absf((sway.get_shader_parameter("blow") as Vector2).x), 0.5, "feuillage fouetté")
	assert_gt(float(_material(rect, "Brume_*").get_shader_parameter("opening")), 100.0, "brume ouverte")
	assert_true((echo.get_node("Chute_0") as CPUParticles2D).emitting, "des aiguilles tombent")
	for i in 400:
		echo._process(0.016)
	assert_almost_eq((sway.get_shader_parameter("blow") as Vector2).x, 0.0, 0.05, "tout se calme")
	assert_lt((_material(rect, "Brume_*").get_shader_parameter("walker") as Vector4).x, -9000.0, "brume refermée")


func test_a_light_blow_drops_no_leaf_and_reduced_motion_keeps_still() -> void:
	var rect := _backdrop("foret_brumes")
	var echo := _echo(rect)
	echo.strike("estoc", Vector2(0.5, 0.6), Color.WHITE, 1.0, false)
	assert_false((echo.get_node("Chute_0") as CPUParticles2D).emitting)
	var calm := _backdrop("foret_brumes")
	_echo(calm).strike("eclair_ciel", Vector2(0.5, 0.6), Color.CYAN, 1.0, true)
	_echo(calm)._process(0.016)
	assert_false((_echo(calm).get_node("Chute_0") as CPUParticles2D).emitting, "mouvements réduits")
	assert_true((_echo(calm).get_node("LueurDeCoup") as Sprite2D).visible, "la lueur reste")


func test_water_takes_a_ring_at_the_garden() -> void:
	var rect := _backdrop("jardins_fleuve")
	_echo(rect).strike("onde", Vector2(0.4, 0.8), Color.WHITE, 1.0, false)
	_echo(rect)._process(0.1)
	assert_gt((_material(rect, "Eau_*").get_shader_parameter("ripple") as Vector4).w, 0.0)


func test_the_painting_shakes_with_the_camera_without_showing_its_edge() -> void:
	var rect := _backdrop("cour_armes")
	var camera := Camera3D.new()
	camera.position = Vector3(0, 0.8, 10)
	camera.fov = 25.0
	add_child_autofree(camera)
	_echo(rect).follow(camera)
	for push: float in [0.03, -0.03, 2.0]:
		camera.h_offset = push
		_echo(rect)._process(0.016)
		assert_eq(signf(rect.position.x), -signf(push), "le fond suit la secousse")
		var seen := rect.get_transform() * Rect2(Vector2.ZERO, rect.size)
		assert_true(seen.grow(0.5).encloses(Rect2(0, 0, 1920, 1080)), "aucun bord vide")
	camera.h_offset = 0.0
	_echo(rect)._process(0.016)
	assert_almost_eq(rect.position.x, 0.0, 0.01)
