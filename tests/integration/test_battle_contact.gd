extends GutTest
## Contacts réels : coups, feintes et projectiles aux trois vitesses du jeu.

var _fps: int


func before_each() -> void:
	_fps = Engine.max_fps
	Engine.max_fps = 60


func after_each() -> void:
	Engine.max_fps = _fps
	Engine.time_scale = 1.0


func _check(id: String, speed: float) -> void:
	var scene := BattleScene.create("essai_gardes", 33, "avantage", false)
	scene.stage.speed = speed
	add_child_autofree(scene)
	await wait_until(func() -> bool: return scene.hud.actions.visible, 5.0)
	var d := scene.director
	d.speed = speed
	d.cam.speed = speed
	d.partition = PartitionPlay.new(d, id)
	var part := d.partition
	var view := scene.defense_view
	var hits: Array[int] = []
	var created: Array[int] = []
	var drifts: Array[float] = []
	var frame := [Time.get_ticks_usec(), 0]
	var sample_frame := func() -> void:
		var now := Time.get_ticks_usec()
		frame[1] = maxi(frame[1], now - frame[0])
		frame[0] = now
	get_tree().process_frame.connect(sample_frame)
	var shown := [0]
	var first_sound: int = Audio._next
	scene.stage.fx.child_entered_tree.connect(func(_node: Node) -> void:
		created.append(Time.get_ticks_usec()))
	d.impact_retimed.connect(view.retime)
	d.impact_ahead.connect(func(_a: String, _t: Array, seconds: float) -> void:
		view.open([Vector2(500, 300)] as Array[Vector2], seconds,
			part.feints_before(part.index) / speed, part.kind_of(part.index) == "sol"))
	d.impact_reached.connect(func(_a: String, _t: Array, k: int, at: int) -> void:
		hits.append(at)
		drifts.append(float(at - view._impact_us) / 1_000_000.0)
		assert_eq(k, hits.size() - 1)
		assert_eq(Audio._next, (first_sound + hits.size()) % Audio._pool.size(),
			"un son de contact avant chaque jugement")
		assert_gte(created.size(), hits.size(), "effet déjà émis au contact, avant le jugement")
		assert_eq(shown[0], 0, "bilan logique encore différé"))
	d.impact_gate = func(_a: String, _t: Array) -> void:
		assert_eq(hits.size(), drifts.size())
		await view.resolve()
	var actor := "garde_essomba#1"
	var targets: Array[String] = ["kame"]
	var event := {"uid": actor, "technique": id}
	var plan := d.plan_of(event)
	plan.lancer = []
	plan.son_lancer = ""
	plan.son_impact = ""
	plan.vibration = ""
	plan.impact = ["eclat"]
	plan.zone = []
	await d._action(plan, actor, targets, func() -> void: shown[0] += 1)
	assert_eq(shown[0], 1)
	assert_eq(hits.size(), BattleDefense.strikes(id).size())
	get_tree().process_frame.disconnect(sample_frame)
	var tolerance := maxf(0.05, float(frame[1]) / 1_000_000.0 + 0.01)
	for drift in drifts:
		assert_lt(absf(drift), tolerance, "%s ×%s : dérive %.3f s" % [id, speed, drift])
	print("TEMPO ", id, " x", speed, " dérives_s=", drifts,
		" image_max_s=", float(frame[1]) / 1_000_000.0)
	d.impact_gate = Callable()
	d.partition = null
	scene.queue_free()
	await wait_process_frames(2)


func test_contacts_match_announcements_for_melee_feints_and_projectiles() -> void:
	for speed in [1.0, 1.5, 2.0]:
		for id in ["taillade", "crochet_du_traqueur", "brandon"]:
			await _check(id, speed)


func test_wrong_ground_reaction_never_flashes_as_success() -> void:
	var view := DefenseWindow.new()
	add_child_autofree(view)
	view.open([Vector2.ZERO] as Array[Vector2], 0.05, 0, true)
	view.press("parade")
	var result := await view.resolve()
	assert_eq(result.resultat, "rate", "parer un balayage ne doit jamais afficher une réussite")
	assert_eq(result.diagnostic, "mauvaise_reaction")
	assert_eq(view._flash_kind, "rate")


func test_retiming_does_not_replace_first_input() -> void:
	var view := AttackWindow.new()
	add_child_autofree(view)
	view.open(1.0, 1, 1)
	view.press()
	var first := view._press_us
	view.retime(0.5)
	view.press()
	assert_eq(view._press_us, first)
	await view.resolve()
	assert_lte(view._impact_us, Time.get_ticks_usec(), "cercle posé au contact réel")
	var defense := DefenseWindow.new()
	add_child_autofree(defense)
	defense.open([Vector2.ZERO] as Array[Vector2], 1.0)
	defense.press("parade")
	first = defense._press_us
	defense.retime(0.5)
	defense.press("esquive")
	assert_eq(defense._press_us, first)
	assert_eq(defense._press_kind, "parade")
	await defense.resolve()
	assert_lte(defense._impact_us, Time.get_ticks_usec(), "cercle défensif au contact réel")


func test_retiming_remains_readable_at_thirty_frames_per_second() -> void:
	Engine.max_fps = 30
	await _check("crochet_du_traqueur", 2.0)
	await _check("brandon", 2.0)


func test_resolved_combo_does_not_repeat_all_damage_sounds_at_the_end() -> void:
	var scene := BattleScene.create("essai_gardes", 33)
	add_child_autofree(scene)
	await wait_until(func() -> bool: return scene.hud.actions.visible, 5.0)
	var events: Array[Dictionary] = [{"type": "action"},
		{"type": "degats", "uid": "garde_essomba#1", "montant": 10}]
	var before: int = Audio._next
	scene.show_impact(events, false)
	assert_eq(Audio._next, before, "son déjà joué au contact")
	scene.show_impact(events)
	assert_eq(Audio._next, (before + 1) % Audio._pool.size(), "combat sans timing conservé")
	before = Audio._next
	DefenseTurn.show_defense(scene, "parade", "kame")
	assert_eq(Audio._next, (before + 1) % Audio._pool.size(), "parade audible au jugement")
