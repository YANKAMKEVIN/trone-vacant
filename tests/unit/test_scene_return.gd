extends GutTest
## Marque de fin de scène : la caméra d'exploration repart vers un point choisi.

const TAKES := "res://data/recit/interpretation_3d.json"


func test_a_marked_scene_turns_the_camera_toward_its_point() -> void:
	var marks := {"scene": {"vers": [10.0, 0.0]}}
	var yaw := SceneReturn.yaw_for("scene", Vector2.ZERO, marks)
	assert_almost_eq(yaw, PlayerMotor.facing_yaw(Vector2(10, 0)), 0.001)


func test_an_unmarked_scene_keeps_the_camera() -> void:
	assert_eq(SceneReturn.yaw_for("autre", Vector2.ZERO, {"scene": {"vers": [10.0, 0.0]}}), INF)
	assert_eq(SceneReturn.yaw_for("scene", Vector2(10, 0), {"scene": {"vers": [10.0, 0.0]}}), INF, "point sous les pieds : pas de direction")


func test_the_camp_returns_toward_the_camp_lantern() -> void:
	var marks: Dictionary = DataFile.load_dict(TAKES).retours
	var yaw := SceneReturn.yaw_for("ch8_05_camp", Vector2(108, -20), marks)
	assert_ne(yaw, INF, "le retour au camp est marqué")
