extends GutTest

const CHARACTERS: Dictionary = {"kame": {}, "alma": {}, "nale": {}}


func _scene(steps: Array, once: bool = true) -> StoryScene:
	return StoryScene.from_data({"id": "essai", "une_fois": once, "etapes": steps})


func test_lines_play_in_order_and_finish_sets_done_flag() -> void:
	var flags := {}
	var runner := StoryRunner.new(_scene([
		{"dit": "alma", "texte": "Un"}, {"dit": "kame", "texte": "Deux"}]), flags)
	assert_eq(runner.start().texte, "Un")
	assert_eq(runner.advance().texte, "Deux")
	assert_eq(runner.advance(), {})
	assert_true(runner.finished)
	assert_true(flags["recit.essai"])


func test_scene_not_once_leaves_no_done_flag() -> void:
	var flags := {}
	var runner := StoryRunner.new(_scene([{"dit": "alma", "texte": "Un"}], false), flags)
	runner.start()
	runner.advance()
	assert_false(flags.has("recit.essai"))


func test_silent_steps_are_skipped_and_applied() -> void:
	var flags := {}
	var runner := StoryRunner.new(_scene([
		{"pose": {"a": 1}}, {"etiquette": "x"}, {"dit": "kame", "texte": "Après"}]), flags)
	assert_eq(runner.start().texte, "Après")
	assert_eq(flags["a"], 1)


func test_choice_sets_flags_and_branches() -> void:
	var steps := [
		{"choix": [{"texte": "A", "pose": {"main": "nale"}}, {"texte": "B", "pose": {"main": "alma"}, "aller": "b"}]},
		{"dit": "nale", "texte": "branche A"},
		{"fin": true},
		{"etiquette": "b"},
		{"dit": "alma", "texte": "branche B"},
	]
	var flags := {}
	var runner := StoryRunner.new(_scene(steps), flags)
	assert_eq(runner.start().keys(), ["choix"])
	assert_eq(runner.choose(1).texte, "branche B")
	assert_eq(flags["main"], "alma")
	assert_eq(runner.choices_made, [1])
	var other := {}
	var second := StoryRunner.new(_scene(steps), other)
	second.start()
	assert_eq(second.choose(0).texte, "branche A")
	assert_eq(second.advance(), {}, "fin arrête la scène avant l'étiquette b")


func test_advance_refuses_to_skip_a_choice() -> void:
	var runner := StoryRunner.new(_scene([{"choix": [{"texte": "A"}, {"texte": "B"}]}]), {})
	runner.start()
	runner.advance()
	assert_push_error("attend choose")
	assert_eq(runner.current_kind(), "choix")


func test_conditional_jump_reads_flags() -> void:
	var steps := [{"aller": "vu", "si": "deja"}, {"dit": "kame", "texte": "première fois"},
		{"fin": true}, {"etiquette": "vu"}, {"dit": "kame", "texte": "encore"}]
	assert_eq(StoryRunner.new(_scene(steps), {}).start().texte, "première fois")
	assert_eq(StoryRunner.new(_scene(steps), {"deja": true}).start().texte, "encore")


func test_objective_is_kept_in_flags_for_the_save() -> void:
	var flags := {}
	var runner := StoryRunner.new(_scene([{"objectif": "Trouver Alma."}]), flags)
	assert_eq(runner.start().objectif, "Trouver Alma.")
	assert_eq(flags[StoryRunner.OBJECTIVE_FLAG], "Trouver Alma.")


func test_jump_loop_is_stopped() -> void:
	var runner := StoryRunner.new(_scene([{"etiquette": "a"}, {"aller": "a"}]), {})
	assert_eq(runner.start(), {})
	assert_push_error("boucle")
	assert_true(runner.finished)


func test_log_keeps_the_last_lines_and_choices() -> void:
	var log := StoryLog.new(2)
	var runner := StoryRunner.new(_scene([{"dit": "kame", "texte": "1"}, {"dit": "kame", "texte": "2"},
		{"choix": [{"texte": "C"}, {"texte": "D"}]}]), {}, log)
	runner.start()
	runner.advance()
	runner.advance()
	runner.choose(0)
	assert_eq(log.entries, [{"qui": "kame", "texte": "2"}, {"qui": "", "texte": "C"}])


func test_conditions() -> void:
	var flags := {"a": true, "b": false, "n": 2.0, "main": "alma", "vide": ""}
	assert_true(StoryScene.holds("", flags))
	assert_true(StoryScene.holds("a", flags))
	assert_false(StoryScene.holds("b", flags))
	assert_false(StoryScene.holds("absent", flags))
	assert_false(StoryScene.holds("vide", flags))
	assert_true(StoryScene.holds("!b", flags))
	assert_true(StoryScene.holds("n=2", flags), "un nombre JSON relu en flottant reste égal à 2")
	assert_true(StoryScene.holds("main=alma", flags))
	assert_false(StoryScene.holds("main=nale", flags))


func test_validation_finds_every_mistake() -> void:
	var scene := _scene([
		{"dit": "inconnu", "texte": "x"},
		{"dit": "kame", "texte": " "},
		{"choix": [{"texte": "seul"}]},
		{"choix": [{"texte": "A", "aller": "nulle_part"}, {"texte": "B"}]},
		{"aller": "absente"},
		{"notification": "n", "ton": "rouge"},
		{"attendre": -1},
		{"danse": true},
	])
	var errors := scene.validate(CHARACTERS)
	assert_eq(errors.size(), 8, str(errors))


func test_valid_scene_has_no_error() -> void:
	var scene := _scene([{"dit": "kame", "texte": "Bonjour"}, {"choix": [{"texte": "A"}, {"texte": "B"}]}])
	assert_eq(scene.validate(CHARACTERS), [])


func test_place_step_finishes_the_scene_and_stays_current() -> void:
	var flags := {}
	var runner := StoryRunner.new(_scene([{"dit": "alma", "texte": "Un"},
		{"lieu": "grande_cour", "eclairage": "fete", "position": [0, 9]}, {"dit": "kame", "texte": "Jamais"}]), flags)
	runner.start()
	var step := runner.advance()
	assert_eq(StoryScene.kind_of(step), "lieu")
	assert_true(runner.finished, "un voyage termine la scène")
	assert_true(flags["recit.essai"])
	assert_eq(StoryScene.kind_of(runner.current()), "lieu")


func test_place_step_is_validated() -> void:
	var errors := _scene([{"lieu": "nulle_part"}, {"lieu": "grande_cour", "position": [1]}]).validate(CHARACTERS)
	assert_eq(errors.size(), 2, str(errors))


func test_conditions_joined_by_and() -> void:
	var flags := {"a": true, "b": "nuit"}
	assert_true(StoryScene.holds("a & b=nuit", flags))
	assert_false(StoryScene.holds("a & !b", flags))
	assert_true(StoryScene.holds("a&!c", flags))
