extends GutTest
## L'herbe des routes ondule au vent (règle de Kevin : environnement vivant) : le matériau est
## un shader de balancement, qui garde le dégradé pied/pointe des sommets.


func test_grass_material_is_the_sway_shader() -> void:
	var material := TrailDressing.grass_material(Color("2e3a24"), Color("8c8a52"))
	assert_eq(material.shader.resource_path, TrailDressing.GRASS_SHADER)
	assert_eq(material.get_meta("pied"), Color("2e3a24"))
	assert_gt(float(material.shader.get_shader_uniform_list().size()), 2.0, "réglages du vent")


func test_shader_moves_the_tip_not_the_root() -> void:
	var code := load(TrailDressing.GRASS_SHADER).code as String
	assert_true(code.contains("VERTEX.y"), "l'amplitude croît avec la hauteur")
	assert_true(code.contains("TIME"), "elle varie dans le temps")
	assert_true(code.contains("MODEL_MATRIX"), "chaque touffe a sa phase")


func test_tufts_keep_their_tint() -> void:
	var material := TrailDressing.grass_material(Color("112233"), Color("445566"))
	var mesh: ArrayMesh = TrailDressing._tinted(TrailDressing.tuft_mesh(), material)
	assert_eq(mesh.surface_get_material(0), material)
	var colors: PackedColorArray = mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	assert_gt(colors.size(), 0)
	var low := Color("112233")
	var high := Color("445566")
	for c in colors:
		assert_between(c.r, low.r - 0.001, high.r + 0.001)
