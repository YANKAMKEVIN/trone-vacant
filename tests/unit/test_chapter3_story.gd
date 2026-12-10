extends GutTest
## Le récit du chapitre 3 (dossier 02) : Sika partout, jamais « Alma » ; chaque fragment de mémoire
## ouvre sa voie ; l'allégeance de Ndèye reste dans sa fourchette ; les choix de l'autel mènent
## chacun à son combat ; le saut de sept ans monte Sika au niveau 7 ; Chroniques et chapitres.

const SCENES_DIR: String = "res://data/recit/scenes/"


func _ch3_scenes() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for file in DirAccess.get_files_at(SCENES_DIR):
		if file.begins_with("ch3_") and file.ends_with(".json"):
			out.append(DataFile.load_dict(SCENES_DIR + file))
	return out


func _steps(scene_id: String) -> Array:
	return DataFile.load_dict(SCENES_DIR + scene_id + ".json").get("etapes", [])


func test_sika_is_never_called_alma() -> void:
	var scenes := _ch3_scenes()
	assert_gt(scenes.size(), 10)
	for scene in scenes:
		var text := JSON.stringify(scene.get("etapes", []))
		assert_false(text.contains("Alma"), "%s nomme Alma" % scene.get("id"))
		for step: Dictionary in scene.get("etapes", []):
			assert_ne(str(step.get("dit", "")), "alma", "%s : Alma parle" % scene.get("id"))


func test_each_fragment_opens_its_voie() -> void:
	var expected := {"ch3_04_soin": [1, "soin"], "ch3_06_autel": [2, "vision"]}
	for scene_id: String in expected:
		var steps := _steps(scene_id)
		var dream := steps.filter(func(s: Dictionary) -> bool: return s.get("evenement", "") == "reve")
		assert_eq(dream.size(), 1, scene_id)
		assert_eq(int(dream[0]["fragment"]), expected[scene_id][0])
		assert_gt((dream[0]["lignes"] as Array).size(), 0)
		var opens := steps.filter(func(s: Dictionary) -> bool:
			return (s.get("pose", {}) as Dictionary).has("deblocage.voie." + str(expected[scene_id][1])))
		assert_eq(opens.size(), 1, "%s ouvre %s" % [scene_id, expected[scene_id][1]])


func test_ndeye_allegiance_stays_in_range() -> void:
	var start := 0
	var gains := 0
	for scene in _ch3_scenes():
		for step: Dictionary in scene.get("etapes", []):
			start += int((step.get("pose", {}) as Dictionary).get("allegeance.ndeye", 0))
			gains += int((step.get("ajoute", {}) as Dictionary).get("allegeance.ndeye", 0))
	assert_eq(start, 10, "Ndèye part de 10 (dossier 02)")
	assert_between(start + gains, 10, 20)


func test_the_altar_choice_leads_to_both_fights() -> void:
	var groups := []
	for step: Dictionary in _steps("ch3_06_autel"):
		if step.get("evenement", "") == "combat":
			groups.append(step["groupe"])
	assert_eq(groups, ["owona_montree", "owona"])
	for id in groups:
		assert_true(BattleCatalog.shared().encounters.has("ch3_" + id))


func test_the_seven_years_raise_sika_to_level_seven() -> void:
	var raise := _steps("ch3_07_mensonge").filter(func(s: Dictionary) -> bool:
		return s.get("evenement", "") == "niveau")
	assert_eq(int(raise[0]["niveau"]), 7)
	var party := HeroSwitch.start_party("sika")
	var progress := PartyProgress.new()
	progress.raise_to(party, 7)
	assert_eq(progress.level(party, "sika"), 7)
	progress.raise_to(party, 5)
	assert_eq(progress.level(party, "sika"), 7, "une ellipse ne fait jamais redescendre")


func test_chapter_three_is_listed_and_chronicled() -> void:
	var chapters: Array = DataFile.load_dict("res://data/recit/chapitres.json")["chapitres"]
	var ids := chapters.map(func(c: Dictionary) -> String: return c["id"])
	assert_has(ids, "chapitre3")
	var chronicles := DataFile.load_dict("res://data/chroniques/chroniques.json")
	var paragraphs: Array = chronicles["recit"]["chapitre3"]
	assert_gt(paragraphs.size(), 8)
	for p: Dictionary in paragraphs:
		assert_false(str(p["texte"]).contains("Alma"))
	var faces := (chronicles["visages"] as Array).map(func(v: Dictionary) -> String: return v["id"])
	for who in ["ndeye", "mere_aya", "ahou", "tano", "nene", "owona"]:
		assert_has(faces, who)


func test_the_end_of_chapter_two_wakes_sika_at_the_source() -> void:
	var steps := _steps("ch2_fin")
	var last: Dictionary = steps.back()
	assert_eq(last.get("lieu"), "cour_novices")
	assert_eq(last.get("position"), [-7.0, 0.0])
	var poses := {}
	for step: Dictionary in steps:
		poses.merge(step.get("pose", {}), true)
	assert_eq(poses.get("heros"), "sika")
	assert_eq(poses.get("ch3.etape"), "reve")
	assert_true(poses.get("chapitre2.fini", false))
