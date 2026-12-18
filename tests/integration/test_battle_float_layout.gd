extends GutTest

func test_weakness_and_damage_do_not_overlap_when_both_hit_the_top_limit() -> void:
	var label := Label.new()
	label.text = "Faiblesse !"
	add_child_autofree(label)
	label.position = Vector2(300, 70)
	var extent := Vector2(65, label.get_combined_minimum_size().y)
	var at := BattleFloatLayout.separate(Vector2(315, 70), extent, [label], 1280)
	assert_false(Rect2(at, extent).intersects(Rect2(label.position, label.get_combined_minimum_size())))
	assert_gte(at.y, 70.0)

func test_right_edge_uses_the_free_space_on_the_left() -> void:
	var label := Label.new()
	label.text = "Faiblesse !"
	add_child_autofree(label)
	label.position = Vector2(1170, 70)
	var extent := Vector2(65, label.get_combined_minimum_size().y)
	var at := BattleFloatLayout.separate(label.position, extent, [label], 1280)
	assert_lt(at.x, label.position.x)
	assert_false(Rect2(at, extent).intersects(Rect2(label.position, label.get_combined_minimum_size())))
