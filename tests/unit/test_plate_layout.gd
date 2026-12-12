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
