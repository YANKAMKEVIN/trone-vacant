extends GutTest
## Les répliques de la Gorge qui retombaient sur la caméra automatique
## (gros plans sur Ndèye et Tano) ont désormais un cadre de groupe déclaré.

const LINES := {
	"Ndèye ! Ndèye": ["appel", ["gorge_dernier_chien"]],
	"Sika… Qu'est-ce": ["mains", ["gorge_premier_soin"]],
	"(Ndèye la trouve": ["retrouvee", ["gorge_ndeye_retrouve"]],
	"Ils reviennent": ["meute", ["gorge_sika_revient", "gorge_ndeye_retrouve"]],
}

func _json(path: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(path))

func test_each_line_has_a_declared_group_frame() -> void:
	var steps: Array = _json("res://data/recit/scenes/ch3_04_soin.json").etapes
	var takes: Dictionary = _json("res://data/recit/interpretation_3d.json").scenes
	for start: String in LINES:
		var key: String = LINES[start][0]
		var found := false
		for step: Dictionary in steps:
			if not str(step.get("texte", "")).begins_with(start): continue
			found = true
			assert_eq(str(step.get("plan", "")), "insert", start)
			assert_eq(str(step.get("objet", "")), key, start)
		assert_true(found, start)
		for take: String in LINES[start][1]:
			var insert: Dictionary = takes[take].get("inserts", {}).get(key, {})
			assert_false(insert.is_empty(), "%s : cadre %s" % [take, key])
			var eye := Vector3(insert.de[0], insert.de[1], insert.de[2])
			var aim := Vector3(insert.point[0], insert.point[1], insert.point[2])
			assert_gt(eye.distance_to(aim), 2.2, "%s : pas plus serré que la taille" % take)
			assert_gte(float(insert.champ), 36.0, "%s : champ" % take)
