extends GutTest
## Reprise après sauvegarde entre choix, récompense et réplique.


func _scene() -> StoryScene:
	return StoryCatalog.shared().scene("ch3_06_autel")


func test_reloading_after_choice_keeps_branch_and_does_not_repeat_loyalty() -> void:
	var state := GameState.new()
	var runner := StoryRunner.new(_scene(), state.flags, null, true)
	runner.start()
	while runner.current_kind() != "choix":
		runner.advance()
	var chosen := runner.choose(0)
	assert_eq(state.flags.get("allegeance.ndeye"), 4)
	var loaded := GameState.from_dict(SaveEnvelope.unwrap(
		SaveEnvelope.wrap(state.to_dict(), SaveMigrations.CURRENT)).payload)
	var resumed := StoryRunner.new(_scene(), loaded.flags, null, true)
	assert_eq(resumed.start(), chosen, "reprend après le choix, sans le proposer une seconde fois")
	assert_eq(loaded.flags.get("allegeance.ndeye"), 4)
	assert_false(loaded.flags.get("ch3.cachee", false))


func test_finished_scene_clears_checkpoint_and_repeatable_scene_starts_again() -> void:
	var scene := StoryScene.from_data({"id": "repetable", "une_fois": false,
		"etapes": [{"dit": "kame", "texte": "Bonjour"}, {"ajoute": {"visites": 1}}]})
	var flags := {}
	var runner := StoryRunner.new(scene, flags, null, true)
	runner.start()
	runner.advance()
	assert_false(flags.has(StoryRunner.RESUME_FLAG))
	StoryRunner.new(scene, flags, null, true).start()
	assert_eq(flags.visites, 1)


func test_checkpoint_restores_cinematic_state() -> void:
	var scene := StoryScene.from_data({"id": "cinema", "etapes": [
		{"cinematique": true}, {"dit": "kame", "texte": "Bonjour"}]})
	var flags := {}
	var runner := StoryRunner.new(scene, flags, null, true)
	runner.start()
	runner.advance()
	var resumed := StoryRunner.new(scene, flags, null, true)
	resumed.start()
	assert_true(resumed.cinematic)
