extends GutTest
## Identité des personnages 2D : bug du 14 décembre, Kamé adulte avait été peint d'après une
## planche qui ne lui ressemblait pas. Toute planche est comparée à son modèle 3D officiel et
## inscrite dans data/deux_d/identite.json ; une nouvelle planche non comparée fait échouer la CI.

const PATH: String = "res://data/deux_d/identite.json"


func _identity() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(PATH))


func test_every_painted_figure_was_compared_to_its_model() -> void:
	var book := _identity()
	var known: Array = (book.conforme as Array) + (book.a_refaire as Array) + (book.sans_modele as Array)
	var figures: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/deux_d/figures.json")).figures
	for id: String in figures:
		assert_true(id in known, "%s : planche jamais comparée à son modèle" % id)
	for id: String in known:
		assert_true(figures.has(id), "%s : inscrit sans planche" % id)
		assert_false(id in book.conforme and id in book.a_refaire, "%s : deux verdicts" % id)


func test_the_adult_hero_matches_his_model() -> void:
	assert_true("kame_adulte" in _identity().conforme, "Kamé adulte doit être lui-même")


func test_figures_without_model_really_have_none() -> void:
	for id: String in _identity().sans_modele:
		assert_false(DirAccess.dir_exists_absolute("res://assets/personnages/" + id),
			"%s : un modèle 3D existe, la planche doit lui être comparée" % id)


func test_conduit_pilot_is_declared_without_a_3d_model() -> void:
	assert_true("porte_conduit" in _identity().sans_modele)
	assert_false("porte_conduit" in _identity().conforme,
		"le pilote peint ne prétend pas avoir été comparé à un modèle inexistant")
