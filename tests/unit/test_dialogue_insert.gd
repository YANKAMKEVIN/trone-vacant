extends GutTest
## Plan d'insert sur objet ([DialogueInsert], [DialogueCut.INSERT]) : logique pure.

var settings: Dictionary
var props: Array = [
	{"id": "coffre", "position": [1.0, 0.0, -2.0], "height": 0.8},
	{"id": "trone", "position": [0.0, 0.75, -11.2], "height": 3.8},
]


func before_all() -> void:
	settings = DataFile.load_dict("res://data/recit/mise_en_scene.json")


func test_focus_finds_the_prop_centre_and_ignores_unknown_ones() -> void:
	var found := DialogueInsert.focus(props, "coffre")
	assert_almost_eq(found.centre as Vector3, Vector3(1.0, 0.4, -2.0), Vector3.ONE * 0.001)
	assert_eq(float(found.hauteur), 0.8)
	assert_true(DialogueInsert.focus(props, "absent").is_empty(), "objet inconnu : vide")
	assert_true(DialogueInsert.focus([], "coffre").is_empty())


func test_camera_sits_on_the_speaker_side_looking_at_the_object() -> void:
	var spec: Dictionary = settings.plans.insert
	var found := DialogueInsert.focus(props, "coffre")
	var from := Vector3(1.0, 1.5, 2.0)  # celui qui parle est au sud du coffre (+z)
	var pose := DialogueInsert.pose(found.centre, float(found.hauteur), from, spec)
	assert_eq(pose.vise as Vector3, found.centre, "elle vise le centre de l'objet")
	assert_gt((pose.oeil as Vector3).z, (found.centre as Vector3).z, "du côté de celui qui parle")
	assert_almost_eq(float(pose.fov), float(spec.fov_deg), 0.001)
	var flat := Vector2(pose.oeil.x - found.centre.x, pose.oeil.z - found.centre.z).length()
	assert_almost_eq(flat, float(spec.distance_min), 0.001, "petit objet : distance minimale")


func test_bigger_objects_are_filmed_from_farther() -> void:
	var spec: Dictionary = settings.plans.insert
	var small := DialogueInsert.focus(props, "coffre")
	var big := DialogueInsert.focus(props, "trone")
	var from := Vector3(0.0, 1.5, 0.0)
	var a := DialogueInsert.pose(small.centre, float(small.hauteur), from, spec)
	var b := DialogueInsert.pose(big.centre, float(big.hauteur), from, spec)
	assert_gt((b.oeil as Vector3).distance_to(big.centre), (a.oeil as Vector3).distance_to(small.centre))


func test_degenerate_axis_does_not_break() -> void:
	var pose := DialogueInsert.pose(Vector3.ZERO, 1.0, Vector3.ZERO, settings.plans.insert)
	assert_true((pose.oeil as Vector3).is_finite())


func test_insert_is_forced_by_the_line_and_cuts_in_and_out() -> void:
	var cut := DialogueCut.new(settings)
	cut.next_line("alma", "neutre", true)
	var move := cut.next_line("alma", "neutre", true, DialogueCut.INSERT)
	assert_eq(str(move.plan), "insert", "la réplique impose l'insert, même seule la voix parle")
	assert_true(bool(move.coupe), "on entre dans l'insert par une coupe")
	var back := cut.next_line("alma", "neutre", true)
	assert_true(bool(back.coupe), "et on en sort par une coupe, sans glissé")
	var alone := DialogueCut.new(settings)
	assert_eq(str(alone.next_line("alma", "neutre", false, DialogueCut.INSERT).plan), "insert")


func test_a_scene_line_needs_an_object_for_an_insert() -> void:
	var bad := StoryScene.from_data({"id": "essai", "etapes": [
		{"dit": "alma", "texte": "Voilà.", "plan": "insert"}]}).validate({"alma": {}})
	assert_eq(bad.size(), 1, str(bad))
	assert_true("insert sans" in bad[0])
	var good := StoryScene.from_data({"id": "essai", "etapes": [
		{"dit": "alma", "texte": "Voilà.", "plan": "insert", "objet": "coffre"}]}).validate({"alma": {}})
	assert_eq(good.size(), 0, str(good))


func test_every_insert_in_the_story_targets_a_prop_of_its_place() -> void:
	var found := 0
	for path: String in DirAccess.get_files_at("res://data/recit/scenes"):
		var scene: Dictionary = DataFile.load_dict("res://data/recit/scenes/" + path)
		var lieu := str(scene.get("lieu", ""))
		var place: Dictionary = DataFile.load_dict("res://data/lieux/%s.json" % lieu) if lieu != "" else {}
		for step: Variant in scene.get("etapes", []):
			if step is Dictionary and str((step as Dictionary).get("plan", "")) == DialogueCut.INSERT:
				found += 1
				if (step as Dictionary).has("cadrage"):  # plan fixe écrit, sans objet
					assert_false(DialogueInsert.fixed(step.cadrage, {}).is_empty(), "%s : cadrage" % path)
					continue
				var focus := DialogueInsert.focus(place.get("props", []), str(step.get("objet", "")))
				assert_false(focus.is_empty(), "%s : objet « %s » absent de %s" % [path, step.get("objet", ""), lieu])
	assert_gt(found, 0, "le récit contient des plans d'insert")
