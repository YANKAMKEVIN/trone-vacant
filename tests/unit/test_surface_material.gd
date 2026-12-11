extends GutTest
## Matériaux peints de l'architecture : texture projetée dans le monde, couleur de secours.

const FLOOR := "res://assets/decor/salle_du_trone/textures/sol.jpg"


func test_square_texture_repeats_once_per_tile() -> void:
	var scale := SurfaceMaterial.scale_for({"tile_m": 2.0}, Vector2(1024, 1024))
	assert_almost_eq(scale, Vector3(0.5, 0.5, 0.5), Vector3.ONE * 0.0001)


func test_wide_texture_keeps_its_proportions() -> void:
	# Le tapis : 1024 × 495 px sur 2,6 m de large, donc un motif tous les 1,257 m.
	var scale := SurfaceMaterial.scale_for({"tile_m": 2.6}, Vector2(1024, 495))
	assert_almost_eq(1.0 / scale.x, 2.6, 0.0001)
	assert_almost_eq(1.0 / scale.z, 2.6 * 495.0 / 1024.0, 0.0001)


func test_tile_size_has_a_default_and_a_floor() -> void:
	assert_almost_eq(SurfaceMaterial.scale_for({}, Vector2(8, 8)).x, 1.0 / SurfaceMaterial.DEFAULT_TILE_M, 0.0001)
	assert_true(is_finite(SurfaceMaterial.scale_for({"tile_m": 0.0}, Vector2(8, 8)).x))


func test_textured_surface_is_world_triplanar() -> void:
	var material := SurfaceMaterial.build({"albedo": FLOOR, "tile_m": 2.4, "roughness": 0.5}, "5a2f25")
	assert_not_null(material.albedo_texture)
	assert_true(material.uv1_triplanar and material.uv1_world_triplanar)
	assert_eq(material.albedo_color, Color.WHITE, "la texture n'est pas teintée par la couleur de secours")
	# La carte de rugosité (moyenne 0,8) module la valeur du lieu : 0,5 / 0,8 en moyenne 0,5.
	assert_almost_eq(material.roughness, 0.5 / 0.8, 0.0001)
	assert_true(material.texture_filter == BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC)


func test_missing_texture_falls_back_to_color() -> void:
	var material := SurfaceMaterial.build({"albedo": "res://introuvable.jpg"}, "5a2f25")
	assert_null(material.albedo_texture)
	assert_false(material.uv1_triplanar)
	assert_eq(material.albedo_color, Color("5a2f25"))


func test_offset_is_read() -> void:
	var material := SurfaceMaterial.build({"albedo": FLOOR, "offset": [0.5, 0.0, 0.25]}, "000000")
	assert_eq(material.uv1_offset, Vector3(0.5, 0.0, 0.25))


func test_painted_surface_gets_its_relief_maps() -> void:
	var material := SurfaceMaterial.build({"albedo": FLOOR}, "000000")
	assert_true(material.normal_enabled, "carte de relief posée à côté de la peinture")
	assert_not_null(material.normal_texture)
	assert_not_null(material.roughness_texture)
	assert_almost_eq(material.normal_scale, 1.0, 0.0001)


func test_relief_depth_is_read_and_zero_turns_it_off() -> void:
	var deep := SurfaceMaterial.build({"albedo": FLOOR, "relief": 1.6}, "000000")
	assert_almost_eq(deep.normal_scale, 1.6, 0.0001)
	var flat := SurfaceMaterial.build({"albedo": FLOOR, "relief": 0.0, "roughness": 0.5}, "000000")
	assert_false(flat.normal_enabled)
	assert_null(flat.roughness_texture)
	assert_almost_eq(flat.roughness, 0.5, 0.0001)


func test_texture_without_relief_maps_stays_smooth() -> void:
	var material := SurfaceMaterial.build(
		{"albedo": "res://assets/decor/prologue/textures/jardin_herbe.jpg"}, "000000")
	assert_not_null(material.albedo_texture)
	assert_false(material.normal_enabled)
