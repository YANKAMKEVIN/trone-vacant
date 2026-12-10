extends GutTest
## Récit du chapitre 1 (dossier 01), sans écran : chaque système s'ouvre à son étape, après le
## combat qui le motive ; l'Allégeance de Tidiane reste silencieuse et dans sa fourchette ; les
## étapes « ajoute » et les conditions « | ».

const SCENES: String = "res://data/recit/scenes/"


func _steps(id: String) -> Array[Dictionary]:
	return StoryCatalog.shared().scene(id).steps


## Index de la première étape de [param id] qui pose [param flag] ; -1 sinon.
func _pose_index(id: String, flag: String) -> int:
	var steps := _steps(id)
	for i in steps.size():
		if steps[i].has("pose") and (steps[i]["pose"] as Dictionary).has(flag):
			return i
	return -1


func _combat_index(id: String, group: String) -> int:
	var steps := _steps(id)
	for i in steps.size():
		if str(steps[i].get("evenement", "")) == "combat" and str(steps[i].get("groupe", "")) == group:
			return i
	return -1


func test_each_system_opens_in_its_scene() -> void:
	assert_gt(_pose_index("ch1_03_lance", "deblocage.lance"), -1, "la lance au foyer")
	assert_gt(_pose_index("ch1_04_depart", "deblocage.assaut"), -1, "Assaut dans la colère")
	var defend := _pose_index("ch1_03_cour", "deblocage.defendre")
	var bag := _pose_index("ch1_03_cour", "deblocage.objets")
	assert_gt(defend, _combat_index("ch1_03_cour", "tidiane_1"), "DÉFENDRE après le premier duel perdu")
	assert_gt(bag, _combat_index("ch1_03_cour", "tidiane_1"))
	assert_lt(defend, _combat_index("ch1_03_cour", "tidiane_2"), "et avant le second")


func test_no_later_system_opens_in_chapter_one() -> void:
	for id in StoryCatalog.scene_ids():
		if not id.begins_with("ch1_"):
			continue
		for key in ["sabre", "masse", "feu", "foudre", "commandement", "changer"]:
			assert_eq(_pose_index(id, "deblocage." + key), -1, "%s n'ouvre pas %s" % [id, key])


func test_tidiane_silent_allegiance_stays_between_ten_and_twenty_two() -> void:
	var start := 0
	var gains := 0
	for id in StoryCatalog.scene_ids():
		if not id.begins_with("ch1_"):
			continue
		for step in _steps(id):
			if step.has("pose") and (step["pose"] as Dictionary).has("allegeance.tidiane"):
				start = int(step["pose"]["allegeance.tidiane"])
			if step.has("ajoute"):
				gains += int((step["ajoute"] as Dictionary).get("allegeance.tidiane", 0))
	assert_eq(start, 10, "+10 au départ (dossier 01, section 6)")
	assert_between(start + gains, 10, 22, "au plus +22 avant la Passe")


func test_allegiance_is_never_shown() -> void:
	for id in StoryCatalog.scene_ids():
		if not id.begins_with("ch1_"):
			continue
		for step in _steps(id):
			for key in ["dit", "notification", "objectif"]:
				assert_false(str(step.get(key, "")).to_lower().contains("allégeance"), id)


func test_add_step_counts_from_zero_and_accumulates() -> void:
	var scene := StoryScene.from_data({"id": "essai_ajoute", "etapes": [
		{"ajoute": {"allegeance.tidiane": 5}}, {"ajoute": {"allegeance.tidiane": 3}}, {"fin": true}]})
	var flags := {}
	StoryRunner.new(scene, flags).start()
	assert_eq(flags["allegeance.tidiane"], 8)
	assert_true(StoryScene.holds("allegeance.tidiane=8", flags))
	assert_eq(StoryScene.from_data({"id": "x", "etapes": [{"ajoute": {"a": "beaucoup"}}]}).validate({}).size(), 1)


func test_either_condition() -> void:
	var flags := {"ch1.etape": "desobeir"}
	assert_true(StoryScene.holds("ch1.etape=berger | ch1.etape=desobeir", flags))
	assert_false(StoryScene.holds("ch1.etape=berger | ch1.etape=aveu", flags))
	assert_true(StoryScene.holds("ch1.etape=aveu | ch1.etape=desobeir & !x", flags), "& lie plus fort")


func test_the_prologue_leads_to_the_mountains() -> void:
	var steps := _steps("prologue_09")
	var last := steps[steps.size() - 1]
	assert_eq(str(last.get("lieu", "")), "sentier_brumes")
	assert_eq(str(last.get("moment", "")), "nuit")
	assert_gt(_pose_index("prologue_09", "ch1.etape"), _pose_index("prologue_09", "prologue.fini"))


func test_secrets_are_flags_of_the_story() -> void:
	var secrets: Dictionary = DataFile.load_dict("res://data/recit/secrets.json").get("secrets", {})
	assert_has(secrets, "roi_01")
	assert_gt(_pose_index("ch1_05_secret", "secret.roi_01"), -1)
