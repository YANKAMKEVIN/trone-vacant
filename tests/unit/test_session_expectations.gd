extends GutTest

const BOT = preload("res://tools/qa/session_bot.gd")


func test_continuous_choices_keep_the_exact_earned_relation_gain() -> void:
	var journey := BotJourney.load_journey("chapitre4_region")
	var flags := {"allegeance.ndeye": 13}
	var before := flags.duplicate(true)
	var changes: Array[Dictionary] = BOT.rebase(journey, "chapitre4_region", flags)
	assert_eq(flags, before, "aucune allégeance du jeu n'est modifiée")
	assert_has(journey.expect_flags, "allegeance.ndeye=16")
	assert_has(journey.expect_flags, "chapitre4.fini")
	assert_has(journey.expect_flags, "combat.ewane")
	assert_eq(int(changes[0].gain_attendu), 3)
	assert_true(StoryScene.holds("allegeance.ndeye=16", {"allegeance.ndeye": 16}))
	assert_false(StoryScene.holds("allegeance.ndeye=16", {"allegeance.ndeye": 15}), "un gain manquant reste un échec")


func test_direct_start_and_chapter_counters_remain_strict() -> void:
	var journey := BotJourney.load_journey("chapitre4_region")
	assert_eq(BOT.rebase(journey, "chapitre4_region", {"allegeance.ndeye": 17}), [])
	assert_has(journey.expect_flags, "allegeance.ndeye=20")
	var monts := BotJourney.load_journey("chapitre2_region")
	BOT.rebase(monts, "chapitre2_region", {"allegeance.tidiane": 4, "ch2.charbon": 99})
	assert_has(monts.expect_flags, "ch2.charbon=3", "aucune compensation des compteurs de quête")


func test_resume_cannot_open_player_slots_or_reset_a_save() -> void:
	assert_eq(BOT.resume_problem("qa_session_prologue", false), "")
	assert_ne(BOT.resume_problem("partie", false), "")
	assert_ne(BOT.resume_problem("qa_session_../../partie", false), "")
	assert_ne(BOT.resume_problem("qa_session_prologue", true), "")
