extends GutTest
## Un visage cadré sous le panneau de dialogue est signalé (défaut revenu aux chapitres 11 et 14).


func _pose(aim_y: float) -> Dictionary:
	return {"oeil": Vector3(0, 1.6, 2.4), "vise": Vector3(0, aim_y, 0), "fov": 30.0}


func test_a_face_aimed_at_eye_level_sits_under_the_panel_line_only_when_too_low() -> void:
	var face := Vector3(0, 1.6, 0)
	assert_eq(0.0, DialogueLens.panel_drop(_pose(1.45), face), "visée sous les yeux : le visage monte dans le cadre")
	var drop := DialogueLens.panel_drop(_pose(1.95), face)
	assert_gt(drop, 0.2, "visée trop haute : le menton passe sous le panneau")
	assert_eq(0.0, DialogueLens.panel_drop(_pose(1.95 - drop), face), "la correction annoncée suffit")


func test_a_face_out_of_frame_or_far_away_is_not_a_face_shot() -> void:
	assert_eq(0.0, DialogueLens.panel_drop(_pose(1.45), Vector3(3, 1.6, 0)), "hors cadre sur le côté")
	assert_eq(0.0, DialogueLens.panel_drop(_pose(3.4), Vector3(0, 1.6, 0)), "hors cadre par le bas")
	assert_eq(0.0, DialogueLens.panel_drop({"oeil": Vector3(0, 1.6, 9), "vise": Vector3(0, 2.3, 0), "fov": 30.0}, Vector3(0, 1.6, 0)), "plan large")
