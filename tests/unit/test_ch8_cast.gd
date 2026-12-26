extends GutTest
## Chapitre 8 : au sommet, Zoa et Bakary ont un corps dans les deux branches ; Kassoum fait
## face à l'entrée de son camp ; aucune grande feuille ne couvre l'arrivée à Ekok.

func _json(path: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(path))

func _actor(id: String) -> Dictionary:
	for member: Dictionary in _json("res://data/recit/declencheurs/foret_region.json").acteurs:
		if str(member.get("id", "")) == id: return member
	return {}

func _faces(member: Dictionary, target: Vector2) -> float:
	var yaw := deg_to_rad(float(member.orientation_deg))
	return Vector2(-sin(yaw), -cos(yaw)).dot((target - Vector2(member.position[0], member.position[1])).normalized())

func test_zoa_and_bakary_stand_at_the_summit_in_both_branches() -> void:
	var spots := {"bois": Vector2(-50.5, -109.6), "clairiere": Vector2(52.0, -110.6)}
	var choice := {"bois": "ch8.choix=bois", "clairiere": "ch8.choix=paix"}
	for branch: String in spots:
		var zoa := _actor(branch + "_zoa")
		var bakary := _actor(branch + "_bakary")
		assert_eq(str(zoa.get("corps", "")), "capitaine_essomba", branch)
		assert_string_contains(str(zoa.si), choice[branch])
		assert_gt(_faces(zoa, spots[branch]), .9, "Zoa fait face à qui arrive")
		assert_between(Vector2(zoa.position[0], zoa.position[1]).distance_to(spots[branch]), 4.0, 8.0)
		assert_string_contains(str(bakary.si), "acte.foret_racines.zoa_vaincu", "Bakary n'entre qu'après le combat")
		assert_gt(_faces(bakary, spots[branch]), .8)
	assert_false(_actor("clairiere_kassoum").is_empty(), "Kassoum parle dans la clairière : il y est")

func test_kassoum_faces_the_camp_entrance() -> void:
	assert_gt(_faces(_actor("kassoum"), Vector2(108.0, -22.0)), .95)

func test_no_tall_leaf_stands_where_the_village_scene_opens() -> void:
	var at := Vector2(0.0, 38.0)
	for sow: Dictionary in _json("res://data/lieux/foret_region.json").get("semis_region", []):
		if not str(sow.get("piece", "")) in ["taro", "jeune_arbre"]: continue
		for point: Array in sow.points:
			assert_gt(Vector2(point[0], point[1]).distance_to(at), 4.4, str(sow.piece))
