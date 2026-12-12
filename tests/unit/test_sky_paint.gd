extends GutTest
## Ciel peint : une peinture par région et par moment, accordée au ciel du moment, la lune la
## nuit, la seconde couche de nuages retirée au niveau bas, le dégradé quand il n'y a rien.

var cat: ClimateCatalog


func before_all() -> void:
	cat = ClimateCatalog.shared()


func _paint(region: String, moment: String, tier: String = "moyen") -> Dictionary:
	var conditions := ClimateResolver.resolve(cat, region, "", moment, 1)
	return SkyPaint.build(conditions, SkyProfile.build(conditions, tier), tier)


func test_every_region_and_moment_has_a_painting_on_disk() -> void:
	for region: String in cat.regions:
		for moment: String in ["matin", "jour", "soir", "nuit"]:
			var paint := SkyPaint.painting(region, moment)
			assert_false(paint.is_empty(), "%s, %s : pas de ciel peint" % [region, moment])
			if paint.is_empty():
				continue
			assert_true(ResourceLoader.exists(String(paint.image)), String(paint.image))
			assert_true(Color.html_is_valid(String(paint.haut)), "%s/%s haut" % [region, moment])
			assert_true(Color.html_is_valid(String(paint.bas)), "%s/%s bas" % [region, moment])


func test_region_without_its_own_painting_borrows_a_neighbour() -> void:
	var sky := {"peintures": {"a": {"jour": {"image": "a_jour"}}}, "emprunts": {"b": "a", "c": "b"}}
	assert_eq(SkyPaint.painting("b", "jour", sky).image, "a_jour")
	assert_eq(SkyPaint.painting("c", "jour", sky).image, "a_jour", "emprunt d'emprunt")
	assert_true(SkyPaint.painting("b", "nuit", sky).is_empty())
	assert_true(SkyPaint.painting("z", "jour", sky).is_empty())


func test_painting_follows_the_moment_sky() -> void:
	var paint := _paint("capitale", "soir")
	var light: Dictionary = cat.region("capitale").lumiere.soir
	assert_eq(paint.haut, Color(String(light.ciel_haut)))
	assert_eq(paint.horizon, Color(String(light.ciel_bas)))
	assert_string_contains(String(paint.image), "capitale_soir")
	assert_false(paint.nuit)
	assert_eq(paint.lune, "")


func test_night_shows_the_painted_moon() -> void:
	var paint := _paint("monts_voiles", "nuit")
	assert_true(paint.nuit)
	assert_false(String(paint.lune).is_empty(), "lune peinte prévue")
	assert_true(ResourceLoader.exists(paint.lune), "la peinture de la lune est importée")
	assert_gt(float(paint.lune_rayon), 0.0)


func test_low_tier_keeps_the_painting_without_the_near_clouds() -> void:
	assert_gt(float(_paint("source", "jour", "moyen").proche), 0.0)
	var low := _paint("source", "jour", "bas")
	assert_eq(float(low.proche), 0.0)
	assert_false(String(low.image).is_empty(), "le niveau bas garde la peinture")


func test_unknown_region_falls_back_to_the_gradient() -> void:
	var paint := SkyPaint.build({"region": "nulle_part"}, {"moment": "jour"}, "moyen")
	assert_eq(paint.image, "")


func test_star_direction_points_up_toward_the_sun() -> void:
	var star := SkyPaint.star_direction(Vector3(-35, 210, 0))
	assert_almost_eq(rad_to_deg(asin(star.y)), 35.0, 0.01)


func test_outdoor_place_gets_the_painted_sky_shader() -> void:
	var conditions := ClimateResolver.resolve(cat, "hautes_savanes", "", "jour", 5)
	var sky := ClimateSky.create(conditions, "moyen")
	add_child_autofree(sky)
	assert_not_null(sky.sky_material, "ciel peint")
	var material := sky.world.environment.sky.sky_material
	assert_true(material is ShaderMaterial)
	assert_true(bool((material as ShaderMaterial).get_shader_parameter("a_peinture")))
	assert_eq(sky.world.environment.sky.process_mode, Sky.PROCESS_MODE_QUALITY)
