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
