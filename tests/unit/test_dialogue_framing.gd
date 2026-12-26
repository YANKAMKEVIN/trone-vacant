extends GutTest
## Règles de cadrage ajoutées après la revue des chapitres 1 et 2 : menton au-dessus du panneau,
## réponse adressée au dernier qui a parlé, plan écrit qui suit le héros.


func test_a_close_up_bounds_the_bowed_head() -> void:
	var sad := DialogueCut.posture_for("tristesse", "gros_plan")
	var cap := float(DialogueCut.shared().plans.gros_plan.penche_max_deg)
	var total := float(sad.buste.penche) + float(sad.cou.penche) + float(sad.tete.penche)
	assert_almost_eq(total, cap, 0.01, "le menton reste au-dessus du panneau")
	assert_eq(DialogueCut.posture_for("tristesse", "rapproche"), DialogueCut.posture_of("tristesse"),
		"les autres plans gardent la posture entière")
	assert_eq(float(DialogueCut.posture_of("tristesse").tete.penche), 10.0, "les données sont intactes")


func test_the_answer_goes_to_whoever_spoke_last() -> void:
	var partners := DialoguePartners.new()
	partners.remember("tidiane", "kame")
	partners.remember("sekou", "kame")
	var yes := func(_id: String) -> bool: return true
	var at := func(_id: String) -> Vector3: return Vector3.ZERO
	assert_eq(partners.find("kame", "kame", [], yes, at, 8.0), "sekou")
	partners.remember("tidiane", "kame")
	assert_eq(partners.find("kame", "kame", [], yes, at, 8.0), "tidiane")


func test_a_written_shot_can_follow_the_hero() -> void:
	var framing := {"depuis_heros": true, "oeil": [1, 2, 3], "vise": [0, 1, 0]}
	var pose := DialogueInsert.fixed(framing, {}, Vector3(10, 6, -20))
	assert_eq(pose.oeil as Vector3, Vector3(11, 8, -17), "un déclencheur à rayon ne décale pas le plan")
	assert_eq(pose.vise as Vector3, Vector3(10, 7, -20))
