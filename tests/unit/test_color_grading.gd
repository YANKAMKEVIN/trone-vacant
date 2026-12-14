extends GutTest
## Étalonnage des couleurs par région et par moment ([ColorGrading]) : chaque région du climat
## a le sien, discret ; la nuit désature, le soir réchauffe ; un inconnu ne change rien.


func test_every_region_has_a_grade() -> void:
	var grading: Dictionary = ColorGrading.data().regions
	var json: Dictionary = DataFile.load_dict("res://data/climat/regions.json")
	var all: Dictionary = json.get("regions", json)
	for id: String in all:
		if id.begins_with("_"):
			continue
		assert_true(grading.has(id), id + " : étalonnage")


func test_grades_stay_discreet() -> void:
	for id: String in ColorGrading.data().regions:
		for moment in ["matin", "jour", "soir", "nuit"]:
			var grade := ColorGrading.for_place(id, moment)
			assert_between(grade.saturation, 0.75, 1.25, "%s %s saturation" % [id, moment])
			assert_between(grade.contraste, 0.9, 1.15, "%s %s contraste" % [id, moment])
			assert_between(grade.luminosite, 0.9, 1.1, "%s %s luminosité" % [id, moment])


func test_night_desaturates_and_evening_warms() -> void:
	var day := ColorGrading.for_place("hautes_savanes", "jour")
	assert_lt(ColorGrading.for_place("hautes_savanes", "nuit").saturation, day.saturation)
	assert_gt(ColorGrading.for_place("hautes_savanes", "soir").saturation, day.saturation)


func test_unknown_place_is_neutral() -> void:
	assert_true(ColorGrading.is_neutral(ColorGrading.for_place("nulle_part", "jour")))


func test_sky_applies_the_grade() -> void:
	var conditions := {"region": "lacs_de_brume", "moment": "jour", "lumiere": {}, "meteo": []}
	var sky := ClimateSky.create(conditions, "moyen")
	autofree(sky)
	var environment: Environment = sky.world.environment
	assert_true(environment.adjustment_enabled)
	assert_lt(environment.adjustment_saturation, 1.0, "les lacs sont pâles")
