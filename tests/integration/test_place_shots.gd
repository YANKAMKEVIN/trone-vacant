extends GutTest
## Le vrai départ du chapitre 1 doit laisser le bras se régler et le bot attendre.

var _flags: Dictionary
var _reduced: bool


func before_each() -> void:
	_flags = HeroNames.flags
	_reduced = Settings.values.switch("mouvements_reduits")
	Settings.values.set_switch("mouvements_reduits", false)


func after_each() -> void:
	HeroNames.flags = _flags
	Settings.values.set_switch("mouvements_reduits", _reduced)


func test_arrival_settles_outside_the_hero_and_does_not_exhaust_the_route() -> void:
	var state := Boot.debug_state("chapitre1")
	ChapterCards.mark_seen(state.flags)
	state.flags["recit.ch1_01_montee"] = true
	HeroNames.flags = state.flags
	var place := Place.create(state)
	place.shots_enabled = true
	add_child_autofree(place)
	var started: bool = await wait_until(func() -> bool: return place.shots.camera != null, 2.0)
	assert_true(started, "attendre les trois images de physique puis l’image de rendu du raccord")
	if not started: return
	assert_true(place.shots.playing, "le plan réel de 3,5 s est en cours")
	assert_not_null(place.shots.camera)
	assert_gt(place.shots._to_eye.distance_to(place.player.global_position), 2.0,
		"le raccord ne vise pas le pivot dans le corps")
	var bot := BotDriver.new()
	bot.quit_on_finish = false
	bot.setup("chapitre1", place)
	add_child_autofree(bot)
	bot.set_physics_process(false)
	var start := place.player.global_position
	for tick in 50:
		bot._physics_process(0.1)
	assert_eq(bot.elapsed, 0.0, "cinq secondes de plan ne consomment pas le parcours")
	assert_true(bot.report.is_empty(), "aucun faux blocage pendant que Kamé est verrouillé")
	assert_eq(place.player.global_position, start)
	place.shots._process(4.0)
	assert_false(place.shots.playing)
	assert_eq(place.player.process_mode, Node.PROCESS_MODE_INHERIT)
	bot._physics_process(0.1)
	assert_gt(bot.elapsed, 0.0, "le parcours reprend après le raccord")
