extends GutTest
## Personnages peints ([Figure2D]) : taille à l'écran, planches, directions.


func test_painted_child_keeps_its_own_height() -> void:
	assert_almost_eq(Figure2D.height_m("kame"), 1.35, 0.001)
	assert_true(Figure2D.has_art("kame"))
	assert_true(Figure2D.has_art("alma"))


func test_figure_without_sheet_takes_its_3d_height() -> void:
	assert_almost_eq(Figure2D.height_m("mariam"), 1.15, 0.001)
	assert_almost_eq(Figure2D.height_m("essomba"), 1.85, 0.001)


func test_unknown_figure_gets_default_height() -> void:
	assert_almost_eq(Figure2D.height_m("inconnu_2d"), Figure2D.DEFAULT_HEIGHT_M, 0.001)


func test_screen_height_follows_map_scale() -> void:
	var figure := Figure2D.create("alma", 100.0)
	assert_almost_eq(figure.height_px, 132.0, 0.01)
	figure.free()


func test_direction_names() -> void:
	assert_eq(Figure2D.direction_name(Vector2(0, 1)), "bas")
	assert_eq(Figure2D.direction_name(Vector2(0, -1)), "haut")
	assert_eq(Figure2D.direction_name(Vector2(-1, 0)), "gauche")
	assert_eq(Figure2D.direction_name(Vector2(1, 0)), "droite")


func test_steps_follow_the_ground_walked_not_the_clock() -> void:
	# Kevin : « on dirait qu'il glisse ». Les images suivent le sol parcouru (deux par pas).
	var figure := Figure2D.create("kame", 100.0)
	add_child_autofree(figure)
	figure.set_motion(Vector2.RIGHT, true)
	assert_eq(figure.column(), 0)
	figure.advance(Figure2D.STEP_M * 0.5)
	assert_eq(figure.column(), 1, "un demi-pas : image suivante")
	figure.advance(Figure2D.STEP_M * 1.5)
	assert_eq(figure.column(), 0, "deux pas : le cycle de quatre images est bouclé")
	var held := figure.column()
	figure._process(1.0)
	assert_eq(figure.column(), held, "menée par le sol, la planche n'avance pas avec le temps seul")
	figure.advance(Figure2D.RUN_STEP_M * 0.5, true)
	assert_eq(figure.column(), 1, "en courant, le pas est plus long")


func test_body_bobs_mid_step_and_rests_when_stopped() -> void:
	var figure := Figure2D.create("kame", 100.0)
	add_child_autofree(figure)
	figure.set_motion(Vector2.RIGHT, true)
	figure.advance(Figure2D.STEP_M * 0.5)
	assert_gt(figure.bob(), 0.0, "le corps monte au milieu du pas")
	figure.set_motion(Vector2.RIGHT, false)
	assert_eq(figure.bob(), 0.0)
	assert_eq(figure.column(), 0, "à l'arrêt : pose de passage")
