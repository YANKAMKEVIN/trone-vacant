extends RefCounted
## Film continu du vrai parcours, sans pause photo ni coupe. Xvfb distant uniquement pour
## le rendu ; --controle permet de vérifier le conducteur sans fenêtre et sans film.

const SESSION_BOT = preload("res://tools/qa/session_bot.gd")
var driver: BotDriver
var boot: Node
var folder := "res://build/audit_reference/session"
var limit := 1500.0
var frames: int
var control: bool
var tree: SceneTree
var chain: bool
var phases: Array[Dictionary] = []
var following: Array[String] = []
var route_id := ""
var resume := ""
var cadence := 24


func _added(node: Node) -> void:
	if node is Place:
		node.ready.connect(func() -> void: node.shots_enabled = true, CONNECT_ONE_SHOT)
	elif node is BattleScene:
		node.stage.speed = 1.0
	elif node is BotDriver and node.get_script() != SESSION_BOT:
		node.set_physics_process(false)
		driver = SESSION_BOT.new()
		driver.name = "SessionQA"
		driver.journey = node.journey
		SESSION_BOT.bridge(driver.journey, route_id, node.place.state.flags, node.place.layout.id)
		if not resume.is_empty():
			driver.set("adjustments", SESSION_BOT.rebase(driver.journey, route_id, node.place.state.flags, node.place.state.party.members.keys()))
		driver.route = driver.journey.current()
		driver.place = node.place
		driver.journey.timeout_s = limit
		driver.quit_on_finish = false
		node.get_parent().set("driver", driver)
		node.get_parent().add_child.call_deferred(driver)
		node.queue_free()


func run(target: SceneTree) -> void:
	tree = target
	await tree.process_frame
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--sortie="): folder = arg.get_slice("=", 1)
		if arg == "--controle": control = true
		if arg == "--enchainer": chain = true
		if arg.begins_with("--suite="):
			for id in arg.get_slice("=", 1).split(",", false): following.append(id)
		if arg.begins_with("--bot="): route_id = arg.get_slice("=", 1)
		if arg.begins_with("--reprendre="): resume = arg.get_slice("=", 1)
		if arg.begins_with("--langue="): I18n.set_language(arg.get_slice("=", 1))
	var problem: String = SESSION_BOT.resume_problem(resume, Array(OS.get_cmdline_user_args()).any(
		func(arg: String) -> bool: return arg.begins_with("--depart=")))
	if not resume.is_empty() and problem.is_empty():
		var saved := SaveSystem.new(Saves.slot_path(resume)).read()
		if saved.is_empty(): problem = "Sauvegarde QA absente ou illisible"
	if not problem.is_empty():
		push_error(problem)
		tree.quit(1)
		return
	if not control and DisplayServer.get_name() == "headless":
		push_error("Le film exige un rendu natif sous Xvfb distant")
		tree.quit(1)
		return
	if chain and following.is_empty(): following = ["chapitre1_region", "chapitre2_region"]
	chain = not following.is_empty()
	limit = SESSION_BOT.movie_limit(OS.get_cmdline_user_args()) * (following.size() + 1)
	Engine.set_meta("qa", true)
	Engine.time_scale = 1.0
	# Une seconde du film peut coûter plusieurs secondes de rendu logiciel.
	# Le délai des légendes suit le temps joué, pas le temps de calcul du runner.
	SoundCaptions.reset()
	SoundCaptions.clock = func() -> float:
		return float(driver.get("clock")) if is_instance_valid(driver) else 0.0
	cadence = SESSION_BOT.movie_fps(OS.get_cmdline_user_args())
	frames = Engine.get_process_frames()
	if "--depart=prologue" in OS.get_cmdline_user_args():
		var layer := CanvasLayer.new()
		tree.root.add_child(layer)
		var intro := MotionPlayer.create(MotionReel.load_reel(str(TitleModel.data().intro)))
		layer.add_child(intro)
		await intro.finished
		layer.queue_free()
	tree.node_added.connect(_added)
	boot = (load("res://game/boot/boot.tscn") as PackedScene).instantiate()
	boot.set("slot_override", resume if not resume.is_empty() else "qa_session_" + route_id)
	boot.set("options_override", SESSION_BOT.resume_options(OS.get_cmdline_user_args()) if not resume.is_empty()
		else SESSION_BOT.start_options(OS.get_cmdline_user_args()))
	tree.root.add_child(boot)
	var elapsed := 0.0
	while elapsed < limit:
		await tree.physics_frame
		elapsed += 1.0 / Engine.physics_ticks_per_second
		if is_instance_valid(driver) and not driver.report.is_empty():
			if not following.is_empty() and bool(driver.report.get("ok", false)):
				phases.append({"parcours": route_id, "bot": driver.report.duplicate(true),
					"flags": driver.place.state.flags.duplicate(true),
					"equipe": driver.place.state.party.to_dict()})
				_save(elapsed, false)
				driver.report = {}
				route_id = following.pop_front()
				driver.journey = BotJourney.load_journey(route_id)
				SESSION_BOT.bridge(driver.journey, route_id, driver.place.state.flags, driver.place.layout.id)
				(driver.get("adjustments") as Array).append_array(
					SESSION_BOT.rebase(driver.journey, route_id, driver.place.state.flags, driver.place.state.party.members.keys()))
				driver.journey.timeout_s = limit
				driver.route = driver.journey.current()
				driver.elapsed = 0.0
				driver.set("_story_wait", 0.0)
				continue
			_save(elapsed)
			await _quit(0 if driver.report.get("ok", false) else 1)
			return
	push_error("SESSION_INCOMPLETE : délai du film dépassé")
	_save(elapsed, false)
	await _quit(1)


