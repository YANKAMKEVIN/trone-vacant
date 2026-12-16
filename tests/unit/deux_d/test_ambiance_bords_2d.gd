extends GutTest
## Camp de l'Aube (QA 2D) : des carrés pâles apparaissaient là où deux zones repeintes du décor se
## chevauchaient, et là où une zone recouvrait la lueur d'un feu.


func test_sway_zone_edges_are_transparent() -> void:
	var code := AmbienceAir2D.SWAY_SHADER.code
	assert_true(code.contains("COLOR = vec4(c, smoothstep(0.0, 0.5, win));"),
		"le bord d'une zone laisse voir ce qui est dessous")


func test_glows_are_drawn_over_the_repainted_zones() -> void:
	var ambience := Ambience2D.new()
	add_child_autofree(ambience)
	var painting := PlaceholderTexture2D.new()
	painting.size = Vector2(2048, 1529)
	ambience.build(AmbienceData2D.load_place("camp_aube"), painting, Vector2.ONE)
	var last_zone := -1
	var first_glow := ambience.get_child_count()
	for child in ambience.get_children():
		if String(child.name).begins_with("Souffle_"):
			last_zone = child.get_index()
		elif String(child.name).begins_with("Lueur_"):
			first_glow = mini(first_glow, child.get_index())
	if Graphics.tier != "bas":
		assert_gt(last_zone, -1, "le camp a ses zones de souffle")
	assert_lt(last_zone, first_glow)
