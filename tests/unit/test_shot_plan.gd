extends GutTest
## Plans de caméra du voyage (voie C, lot C3) : quel plan jouer, et la pose de la caméra.

const OUTDOOR: Array[String] = ["sentier_brumes", "ecole_monts", "cour_armes", "cercle_rois", "foret_brumes"]


func _place(id: String) -> Dictionary:
	return RoomLayout.load_place(id).data


func test_arrival_plays_once_per_place() -> void:
	var sentier := _place("sentier_brumes")
	var shot := ShotPlan.arrival(sentier, {})
	assert_false(shot.is_empty(), "première venue au Sentier : un plan")
	assert_gt(float(shot.duree), 1.0)
	var seen := {ShotPlan.seen_flag("sentier_brumes"): true}
	assert_true(ShotPlan.arrival(sentier, seen).is_empty(), "déjà vu : pas de plan")
	assert_true(ShotPlan.arrival(_place("refuge_maitres"), {}).is_empty(), "intérieur : pas de plan")


func test_every_outdoor_place_of_chapter_one_has_an_arrival() -> void:
	for id in OUTDOOR:
		var shot := ShotPlan.arrival(_place(id), {})
		assert_false(shot.is_empty(), "%s : plan d'arrivée" % id)
		assert_gt((shot.depuis as Vector3).y, 3.0, "%s : le plan part d'en haut" % id)


func test_thresholds_point_to_real_places() -> void:
	for id in OUTDOOR:
		var seuils: Dictionary = (_place(id).get("plans", {}) as Dictionary).get("seuils", {})
		for dest: String in seuils:
			assert_true(FileAccess.file_exists("res://data/lieux/%s.json" % dest), "%s → %s existe" % [id, dest])
			assert_false(ShotPlan.threshold(_place(id), dest).is_empty())
	assert_true(ShotPlan.threshold(_place("sentier_brumes"), "nulle_part").is_empty(), "sans plan : rien")


func test_defaults_and_minimum_duration() -> void:
	var place := {"id": "x", "plans": {"arrivee": {"depuis": [1, 2, 3], "vise": [0, 0, 0]},
		"seuils": {"y": {"duree": 0.0}}}}
	assert_eq(float(ShotPlan.arrival(place, {}).duree), ShotPlan.DEFAULT_ARRIVAL)
	assert_eq(ShotPlan.arrival(place, {}).depuis, Vector3(1, 2, 3))
	assert_eq(float(ShotPlan.threshold(place, "y").duree), 0.1, "jamais de durée nulle")


func test_pose_eases_from_start_to_end() -> void:
	var a := Vector3(0, 10, 0)
	var b := Vector3(10, 0, 0)
	assert_eq(ShotPlan.pose(a, Vector3.ZERO, b, Vector3.ONE, 0.0).oeil, a)
	assert_eq(ShotPlan.pose(a, Vector3.ZERO, b, Vector3.ONE, 1.0).oeil, b)
	assert_eq(ShotPlan.pose(a, Vector3.ZERO, b, Vector3.ONE, 2.0).vise, Vector3.ONE, "au-delà de la fin : la fin")
	var early: Vector3 = ShotPlan.pose(a, Vector3.ZERO, b, Vector3.ONE, 0.1).oeil
	assert_lt(early.x, 1.0, "départ adouci")
