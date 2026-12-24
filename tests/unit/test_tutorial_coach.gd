extends GutTest
## Premières minutes ([TutorialCoach]) : une aide ne paraît que si le geste n'est pas déjà fait
## après son délai, s'efface dès qu'il l'est, revient un nombre limité de fois, suit l'ordre
## « apres » et les moments (bouton, discrétion, sauvegarde). Données réelles validées.

const FREE := {"occupe": false}


func _coach(hints: Array, flags: Dictionary = {}, tuning: Dictionary = {}) -> TutorialCoach:
	var t := {"duree": 5.0, "rappel": 10.0, "rappels": 1, "pause_entre": 1.0}
	t.merge(tuning, true)
	return TutorialCoach.from_data({"reglages": t, "aides": hints}, flags)


func _walk_hint(extra: Dictionary = {}) -> Dictionary:
	var h := {"id": "marcher", "texte": "Marche.", "ancre": "joystick", "geste": "glisser_haut",
		"delai": 2.0, "acquis": "marche", "seuil": 2.0}
	h.merge(extra, true)
	return h


## Avance de [param seconds] par pas de 0,1 s ; rend les changements vus.
func _run(coach: TutorialCoach, seconds: float, context: Dictionary = FREE) -> Array[Dictionary]:
	var seen: Array[Dictionary] = []
	var t := 0.0
	while t < seconds - 0.001:
		var change := coach.step(0.1, context)
		if not change.is_empty():
			seen.append(change)
		t += 0.1
	return seen


func test_real_data_is_valid() -> void:
	var coach := TutorialCoach.load_default({})
	assert_gt(coach.hints.size(), 5, "les aides du prologue sont là")
	assert_eq(coach.validate(), [] as Array[String])
	for id in ["marcher", "regarder", "examiner", "sauvegarde", "courir", "menu", "se_cacher"]:
		assert_false(coach.hint(id).is_empty(), "aide %s" % id)


func test_real_data_texts_stay_short() -> void:
	for h in TutorialCoach.load_default({}).hints:
		assert_lt(str(h.texte).length(), 100, "aide courte, pas un mur de texte : %s" % h.id)


func test_hint_appears_after_its_delay() -> void:
	var coach := _coach([_walk_hint()])
	assert_eq(_run(coach, 1.5), [] as Array[Dictionary])
	assert_eq(_run(coach, 0.6), [{"montre": "marcher"}] as Array[Dictionary])
	assert_eq(coach.shown().id, "marcher")


func test_player_who_already_walks_never_sees_it() -> void:
	var flags := {}
	var coach := _coach([_walk_hint()], flags)
	coach.observe("marche", 2.5)
	assert_eq(_run(coach, 5.0), [] as Array[Dictionary])
	assert_true(flags.get("aide.marcher", false), "acquis en silence")


func test_learning_while_shown_clears_it_and_writes_the_flag() -> void:
	var flags := {}
	var coach := _coach([_walk_hint()], flags)
	_run(coach, 2.1)
	coach.observe("marche", 1.0)
	assert_eq(_run(coach, 0.1), [] as Array[Dictionary], "pas encore le seuil")
	coach.observe("marche", 1.0)
	assert_eq(coach.step(0.1, FREE), {"acquis": "marcher"})
	assert_eq(coach.current, "")
	assert_true(coach.is_learned("marcher"))
	assert_eq(_run(coach, 30.0), [] as Array[Dictionary], "ne revient plus")


func test_flag_from_the_save_keeps_it_away() -> void:
	var coach := _coach([_walk_hint()], {"aide.marcher": true})
	assert_eq(_run(coach, 10.0), [] as Array[Dictionary])


func test_busy_moment_hides_and_restarts_the_delay() -> void:
	var coach := _coach([_walk_hint()])
	_run(coach, 2.1)
	assert_eq(coach.step(0.1, {"occupe": true}), {"cache": "marcher"})
	assert_eq(_run(coach, 5.0, {"occupe": true}), [] as Array[Dictionary], "rien pendant une scène")
	assert_eq(_run(coach, 1.9), [] as Array[Dictionary], "le délai repart de zéro")
	assert_eq(_run(coach, 0.3), [{"montre": "marcher"}] as Array[Dictionary])


