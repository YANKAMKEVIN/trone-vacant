extends GutTest
## Talus du Sentier et rebord de l'École vu de la Forêt (chapitre 1) : herbe non étirée, crêtes plantées,
## pins lointains voilés ; rien ne change ailleurs.


func test_crest_tufts_stand_on_bulges_off_the_path() -> void:
	var layout := RoomLayout.load_place("sentier_brumes")
	var spec: Dictionary = layout.data.dehors.touffes[0].crete
	var spots := CrestTufts.spots(spec, layout)
	assert_between(spots.size(), 60, 1500)
	assert_eq(spots, CrestTufts.spots(spec, layout), "les mêmes à chaque visite")
	for spot in spots:
		var at := Vector2(spot.x, spot.y)
		assert_gte(CrestTufts.bulge(layout.field(), at), float(spec.bombe))
		assert_gt(layout.field().sample(layout.field().f, at), 0.0, "hors du praticable")


func test_crest_tufts_need_a_traced_place() -> void:
	assert_eq(CrestTufts.spots({"graine": 1}, null).size(), 0)


func test_grass_on_tilted_planes_is_asked_for() -> void:
	var surfaces := {}
	assert_false(RidgeGround.material({}, surfaces).get_shader_parameter("incline"))
	assert_true(RidgeGround.material({"incline": true}, surfaces).get_shader_parameter("incline"))


func test_veiled_pines_take_the_haze_and_leave_the_shared_material_alone() -> void:
	var model := DataFile.load_dict("res://data/decor/pin_monts.json")
	var shared := PineMesh.material(model)
	var own := PineGrove.veiled(shared, 0.5)
	assert_eq(shared.shader, PineMesh.SHADER)
	for part: String in ["fog_disabled", "uniform vec3 brume", "EMISSION = brume * part"]:
		assert_string_contains(own.shader.code, part)
	assert_eq(float(own.get_shader_parameter("part")), 0.5)


func test_far_and_near_school_share_their_thatch_tint() -> void:
	for place: String in ["sentier_brumes", "foret_brumes"]:
		var school: Dictionary = RoomLayout.load_place(place).data.lointain.reglages.reperes_lieux.ecole
		assert_true((school.teintes as Dictionary).has("chaume"), place)


## Au bord du plateau de la Forêt, la brume de nuit teignait les pins en cobalt.
func test_far_pines_can_lose_the_blue_of_the_night() -> void:
	var haze := Color("14293c")
	assert_eq(PineGrove.sober(haze, 0.0), haze, "inactif par défaut")
	var calm := PineGrove.sober(haze, 0.7)
	assert_lt(calm.s, haze.s * 0.6)
	assert_almost_eq(calm.get_luminance(), haze.get_luminance(), 0.01)
