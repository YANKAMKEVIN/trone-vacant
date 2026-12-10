extends GutTest
## Les données du récit sont valides : chaque scène, chaque locuteur, chaque déclencheur.


func test_every_scene_and_trigger_is_valid() -> void:
	var errors := StoryCatalog.shared().validate_all()
	assert_eq(errors, [], "\n".join(errors))


func test_there_are_scenes() -> void:
	assert_gt(StoryCatalog.scene_ids().size(), 0)


func test_trial_scene_runs_to_its_end_with_both_choices() -> void:
	for option in 2:
		var flags := {}
		var runner := StoryRunner.new(StoryCatalog.shared().scene("essai_cache_cache"), flags)
		var step := runner.start()
		var guard := 0
		while not runner.finished and guard < 100:
			guard += 1
			step = runner.choose(option) if runner.current_kind() == "choix" else runner.advance()
		assert_true(runner.finished)
		assert_eq(flags["essai.main"], ["nale", "alma"][option])


func test_display_names() -> void:
	assert_eq(StoryCatalog.shared().display_name("mere_aya"), "Mère Aya")
	assert_eq(StoryCatalog.shared().display_name("personne"), "personne")


## Chaque scène finit, quel que soit le choix (aucune boucle, aucune étiquette perdue).
func test_every_scene_ends_whatever_the_choice() -> void:
	for scene_id in StoryCatalog.scene_ids():
		for option in 2:
			var runner := StoryRunner.new(StoryCatalog.shared().scene(scene_id), {})
			runner.start()
			var guard := 0
			while not runner.finished and guard < 200:
				guard += 1
				if runner.current_kind() == "choix":
					runner.choose(option)
				else:
					runner.advance()
			assert_true(runner.finished, "%s finit (choix %d)" % [scene_id, option])


## Chaque voyage du prologue mène à un lieu qui a une scène d'arrivée ou un passage discret.
func test_prologue_travels_lead_somewhere() -> void:
	for scene_id in StoryCatalog.scene_ids():
		if not scene_id.begins_with("prologue"):
			continue
		for step in StoryCatalog.shared().scene(scene_id).steps:
			if StoryScene.kind_of(step) != "lieu":
				continue
			var arrivals := StoryCatalog.triggers(str(step.lieu)).filter(
				func(t: Dictionary) -> bool: return t.get("arrivee", false))
			assert_gt(arrivals.size(), 0, "%s → %s" % [scene_id, step.lieu])


func test_travel_moment_must_be_known() -> void:
	var good := StoryScene.from_data({"id": "essai_moment", "etapes": [
		{"lieu": "salle_du_trone", "moment": "soir"}]})
	assert_eq(good.validate({}), [] as Array[String])
	var bad := StoryScene.from_data({"id": "essai_moment", "etapes": [
		{"lieu": "salle_du_trone", "moment": "minuit"}]})
	assert_eq(bad.validate({}).size(), 1, "moment inconnu")