func test_unlearned_hint_fades_then_returns_a_limited_number_of_times() -> void:
	var coach := _coach([_walk_hint()])
	var seen := _run(coach, 200.0)
	var shows := seen.filter(func(c: Dictionary) -> bool: return c.has("montre"))
	assert_eq(shows.size(), 2, "une fois, puis un rappel (rappels = 1)")
	assert_eq(seen[1], {"cache": "marcher"}, "s'efface au bout de sa durée")


func test_after_waits_for_the_previous_hint() -> void:
	var flags := {}
	var coach := _coach([_walk_hint(), {"id": "regarder", "texte": "Regarde.", "ancre": "camera",
		"apres": "marcher", "delai": 1.0, "acquis": "camera", "seuil": 1.0}], flags)
	assert_eq(_run(coach, 5.0).filter(func(c: Dictionary) -> bool: return c.get("montre") == "regarder"),
		[], "pas avant que marcher soit acquis")
	coach.observe("marche", 5.0)
	var seen := _run(coach, 0.8)
	assert_eq(seen.filter(func(c: Dictionary) -> bool: return c.has("montre")), [], "son délai d'abord")
	seen = _run(coach, 0.5)
	assert_eq(seen, [{"montre": "regarder"}] as Array[Dictionary])


func test_condition_from_the_story_gates_the_hint() -> void:
	var flags := {"prologue.manche": 1}
	var coach := _coach([_walk_hint({"si": "prologue.manche=2"})], flags)
	assert_eq(_run(coach, 5.0), [] as Array[Dictionary])
	flags["prologue.manche"] = 2
	assert_eq(_run(coach, 2.1), [{"montre": "marcher"}] as Array[Dictionary])


func test_button_hint_follows_the_offered_button() -> void:
	var coach := _coach([{"id": "examiner", "texte": "Touche.", "ancre": "action", "quand": "bouton",
		"delai": 0.5, "acquis": "action", "seuil": 1.0}])
	assert_eq(_run(coach, 3.0), [] as Array[Dictionary], "pas de bouton, pas d'aide")
	var offered := {"occupe": false, "bouton": true}
	assert_eq(_run(coach, 0.6, offered), [{"montre": "examiner"}] as Array[Dictionary])
	assert_eq(coach.step(0.1, FREE), {"cache": "examiner"}, "le bouton s'en va, l'aide aussi")
	coach.observe("action")
	_run(coach, 2.0, offered)
	assert_true(coach.is_learned("examiner"))


func test_seen_hint_is_learned_when_read_to_the_end() -> void:
	var flags := {}
	var coach := _coach([{"id": "sauvegarde", "texte": "Sauvé.", "ancre": "sceau", "quand": "sauvegarde",
		"duree": 2.0, "acquis": "vu"}], flags)
	var fresh := {"occupe": false, "sauvegarde": true}
	assert_eq(coach.step(0.1, fresh), {"montre": "sauvegarde"})
	var seen := _run(coach, 2.2, FREE)
	assert_eq(seen, [{"acquis": "sauvegarde"}] as Array[Dictionary], "reste après la fin du moment")
	assert_true(flags.get("aide.sauvegarde", false))


func test_save_explanation_keeps_visible_reading_time_across_scenes_and_travel() -> void:
	var flags := {}
	var hint := {"id": "sauvegarde", "texte": "Sauvé.", "ancre": "sceau",
		"quand": "sauvegarde", "duree": 4.5, "acquis": "vu"}
	var fresh := {"occupe": false, "sauvegarde": true}
	var coach := _coach([hint], flags)
	assert_eq(coach.step(0.1, fresh), {"montre": "sauvegarde"})
	_run(coach, 2.5, FREE)
	assert_eq(coach.step(0.1, {"occupe": true}), {"cache": "sauvegarde"})
	_run(coach, 20.0, {"occupe": true})
	assert_false(coach.is_learned("sauvegarde"), "une scène ne compte pas comme lecture")
	# Un autre lieu reconstruit le coach depuis les drapeaux réellement sauvegardables.
	var reread: Dictionary = JSON.parse_string(JSON.stringify(flags))
	var next_place := _coach([hint], reread)
	assert_eq(next_place.step(0.1, fresh), {"montre": "sauvegarde"})
	assert_eq(_run(next_place, 2.1, FREE), [{"acquis": "sauvegarde"}] as Array[Dictionary])
	assert_eq(_run(next_place, 20.0, fresh), [] as Array[Dictionary], "l'aide ne revient plus")
	assert_false(reread.has(TutorialCoach.READ_PREFIX + "sauvegarde"))


