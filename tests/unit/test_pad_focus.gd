extends GutTest
## Parcours au focus ([PadFocus]) : la cible voisine dans une direction, la ligne ou la colonne
## d'abord, rien au bord, et la répétition quand on garde la direction.


func _grid() -> Array[Rect2]:
	# Deux lignes de trois cases de 100 × 60, écartées de 20.
	var out: Array[Rect2] = []
	for row in 2:
		for col in 3:
			out.append(Rect2(col * 120.0, row * 80.0, 100.0, 60.0))
	return out


func test_moves_along_rows_and_columns() -> void:
	var g := _grid()
	assert_eq(PadFocus.pick(g[0], g, Vector2i(1, 0)), 1)
	assert_eq(PadFocus.pick(g[1], g, Vector2i(1, 0)), 2)
	assert_eq(PadFocus.pick(g[1], g, Vector2i(0, 1)), 4)
	assert_eq(PadFocus.pick(g[4], g, Vector2i(-1, 0)), 3)
	assert_eq(PadFocus.pick(g[4], g, Vector2i(0, -1)), 1)


func test_nothing_beyond_the_edge() -> void:
	var g := _grid()
	assert_eq(PadFocus.pick(g[2], g, Vector2i(1, 0)), -1)
	assert_eq(PadFocus.pick(g[0], g, Vector2i(0, -1)), -1)
	assert_eq(PadFocus.pick(g[0], g, Vector2i.ZERO), -1)


func test_same_row_beats_a_closer_diagonal() -> void:
	var from := Rect2(0, 0, 100, 60)
	var far_same_row := Rect2(400, 10, 100, 60)
	var near_diagonal := Rect2(150, 200, 100, 60)
	var rects: Array[Rect2] = [from, far_same_row, near_diagonal]
	assert_eq(PadFocus.pick(from, rects, Vector2i(1, 0)), 1)


func test_a_column_of_cards_goes_down_one_by_one() -> void:
	var cards: Array[Rect2] = [Rect2(1200, 300, 600, 128), Rect2(1200, 444, 600, 128), Rect2(1200, 588, 600, 128)]
	assert_eq(PadFocus.pick(cards[0], cards, Vector2i(0, 1)), 1)
	assert_eq(PadFocus.pick(cards[1], cards, Vector2i(0, 1)), 2)
	assert_eq(PadFocus.pick(cards[2], cards, Vector2i(0, 1)), -1)


func test_step_of_a_stick() -> void:
	assert_eq(PadFocus.step_of(Vector2(0.2, 0.1)), Vector2i.ZERO, "sous le seuil")
	assert_eq(PadFocus.step_of(Vector2(0.9, 0.3)), Vector2i(1, 0))
	assert_eq(PadFocus.step_of(Vector2(-0.2, -0.7)), Vector2i(0, -1))
	assert_eq(PadFocus.step_of(Vector2(0.0, 1.0)), Vector2i(0, 1))


func test_held_direction_repeats_after_a_delay() -> void:
	var f := PadFocus.from_settings({"delai_repetition_s": 0.4, "intervalle_repetition_s": 0.1})
	var down := Vector2i(0, 1)
	assert_eq(f.repeat(down, 0.016), down, "premier pas tout de suite")
	var steps := 0
	for i in 20:  # 0,2 s de plus : pas encore de répétition
		if f.repeat(down, 0.01) != Vector2i.ZERO:
			steps += 1
	assert_eq(steps, 0)
	for i in 40:  # 0,4 s de plus : délai passé, puis un pas toutes les 0,1 s
		if f.repeat(down, 0.01) != Vector2i.ZERO:
			steps += 1
	assert_between(steps, 2, 3)
	assert_eq(f.repeat(Vector2i.ZERO, 0.01), Vector2i.ZERO, "relâché")
	assert_eq(f.repeat(down, 0.01), down, "un nouvel appui repart tout de suite")
