extends GutTest


func test_feedback_distinguishes_early_late_and_missing_input() -> void:
	assert_eq(ReactionFeedback.diagnose("rate", "attaque", -0.4, true), "tot")
	assert_eq(ReactionFeedback.diagnose("rate", "attaque", 0.4, true), "tard")
	assert_eq(ReactionFeedback.diagnose("rate", "", 0.0, true), "absent")
	assert_eq(ReactionFeedback.diagnose("bien", "attaque", 0.1, true), "reussi")


func test_correct_timing_with_wrong_ground_reaction_is_not_success() -> void:
	assert_eq(ReactionFeedback.diagnose("parade_parfaite", "parade", 0.03, false, true),
		"mauvaise_reaction")
	assert_eq(ReactionFeedback.diagnose("saut", "saut", 0.03, false, true), "reussi")
	assert_eq(ReactionFeedback.diagnose("saut", "saut", 0.03, false, false),
		"mauvaise_reaction")


func test_training_requires_the_requested_reaction_and_unbroken_streak() -> void:
	var coach := PracticeCoach.new()
	coach.start("esquive")
	for i in 5:
		coach.observe({"resultat": "parade", "toucher": "parade", "diagnostic": "reussi"})
	assert_false(coach.completed.has("esquive"))
	assert_eq(coach.diagnostic, "exercice")
	for i in 4:
		coach.observe({"resultat": "esquive", "toucher": "esquive", "diagnostic": "reussi"})
	coach.observe({"resultat": "rate", "toucher": "", "diagnostic": "absent"})
	assert_eq(coach.streak, 0)
	for i in 5:
		coach.observe({"resultat": "esquive", "toucher": "esquive", "diagnostic": "reussi"})
	assert_true(coach.completed.has("esquive"))
	assert_eq(coach.next_id(), "saut")
	coach.start("saut")
	assert_true(coach.completed.has("esquive"))
	assert_eq(coach.attempts, 0)
	assert_true(PracticeCoach.new().completed.is_empty(), "aucun progrès enregistré entre séances")


func test_victory_alone_does_not_bypass_timing_drills() -> void:
	var coach := PracticeCoach.new()
	coach.start("attaque")
	coach.finish({"resultat": "victoire"})
	assert_true(coach.completed.is_empty())
	coach.start("boss")
	coach.finish({"resultat": "defaite"})
	assert_true(coach.completed.is_empty())
	coach.finish({"resultat": "victoire"})
	assert_true(coach.completed.has("boss"))
