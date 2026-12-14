extends GutTest
## Portraits des dialogues en 2D : Kamé à gauche, les autres à droite, une expression par humeur.


func test_every_mood_has_a_painted_expression() -> void:
	var settings := PortraitData2D.data()
	for mood: String in DialogueCut.shared().get("humeurs", {}):
		assert_true((settings["humeurs"] as Dictionary).has(mood), "humeur %s sans expression" % mood)
	assert_eq(PortraitData2D.problems(), PackedStringArray())


func test_kame_speaks_on_the_left_and_the_others_on_the_right() -> void:
	assert_true(PortraitData2D.is_left("kame"))
	assert_true(PortraitData2D.is_left("kame_adulte"))
	assert_false(PortraitData2D.is_left("fatou"))
	assert_false(PortraitData2D.is_left("sekou"))


func test_expression_cell_follows_the_grid_order() -> void:
	assert_eq(PortraitData2D.cell_of("neutre"), 0)
	assert_eq(PortraitData2D.cell_of(PortraitData2D.expression_of("colere")), 2)
	assert_eq(PortraitData2D.expression_of("inconnue"), "neutre")


func test_no_portrait_without_a_painting() -> void:
	assert_eq(PortraitData2D.file_of("personne"), "")
