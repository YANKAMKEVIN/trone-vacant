extends GutTest
func test_only_a_balanced_leading_direction_is_removed() -> void:
	assert_eq(StageDirection.after_leading_action("(Elle recule.) Non."),"Non.")
	assert_eq(StageDirection.after_leading_action("(She steps back.) No."),"No.")
	assert_eq(StageDirection.after_leading_action("(Elle recule (un pas).) Non."),"Non.")
	assert_eq(StageDirection.after_leading_action("Non. (Elle recule.)"),"Non. (Elle recule.)")
	assert_eq(StageDirection.after_leading_action("(Une parenthèse non refermée"),"(Une parenthèse non refermée")
