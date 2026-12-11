extends GutTest
## Le récit du chapitre 4 (dossier 02) : Sika jamais appelée « Alma » ; les étapes s'enchaînent
## (chaque `ch4.etape` attendue par un déclencheur est posée par une scène) ; les deux choix
## silencieux posent leurs traces ; les parts de déclencheurs et d'ennemis par chapitre.

const SCENES_DIR: String = "res://data/recit/scenes/"


func _ch4_scenes() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for file in DirAccess.get_files_at(SCENES_DIR):
		if file.begins_with("ch4_") and file.ends_with(".json"):
			out.append(DataFile.load_dict(SCENES_DIR + file))
	return out


func _steps(scene_id: String) -> Array:
	return DataFile.load_dict(SCENES_DIR + scene_id + ".json").get("etapes", [])


## Valeurs de `ch4.etape` posées par les scènes (le chapitre 3 pose la première).
func _stages_set() -> Dictionary:
	var out := {}
	var scenes := _ch4_scenes()
	scenes.append(DataFile.load_dict(SCENES_DIR + "ch3_07_mensonge.json"))
	for scene in scenes:
		for step: Dictionary in scene.get("etapes", []):
			var pose: Dictionary = step.get("pose", {})
			if pose.has("ch4.etape"):
				out[str(pose["ch4.etape"])] = true
	return out


func test_sika_is_never_called_alma() -> void:
	var scenes := _ch4_scenes()
	assert_gt(scenes.size(), 20)
	for scene in scenes:
		assert_false(JSON.stringify(scene.get("etapes", [])).contains("Alma"), str(scene.get("id")))


func test_every_awaited_stage_is_set_by_a_scene() -> void:
	var stages := _stages_set()
	var places := ["gorge_echos", "bassin_source", "kossa", "digue_kossa", "portes_veilleuses",
		"chambre_aya", "chemin_pelerins", "cour_novices"]
	var seen := 0
	for place in places:
		for trigger in StoryCatalog.triggers(place):
			var cond := str(trigger.get("si", ""))
			for part in cond.split("&"):
				part = part.strip_edges()
				for option in part.split("|"):
					if option.strip_edges().begins_with("ch4.etape="):
						seen += 1
						assert_true(stages.has(option.strip_edges().get_slice("=", 1)),
							"%s, %s : %s n'est posé par aucune scène" % [place, trigger.id, option])
	assert_gt(seen, 15)
	assert_true(stages.has("fin"))


func test_chapter_three_leads_into_chapter_four() -> void:
	var steps := _steps("ch3_07_mensonge")
	assert_eq(str(steps[-1].get("lieu", "")), "gorge_echos")
	var arrival := StoryCatalog.triggers("gorge_echos").filter(func(t: Dictionary) -> bool:
		return t.get("arrivee", false) and str(t.get("si", "")) == "ch4.etape=retour")
	assert_eq(arrival.size(), 1)
	assert_almost_eq(Vector2(steps[-1].position[0], steps[-1].position[1]),
		Vector2(arrival[0].position[0], arrival[0].position[1]), Vector2(0.5, 0.5))


func test_the_chest_choice_records_curiosity_or_respect() -> void:
	var traces := {}
	for id in ["ch4_06_porte_aya", "ch4_06_coffre", "ch4_06_sortie"]:
		for step: Dictionary in _steps(id):
			for key: String in (step.get("pose", {}) as Dictionary):
				if key.begins_with("trace."):
					traces[key] = true
	assert_eq(traces.keys(), ["trace.respect", "trace.curiosite"])


func test_ewane_is_spared_or_handed_over() -> void:
	var steps := _steps("ch4_07_ewane")
	var choice: Array = steps.filter(func(s: Dictionary) -> bool: return s.has("choix"))[0]["choix"]
	assert_eq(choice.size(), 2)
	var traces := []
	for step: Dictionary in steps:
		for key: String in (step.get("pose", {}) as Dictionary):
			if key.begins_with("trace."):
				traces.append(key)
	assert_eq(traces, ["trace.misericorde", "trace.durete"])
	var fights := steps.filter(func(s: Dictionary) -> bool: return s.get("evenement", "") == "combat")
	assert_eq(fights[0]["groupe"], "ewane")


func test_the_departure_closes_part_one() -> void:
	var poses := {}
	for step: Dictionary in _steps("ch4_08_depart"):
		poses.merge(step.get("pose", {}))
	assert_true(poses.get("ndeye.compagne", false))
	assert_true(poses.get("chapitre4.fini", false))
	var chapters: Array = DataFile.load_dict("res://data/recit/chapitres.json")["chapitres"]
	assert_has(chapters.map(func(c: Dictionary) -> String: return c["id"]), "chapitre4")
	var chronicles := DataFile.load_dict("res://data/chroniques/chroniques.json")
	assert_gt((chronicles["recit"]["chapitre4"] as Array).size(), 8)


## Bug : « digue_kossa.json » commence par « digue_kossa. » ; il était lu deux fois, et chaque
## poste de varans se battait deux fois.
func test_chapter_parts_add_to_the_place_files_once() -> void:
	assert_eq(EncounterField.files("digue_kossa"), ["res://data/battle/placements/digue_kossa.json"])
	assert_eq(EncounterField.files("gorge_echos"), ["res://data/battle/placements/gorge_echos.json",
		"res://data/battle/placements/gorge_echos.ch4.json"])
	assert_eq(EncounterField.files("chemin_pelerins"), ["res://data/battle/placements/chemin_pelerins.json",
		"res://data/battle/placements/chemin_pelerins.ch4.json"])
	assert_eq(StoryCatalog.trigger_files("kossa"), ["kossa.json"])
	assert_eq(StoryCatalog.trigger_files("gorge_echos"), ["gorge_echos.json", "gorge_echos.ch4.json"])
	var ids := StoryCatalog.triggers("gorge_echos").map(func(t: Dictionary) -> String: return t.id)
	assert_has(ids, "sortie", "les déclencheurs du chapitre 3 restent")
	assert_has(ids, "sommet", "ceux du chapitre 4 s'y ajoutent")
	assert_eq(StoryCatalog.place_of_file("cour_novices.ch4.json"), "cour_novices")
