extends GutTest
## Deux hippopotames d'un même rang se cachaient l'un l'autre (15/12) : les voisins larges s'écartent.


func test_wide_neighbours_are_pushed_apart() -> void:
	var out := RankSpacing2D.spread([1.0, 1.4], [2.4, 2.4])
	assert_almost_eq(float(out[1]) - float(out[0]), 2.4 * RankSpacing2D.OVERLAP_KEPT, 0.001, "deux corps de 2,4 m ne se chevauchent plus que de leurs marges")


func test_narrow_neighbours_keep_their_place() -> void:
	var out := RankSpacing2D.spread([1.0, 2.0, 3.0], [0.6, 0.6, 0.6])
	assert_eq(out, [1.0, 2.0, 3.0], "des corps fins déjà espacés ne bougent pas")


func test_nobody_is_ever_pulled_closer() -> void:
	var out := RankSpacing2D.spread([1.0, 1.2, 5.0], [2.0, 2.0, 2.0])
	assert_gt(float(out[2]), 4.99, "le dernier, déjà loin, reste où il était")
	assert_gt(float(out[1]), float(out[0]), "l'ordre du rang est gardé")


func test_a_wide_rank_slides_back_inside_the_screen() -> void:
	var out := RankSpacing2D.spread([1.5, 1.6], [2.4, 2.4], 3.5, 1.1)
	assert_lt(float(out[1]), 3.5 - (1.2 - RankSpacing2D.EDGE_KEPT) + 0.01, "le second hippopotame entier dans l'écran, croupe comprise (défaut vu le 15/12)")
	assert_gt(float(out[0]), 1.09, "le premier ne passe pas la ligne de front")


func test_thin_bodies_never_go_past_the_centre_limit() -> void:
	var out := RankSpacing2D.spread([1.2, 2.2, 3.4], [0.9, 0.9, 0.9], 3.1, 1.1)
	assert_lt(float(out[-1]), 3.11, "un rang fin reste dans la borne de l'écran")
