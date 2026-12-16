extends GutTest
## Le marchand ne sourit pas en annonçant la mort du roi (QA 2D).


func test_the_merchant_has_a_sad_face_of_his_own() -> void:
	assert_true(PortraitData2D.is_sheet("marchand"), "une seule image souriante")
	var sheet := (load(PortraitData2D.file_of("marchand")) as Texture2D).get_image()
	sheet.decompress()
	var side := sheet.get_width() / 3
	var joy := PortraitData2D.cell_of(PortraitData2D.expression_of("joie"))
	var sad := PortraitData2D.cell_of(PortraitData2D.expression_of("tristesse"))
	assert_ne(joy, sad)
	var changed := 0
	for y in range(160, 185):
		for x in range(125, 195):
			var a := sheet.get_pixel(joy % 3 * side + x, joy / 3 * side + y)
			var b := sheet.get_pixel(sad % 3 * side + x, sad / 3 * side + y)
			if absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) > 0.12:
				changed += 1
	assert_gt(changed, 150, "la bouche n'a pas changé")
