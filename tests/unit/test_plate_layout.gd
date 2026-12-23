extends GutTest


func test_four_coincident_plates_stay_inside_and_do_not_overlap() -> void:
	for width in [1920, 2340]:
		var anchors: Array[Vector2] = []
		var sizes: Array[Vector2] = []
		for i in 4:
			anchors.append(Vector2(width - 1, 200))
			sizes.append(Vector2(420, 160))
		var bounds := Rect2(0, 190, width, 460)
		var rects := PlateLayout.arrange(anchors, sizes, bounds, 12)
		assert_eq(rects.size(), 4)
		for i in rects.size():
			assert_true(bounds.encloses(rects[i]))
			for j in range(i):
				assert_false(rects[i].intersects(rects[j]))


## Deux soldats proches : la seconde plaque monte au-dessus de la première plutôt que de
## descendre se poser sur la tête du soldat (vu sur S24, soldat B).
func test_crowded_plate_goes_up_not_onto_the_head() -> void:
	var anchors: Array[Vector2] = [Vector2(600, 330), Vector2(640, 350)]
	var sizes: Array[Vector2] = [Vector2(200, 60), Vector2(200, 60)]
	var rects := PlateLayout.arrange(anchors, sizes, Rect2(0, 100, 1920, 500), 12)
	assert_false(rects[1].intersects(rects[0]), "sans chevaucher")
	assert_lte(rects[1].position.y, 350.0 - 60.0, "elle ne descend pas sur la tête")


## Deux soldats côte à côte : la seconde plaque se range juste à côté de la première, au-dessus
## de son soldat, pas loin à gauche au-dessus du vide (contrôle du Mac, soldat B).
func test_neighbour_plate_stays_beside_its_fighter() -> void:
	var anchors: Array[Vector2] = [Vector2(1805, 330), Vector2(2030, 330)]
	var sizes: Array[Vector2] = [Vector2(250, 120), Vector2(250, 120)]
	var rects := PlateLayout.arrange(anchors, sizes, Rect2(0, 100, 2340, 500), 16)
	assert_false(rects[1].grow(15).intersects(rects[0]), "sans se toucher")
	assert_lt(absf(rects[1].get_center().x - 2030.0), 130.0, "au-dessus de son soldat")
	assert_lte(rects[1].position.y, 210.0 + 1.0, "sans descendre sur sa tête")


func test_three_tactical_plates_fit_the_training_band() -> void:
	for width in [1920, 2340]:
		var anchors: Array[Vector2] = [Vector2(900, 400), Vector2(950, 400), Vector2(1000, 400)]
		var sizes: Array[Vector2] = []
		for i in 3:
			sizes.append(Vector2(UiTokens.size("combat_plaque_largeur"),
				UiTokens.size("combat_plaque_tactique_hauteur")))
		var available: float = float(width) - UiTokens.size("combat_action_largeur") \
			- 2.0 * UiTokens.size("marge_ecran")
		var bounds := Rect2(0, 280, available, 368)
		var rects := PlateLayout.arrange(anchors, sizes, bounds, 12)
		for i in rects.size():
			assert_true(bounds.encloses(rects[i]))
			for j in range(i):
				assert_false(rects[i].intersects(rects[j]))


## Le 23/12, chercher une place à chaque image coûtait la moitié d'un combat : une plaque libre reste où
## elle est, et seule une plaque gênée cherche la place la plus proche.
func test_a_free_plate_stays_put_and_a_blocked_one_takes_the_nearest_place() -> void:
	var bounds := Rect2(0, 100, 1920, 600)
	var anchors: Array[Vector2] = [Vector2(400, 400), Vector2(1200, 400), Vector2(420, 410)]
	var sizes: Array[Vector2] = [Vector2(200, 100), Vector2(200, 100), Vector2(200, 100)]
	var rects := PlateLayout.arrange(anchors, sizes, bounds, 16)
	assert_eq(rects[0].position, Vector2(300, 300))
	assert_eq(rects[1].position, Vector2(1100, 300))
	assert_false(rects[2].grow(15).intersects(rects[0]))
	assert_lt(rects[2].position.distance_to(Vector2(320, 310)), 240.0)
