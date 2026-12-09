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
