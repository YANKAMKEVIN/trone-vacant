extends GutTest
## Rempart de Kossa : le texte dit l'enfant « couché sur la natte ». Elle l'est dans chaque prise,
## et l'arrêt de Sika devant elle dure assez pour se lire.

const TAKES := ["kossa_rempart_tribut", "kossa_rempart_menace", "kossa_rempart_devant", "kossa_rempart_tient", "kossa_rempart_fuite"]


func _scenes() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://data/recit/interpretation_3d.json")).scenes

func test_the_child_lies_on_a_mat_in_every_take() -> void:
	var scenes := _scenes()
	for key: String in TAKES:
		var take: Dictionary = scenes[key]
		var child: Array = take.acteurs.villageois
		for frame: Dictionary in child:
			assert_eq(str(frame.pose), "couchee", key)
		var pose: Dictionary = take.poses.couchee
		assert_true(pose.has("_sol"), key + " : posée au sol, pas debout")
		assert_lt(float(pose.Hips[0]), -80.0, key + " : sur le dos")
		var mat: Dictionary = take.objets.natte[0]
		assert_true(ResourceLoader.exists(str(mat.modele)), "la natte est une ressource existante")
		var at := Vector2(mat.point[0], mat.point[2])
		assert_lt(at.distance_to(Vector2(child[0].position[0], child[0].position[1])), 0.8, key + " : la natte est sous elle")

func test_only_one_villager_can_answer_at_the_rampart() -> void:
	var cast: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/recit/declencheurs/source_region.json")).acteurs
	var seen := 0
	for actor: Dictionary in cast:
		if str(actor.personnage) == "villageois" and str(actor.get("si", "")) == "ch4.etape=rempart": seen += 1
	assert_eq(seen, 1, "la prise couche l'enfant, pas un autre villageois")

func test_sika_runs_in_brakes_and_holds_before_the_cut() -> void:
	var take: Dictionary = _scenes().kossa_rempart_devant
	assert_eq(str(take.allures.sika), "run")
	var arrive := -1.0
	var guard := -1.0
	for frame: Dictionary in take.heros.sika:
		if str(frame.pose) == "freine" and arrive < 0.0: arrive = float(frame.temps)
		if str(frame.pose) == "rempart" and guard < 0.0: guard = float(frame.temps)
	assert_gt(arrive, 0.0, "elle freine")
	assert_gt(guard - arrive, 0.6, "le freinage se voit")
	assert_gt(float(take.plans[0].duree) - guard, 0.6, "et la garde tient avant la coupe")