func _save(seconds: float, complete := true) -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	var report := {"parcours_continu": true, "terminee": complete, "conducteur": "bot à lecture temporisée",
		"essai_humain": false, "pause_photo": false, "cinematiques_passees": false,
		"audio": "Dummy", "langue": I18n.language(), "vitesse": 1, "vitesse_combat": 1, "cadence_fixe": cadence,
		"intro_incluse": "--depart=prologue" in OS.get_cmdline_user_args(),
		"depart_direct": resume.is_empty(), "reprise_sauvegarde_qa": resume,
		"attentes_allegeance": driver.get("adjustments") if driver != null else [],
		"evaluation_menus_combat": false, "profilage": false, "controle_headless": control,
		"secondes": seconds, "image_debut": frames,
		"image_fin": Engine.get_process_frames(), "bot": driver.report if driver != null else {},
		"reperes": driver.get("events") if driver != null else [],
		"enchainement_sans_reinitialisation": chain, "phases_precedentes": phases,
		"parcours_final": route_id, "suite_restante": following}
	for event: Dictionary in report.reperes:
		event["seconde_film"] = snappedf((int(event.image) - frames) / float(cadence), 0.01)
	var file := FileAccess.open(folder.path_join("session.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "  "))
	if driver != null:
		var source := ProjectSettings.globalize_path(Saves.system.path)
		var destination := ProjectSettings.globalize_path(folder.path_join(route_id + "-save.json"))
		if DirAccess.copy_absolute(source, destination) != OK: push_warning("Copie du point de reprise QA impossible")
	if complete:
		print("SESSION_COMPLETE ", JSON.stringify(report.get("bot", {})))
	else:
		print("SESSION_POINT ", route_id, " réussi, ", seconds, " s simulées ; suite : ", following)


func _quit(code: int) -> void:
	SoundCaptions.clock = Callable()
	# Laisser l'arbre et ses ressources de rendu se libérer avant la fermeture du moteur.
	# Une fin immédiate à chaud provoquait un abort natif de mutex sur le banc macOS.
	if is_instance_valid(boot): boot.queue_free()
	await tree.process_frame
	await tree.process_frame
	tree.quit(code)
