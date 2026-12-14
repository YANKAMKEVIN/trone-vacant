extends GutTest
## Les corps peints vivent à l'arrêt : souffle, clignement, yeux relevés au bon endroit.


func test_every_painted_person_has_eyes_on_the_face() -> void:
	for who: String in Figure2D.data().figures:
		if BodyLife2D.inert(who) or Figure2D.columns(who) < 4:
			continue
		var sheet := (load(str(Figure2D.entry(who).planche)) as Texture2D).get_image()
		if sheet.is_compressed():
			sheet.decompress()
		var cell := Vector2(sheet.get_size()) / Vector2(Figure2D.columns(who), 4)
		for row: String in ["bas", "gauche", "droite"]:
			var eyes := BodyLife2D.eyes(who, row)
			assert_eq(eyes.size(), 2 if row == "bas" else 1, "%s, %s : yeux relevés" % [who, row])
			for eye: Array in eyes:
				var at := Vector2(Figure2D.rest_column(who, row), Figure2D.ROWS[row]) * cell + Vector2(eye[0], eye[1])
				assert_lt(float(eye[1]), cell.y * 0.3, "%s : l'œil est dans la tête" % who)
				var low := 1.0
				var high := 0.0
				for dx in range(-int(eye[2]), int(eye[2]) + 1):
					for dy in range(-int(eye[3]), int(eye[3]) + 1):
						var c := sheet.get_pixelv(Vector2i(at) + Vector2i(dx, dy))
						low = minf(low, c.get_luminance())
						high = maxf(high, c.get_luminance())
				assert_gt(sheet.get_pixelv(Vector2i(at)).a, 0.9, "%s, %s : l'œil est sur le visage" % [who, row])
				assert_gt(high - low, 0.15, "%s, %s : un œil peint sous la paupière" % [who, row])


func test_breath_goes_down_and_comes_back() -> void:
	var seen: Array = range(0, 200).map(func(i: int) -> float: return BodyLife2D.exhale(i * 0.05, 0.4))
	assert_almost_eq(float(seen.min()), 0.0, 0.01)
	assert_gt(float(seen.max()), 0.95)


func test_eyes_are_open_most_of_the_time_but_do_close() -> void:
	for pace: float in [0.0, 0.37, 0.9]:
		var shut := 0
		var total := 60 * 60
		for i in total:
			if BodyLife2D.lids(i / 60.0, pace) > 0.6:
				shut += 1
		assert_gt(shut, 30, "il cligne dans la minute")
		assert_lt(float(shut) / total, 0.06, "jamais les yeux clos longtemps")


func test_a_walking_body_neither_breathes_nor_blinks() -> void:
	var body: Figure2D = add_child_autofree(Figure2D.create("kame", 60.0))
	assert_not_null(body.life)
	body.set_motion(Vector2.DOWN, true)
	for i in 400:
		body.life.step(0.05, not body.walking, body.facing, false)
		assert_eq(float(body.life.material.get_shader_parameter("exhale")), 0.0)
		assert_eq(float(body.life.material.get_shader_parameter("lids")), 0.0)
		if is_failing():
			return


func test_objects_do_not_breathe() -> void:
	var post: Figure2D = add_child_autofree(Figure2D.create("poteau", 60.0))
	assert_null(post.life)


func test_reduced_motion_keeps_only_the_blink() -> void:
	var body: Figure2D = add_child_autofree(Figure2D.create("kame", 60.0))
	var blinked := false
	for i in 400:
		body.life.step(0.03, true, "bas", true)
		blinked = blinked or float(body.life.material.get_shader_parameter("lids")) > 0.5
		assert_eq(float(body.life.material.get_shader_parameter("exhale")), 0.0)
	assert_true(blinked)


## Contrôle du 14/12 : le premier shader effaçait la lumière des torches et la transparence du corps
## caché. Un shader de corps garde la couleur reçue du sommet.
func test_the_life_shader_keeps_the_tint_of_the_place() -> void:
	var code := BodyLife2D.SHADER.code
	assert_true(code.contains("tint = COLOR;"))
	assert_true(code.contains("COLOR = color * tint;"))
