extends GutTest
## Découpage des dialogues ([DialogueCut]) et cadrages ([DialogueFrame]) : logique pure.

const PLANS_PATH: String = "res://data/recit/mise_en_scene.json"

var settings: Dictionary


func before_all() -> void:
	settings = DataFile.load_dict(PLANS_PATH)


func test_mood_is_read_from_the_line_then_guessed_from_punctuation() -> void:
	assert_eq(DialogueCut.mood_of({"texte": "Va.", "humeur": "tristesse"}, settings), "tristesse")
	assert_eq(DialogueCut.mood_of({"texte": "Plus haut, Bakary !"}, settings), "vif")
	assert_eq(DialogueCut.mood_of({"texte": "Tu étais…"}, settings), "doute")
	assert_eq(DialogueCut.mood_of({"texte": "Comment t'appelles-tu, petite ?"}, settings), "question")
	assert_eq(DialogueCut.mood_of({"texte": "Mange, Kamé."}, settings), "neutre")
	assert_eq(DialogueCut.mood_of({"texte": "Bien.", "humeur": "inconnue"}, settings), "neutre",
		"une humeur inconnue retombe sur la ponctuation")


func test_every_mood_has_a_posture_and_strong_moods_exist() -> void:
	var moods: Dictionary = settings.humeurs
	assert_true(moods.has(DialogueCut.NEUTRAL))
	for mood: String in settings.regles.fortes:
		assert_true(moods.has(mood), "humeur forte connue : %s" % mood)
	for guess: String in settings.inference:
		assert_true(moods.has(str(settings.inference[guess])))


func test_two_people_get_a_wide_shot_then_shot_reverse_shot_with_cuts() -> void:
	var cut := DialogueCut.new(settings)
	var first := cut.next_line("alma", "neutre", true)
	assert_eq(first.plan, "large", "on situe la scène")
	assert_false(first.coupe, "on glisse depuis la caméra d'exploration")
	assert_gt(float(first.duree), 0.0)
	var second := cut.next_line("kame", "neutre", true)
	assert_eq(second.plan, "epaule")
	assert_true(second.coupe, "le changement de locuteur coupe")
	var third := cut.next_line("alma", "neutre", true)
	assert_eq(third.plan, "epaule", "contrechamp")
	assert_true(third.coupe)


func test_same_speaker_pushes_in_by_gliding() -> void:
	var cut := DialogueCut.new(settings)
	cut.next_line("nale", "neutre", true)
	cut.next_line("kame", "neutre", true)
	var more := cut.next_line("kame", "neutre", true)
	assert_eq(more.plan, "rapproche")
	assert_false(more.coupe)
	assert_gt(float(more.duree), 0.0, "on se rapproche en glissant")
	var again := cut.next_line("kame", "neutre", true)
	assert_true(again.garde, "même plan, la caméra ne bouge pas")


func test_strong_mood_gets_a_close_up() -> void:
	var cut := DialogueCut.new(settings)
	cut.next_line("ndoumbe", "neutre", true)
	assert_eq(cut.next_line("essomba", "colere", true).plan, "gros_plan")
	assert_eq(DialogueCut.new(settings).next_line("kame", "tristesse", false).plan, "gros_plan",
		"seul en scène : gros plan sur une humeur forte")


func test_a_wide_shot_returns_after_too_many_tight_ones() -> void:
	var cut := DialogueCut.new(settings)
	cut.next_line("a", "neutre", true)
	var plans: Array[String] = []
	for i in 8:
		plans.append(str(cut.next_line("a" if i % 2 == 0 else "b", "colere", true).plan))
	var max_tight := int(settings.regles.max_serres)
	assert_eq(plans[max_tight], "large", "respiration après %d plans serrés : %s" % [max_tight, plans])


func test_alone_or_forced_shots() -> void:
	var cut := DialogueCut.new(settings)
	assert_eq(cut.next_line("kame", "neutre", false).plan, "rapproche", "seul : plan rapproché")
	assert_eq(cut.next_line("kame", "neutre", false, "large").plan, "rapproche",
		"un plan à deux sans interlocuteur retombe sur le rapproché")
	assert_eq(cut.next_line("kame", "neutre", true, "gros_plan").plan, "gros_plan", "plan imposé")
	assert_eq(DialogueCut.new(settings).choice("kame", true).plan, "epaule",
		"un choix : contrechamp sur le héros")


func test_frames_put_the_face_in_the_upper_part_of_the_image() -> void:
	var speaker := Vector3(0, 1.5, -1.2)
	var listener := Vector3(0, 1.3, 1.2)
	for kind: String in DialogueCut.KINDS:
		var pose := DialogueFrame.frame(kind, speaker, listener, 1.0, settings.plans)
		var h := DialogueFrame.screen_height(pose.oeil, pose.vise, pose.fov, speaker)
		assert_between(h, 0.05, 0.75, "%s : le visage au-dessus du panneau (%.2f)" % [kind, h])


func test_over_the_shoulder_sits_behind_the_listener_on_the_kept_side() -> void:
	var speaker := Vector3(0, 1.5, -1.2)
	var listener := Vector3(0, 1.3, 1.2)
	var side := DialogueFrame.side_of(speaker, listener, Vector3(3, 1.5, 0))
	assert_eq(side, 1.0, "la caméra d'exploration est du côté +x")
	var pose := DialogueFrame.frame("epaule", speaker, listener, side, settings.plans)
	var eye: Vector3 = pose.oeil
	assert_gt(eye.z, listener.z, "derrière celui qui écoute")
	assert_gt(eye.x, 0.0, "du côté de la caméra d'exploration")
	var back := DialogueFrame.frame("epaule", listener, speaker,
		DialogueFrame.side_of(listener, speaker, eye), settings.plans)
	assert_gt((back.oeil as Vector3).x, 0.0, "le contrechamp reste du même côté (règle des 180°)")
	assert_lt((back.oeil as Vector3).z, speaker.z)


func test_close_ups_are_closer_than_medium_shots() -> void:
	var speaker := Vector3(0, 1.5, -1.2)
	var listener := Vector3(0, 1.3, 1.2)
	var close := DialogueFrame.frame("gros_plan", speaker, listener, 1.0, settings.plans)
	var medium := DialogueFrame.frame("rapproche", speaker, listener, 1.0, settings.plans)
	var wide := DialogueFrame.frame("large", speaker, listener, 1.0, settings.plans)
	assert_lt((close.oeil as Vector3).distance_to(speaker), (medium.oeil as Vector3).distance_to(speaker))
	assert_lt(float(close.fov), float(wide.fov))
	assert_gt((wide.oeil as Vector3).distance_to((speaker + listener) / 2.0), 2.0)


func test_ahead_of_follows_the_facing_convention() -> void:
	assert_almost_eq(DialogueFrame.ahead_of(Vector3.ZERO, 0.0, 2.0), Vector3(0, 0, -2), Vector3.ONE * 0.001)


func test_a_local_cut_releases_a_held_shot_without_changing_the_default_transition() -> void:
	var move := {"plan": "insert", "duree": 0.6, "garde": true}
	var previous := move.duplicate(true)
	assert_eq(DialogueLens.line_move(move, {}), previous)
	var changed := DialogueLens.line_move(move, {"coupe_camera": true, "cadrage": 0.2})
	assert_true(changed.coupe)
	assert_false(changed.garde)
	assert_almost_eq(float(changed.duree), 0.0, 0.001)
	assert_almost_eq(float(changed.cadrage), 0.2, 0.001)
	assert_eq(move, previous, "le réglage partagé des autres scènes reste intact")
