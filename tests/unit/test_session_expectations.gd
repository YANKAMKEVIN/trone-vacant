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


func test_a_relation_initialized_by_the_arrival_is_not_counted_twice() -> void:
	var journey := BotJourney.load_journey("chapitre3_region")
	BOT.rebase(journey, "chapitre3_region", {"allegeance.ndeye": 10})
	assert_has(journey.expect_flags, "allegeance.ndeye=13", "l'arrivée appartient déjà au chapitre 3")


func test_resume_does_not_infer_a_debug_start_from_the_bot() -> void:
	var args := PackedStringArray(["--bot=chapitre5_region", "--reprendre=qa_session_prologue"])
	assert_eq(LaunchOptions.parse(args).debug_start, "chapitre5_region", "comportement historique du bot")
	var options: LaunchOptions = BOT.resume_options(args)
	assert_eq(options.bot, "chapitre5_region")
	assert_eq(options.debug_start, "", "la vraie sauvegarde doit être ouverte sans reset")
	assert_eq(options.unknown, [] as Array[String], "les options QA ne polluent pas le lancement du jeu")


func test_brothers_follow_the_saved_loyalty_without_becoming_optional_assertions() -> void:
	var flags := {"allegeance.koffi": 3, "allegeance.yao": -25}
	var before := flags.duplicate(true)
	var journey := BotJourney.load_journey("chapitre13_region")
	var changes: Array[Dictionary] = BOT.rebase(journey, "chapitre13_region", flags)
	assert_eq(flags, before)
	assert_has(journey.expect_flags, "ch13.koffi=ecart")
	assert_has(journey.expect_flags, "ch13.yao=essomba")
	assert_has(journey.expect_flags, "chapitre13.fini")
	assert_eq(changes.size(), 2)
	assert_false(StoryScene.holds("ch13.yao=essomba", {"ch13.yao": "rejoint"}), "une mauvaise branche reste un échec")
	var loyal := BotJourney.load_journey("chapitre13_region")
	BOT.rebase(loyal, "chapitre13_region", {"allegeance.koffi": 40, "allegeance.yao": 0})
	assert_has(loyal.expect_flags, "ch13.koffi=rejoint")
	assert_has(loyal.expect_flags, "ch13.yao=ecart")


func test_the_price_keeps_the_actual_recruited_companion_and_still_requires_the_loss() -> void:
	var flags := {"allegeance.abena": 12, "allegeance.ndeye": 16}
	var before := flags.duplicate(true)
	var journey := BotJourney.load_journey("chapitre14_region")
	journey.expect_flags.append("mort.essomba")
	BOT.rebase(journey, "chapitre14_region", flags, ["kame", "sika", "abena", "ndeye"])
	assert_eq(flags, before)
	assert_has(journey.expect_flags, "fin.etre_cher=abena")
	assert_has(journey.expect_flags, "mort.abena")
	assert_has(journey.expect_flags, "mort.essomba", "aucune autre mort ne devient interchangeable")
	assert_has(journey.expect_flags, "fin.issue=prix_fort")
	assert_false(StoryScene.holds("mort.abena", {}), "le décès attendu n'est pas retiré du test")
	assert_false(StoryScene.holds("fin.etre_cher=abena", {"fin.etre_cher": "ndeye"}))


func test_movie_markers_use_the_actual_fixed_render_cadence() -> void:
	assert_eq(BOT.movie_fps(PackedStringArray(["--bot=chapitre2_region", "--cadence-film=8"])), 8)
	assert_eq(BOT.movie_fps(PackedStringArray(["--cadence-film=24"])), 24)
	assert_eq(BOT.movie_fps(PackedStringArray()), 24)


func test_capture_options_keep_the_real_start_and_do_not_leak_qa_arguments() -> void:
	var options: LaunchOptions = BOT.start_options(PackedStringArray([
		"--bot=chapitre2_region", "--depart=chapitre2_region", "--controle", "--cadence-film=8", "--sortie=build/qa"]))
	assert_eq(options.debug_start, "chapitre2_region")
	assert_eq(options.unknown, [] as Array[String])


func test_explicit_movie_deadline_is_bounded_and_keeps_default_on_invalid_input() -> void:
	assert_eq(BOT.movie_limit(PackedStringArray()), 6000.0)
	assert_eq(BOT.movie_limit(PackedStringArray(["--limite-film=6600"])), 6600.0)
	assert_eq(BOT.movie_limit(PackedStringArray(["--limite-film=0"])), 6000.0)
	assert_eq(BOT.movie_limit(PackedStringArray(["--limite-film=incorrect"])), 6000.0)
	assert_eq(BOT.movie_limit(PackedStringArray(["--limite-film=999999"])), 14400.0)


func test_both_forest_routes_keep_the_real_collines_departure_and_their_own_final_choice() -> void:
	for id: String in ["chapitre8_region", "chapitre8_region_paix"]:
		var journey := BotJourney.load_journey(id)
		var size := journey.legs.size()
		var flags := {"chapitre7.fini": true}
		BOT.bridge(journey, id, flags, "collines_region")
		assert_eq(journey.legs.size(), size + 1)
		assert_eq(journey.current().place, "collines_region")
		assert_has(journey.current().act_on, "dormir")
		assert_eq(flags, {"chapitre7.fini": true}, "aucun départ debug ni drapeau C8 injecté")
		assert_has(journey.expect_flags, "ch8.choix=" + ("paix" if id.ends_with("paix") else "bois"))
		var arrived := BotJourney.load_journey(id)
		BOT.bridge(arrived, id, {"chapitre7.fini": true, "ch8.etape": "lisiere"}, "foret_region")
		assert_eq(arrived.legs.size(), size, "l'arrivée déjà jouée ne repart pas dormir")
