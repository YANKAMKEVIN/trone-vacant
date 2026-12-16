extends GutTest
## Lumière latérale des plans serrés de dialogue ([DialogueKey]) : logique pure.

var data: Dictionary


func before_all() -> void:
	data = (DataFile.load_dict("res://data/recit/mise_en_scene.json") as Dictionary).lumiere


func test_only_tight_shots_on_listed_tiers_are_lit() -> void:
	assert_true(DialogueKey.applies("gros_plan", "haut", data))
	assert_true(DialogueKey.applies("rapproche", "moyen", data))
	assert_false(DialogueKey.applies("large", "haut", data), "un plan large n'est pas éclairé")
	assert_false(DialogueKey.applies("epaule", "haut", data))
	assert_false(DialogueKey.applies("gros_plan", "bas", data), "niveau bas : pas de lumière")
	assert_false(DialogueKey.applies("gros_plan", "haut", {}), "sans données : rien")


func test_close_up_is_lit_harder_than_medium() -> void:
	assert_gt(DialogueKey.energy("gros_plan", data), DialogueKey.energy("rapproche", data))
	assert_eq(DialogueKey.energy("large", data), 0.0)


func test_light_sits_to_the_side_of_the_camera_axis_above_the_face() -> void:
	var face := Vector3(2, 1.5, -3)
	var eye := Vector3(2, 1.5, -2)  # la caméra est à +z du visage
	for side: float in [1.0, -1.0]:
		var pos := DialogueKey.position(face, eye, side, data)
		var rel := pos - face
		assert_almost_eq(Vector2(rel.x, rel.z).length(), float(data.distance), 0.001)
		assert_almost_eq(rel.y, float(data.hauteur), 0.001, "un peu au-dessus du visage")
		var cos_a := Vector3(rel.x, 0, rel.z).normalized().dot(Vector3(0, 0, 1))
		assert_almost_eq(rad_to_deg(acos(cos_a)), float(data.angle_deg), 0.01,
			"écartée de l'axe caméra-visage de l'angle réglé")
	var a := DialogueKey.position(face, eye, 1.0, data)
	var b := DialogueKey.position(face, eye, -1.0, data)
	assert_lt(a.x * b.x - face.x * face.x, 0.0001)
	assert_ne(signf(a.x - face.x), signf(b.x - face.x), "le côté suit le champ-contrechamp")


func test_degenerate_axis_does_not_break() -> void:
	var pos := DialogueKey.position(Vector3.ZERO, Vector3.ZERO, 1.0, data)
	assert_true(pos.is_finite())