func test_disabled_coach_shows_nothing_but_still_learns() -> void:
	var flags := {}
	var coach := _coach([_walk_hint()], flags)
	coach.enabled = false
	assert_eq(_run(coach, 10.0), [] as Array[Dictionary])
	coach.observe("marche", 3.0)
	_run(coach, 0.1)
	assert_true(flags.get("aide.marcher", false))


func test_turning_the_setting_off_clears_the_shown_hint() -> void:
	var coach := _coach([_walk_hint()])
	_run(coach, 2.1)
	coach.enabled = false
	assert_eq(coach.step(0.1, FREE), {"cache": "marcher"})


func test_first_hint_in_the_data_wins() -> void:
	var coach := _coach([_walk_hint(), _walk_hint({"id": "autre", "acquis": "course"})])
	assert_eq(_run(coach, 2.1), [{"montre": "marcher"}] as Array[Dictionary])


func test_validation_catches_bad_data() -> void:
	var coach := _coach([
		{"id": "a", "texte": "", "ancre": "nulle_part", "acquis": "voler", "geste": "danser"},
		{"id": "a", "texte": "x", "ancre": "menu", "acquis": "menu", "apres": "plus_bas"},
		{"id": "c", "texte": "x", "ancre": "menu", "acquis": "menu", "quand": "jamais", "seuil": 0},
	])
	var problems := coach.validate()
	assert_eq(problems.size(), 8, "\n".join(problems))


func test_verb_and_offered_id_narrow_the_button_hint() -> void:
	var coach := _coach([
		{"id": "forge", "texte": "Forge.", "ancre": "action", "quand": "bouton", "verbe": "FORGER",
			"acquis": "action"},
		{"id": "recolte", "texte": "Prends.", "ancre": "action", "quand": "bouton", "offert": "recolte.",
			"acquis": "action"}])
	assert_eq(coach.validate(), [] as Array[String])
	assert_eq(coach.step(0.1, {"bouton": true, "verbe": "PARLER", "offert": "koffi"}), {},
		"un autre verbe ne la montre pas")
	assert_eq(coach.step(0.1, {"bouton": true, "verbe": "PRENDRE", "offert": "recolte.herbes_1"}),
		{"montre": "recolte"})
	assert_eq(coach.step(0.1, {"bouton": true, "verbe": "PRENDRE", "offert": "charbon"}),
		{"cache": "recolte"}, "un objet de l'histoire n'est pas la récolte")
	_run(coach, 1.1, {"bouton": true, "verbe": "PRENDRE", "offert": "charbon"})
	assert_eq(coach.step(0.1, {"bouton": true, "verbe": "FORGER", "offert": "forge"}), {"montre": "forge"})


func test_verb_without_button_moment_is_refused() -> void:
	var coach := _coach([{"id": "x", "texte": "x", "ancre": "action", "verbe": "FORGER", "acquis": "action"}])
	assert_eq(coach.validate().size(), 1)


func test_real_data_has_the_camp_and_allegiance_hints() -> void:
	var coach := TutorialCoach.load_default({})
	for id in ["recolte", "foyer", "forge", "allegeance"]:
		assert_false(coach.hint(id).is_empty(), "aide %s" % id)
	assert_eq(coach.hint("allegeance").acquis, "serments")


func test_an_action_only_teaches_the_hint_it_targets() -> void:
	var flags := {}
	var coach := _coach([
		{"id": "examiner", "texte": "Touche.", "ancre": "action", "quand": "bouton", "acquis": "action"},
		{"id": "foyer", "texte": "Repos.", "ancre": "action", "quand": "bouton", "verbe": "SE REPOSER",
			"acquis": "action"},
		{"id": "recolte", "texte": "Prends.", "ancre": "action", "quand": "bouton", "offert": "recolte.",
			"acquis": "action"}], flags)
	coach.observe("action", 1.0, {"verbe": "PRENDRE", "offert": "recolte.herbes_1"})
	coach.step(0.1, FREE)
	assert_true(coach.is_learned("examiner"), "le bouton en général est appris")
	assert_true(coach.is_learned("recolte"))
	assert_false(coach.is_learned("foyer"), "prendre une herbe n'apprend pas le foyer")
	coach.observe("action", 1.0, {"verbe": "SE REPOSER", "offert": "feu"})
	coach.step(0.1, FREE)
	assert_true(coach.is_learned("foyer"))
