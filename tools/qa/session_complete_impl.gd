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
		driver.route = node.route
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
	if not control and DisplayServer.get_name() == "headless":
		push_error("Le film exige un rendu natif sous Xvfb distant")
		tree.quit(1)
		return
	if chain: limit = 3000.0
	Engine.set_meta("qa", true)
	Engine.time_scale = 1.0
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
	boot.set("slot_override", "qa_session_" + ("prologue" if "--depart=prologue" in OS.get_cmdline_user_args() else "chapitre1"))
	tree.root.add_child(boot)
	var elapsed := 0.0
	while elapsed < limit:
		await tree.physics_frame
		elapsed += 1.0 / Engine.physics_ticks_per_second
		if is_instance_valid(driver) and not driver.report.is_empty():
			if chain and phases.is_empty() and bool(driver.report.get("ok", false)):
				phases.append({"bot": driver.report.duplicate(true),
					"flags": driver.place.state.flags.duplicate(true),
					"equipe": driver.place.state.party.to_dict()})
				driver.report = {}
				driver.journey = BotJourney.load_journey("chapitre1")
				driver.journey.timeout_s = limit
				driver.route = driver.journey.current()
				driver.elapsed = 0.0
				driver.set("_story_wait", 0.0)
				continue
			_save(elapsed)
			tree.quit(0 if driver.report.get("ok", false) else 1)
			return
	push_error("SESSION_INCOMPLETE : délai du film dépassé")
	_save(elapsed)
	tree.quit(1)


func _save(seconds: float) -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	var report := {"parcours_continu": true, "conducteur": "bot à lecture temporisée",
		"essai_humain": false, "pause_photo": false, "cinematiques_passees": false,
		"audio": "Dummy", "vitesse": 1, "vitesse_combat": 1, "cadence_fixe": 24,
		"intro_incluse": "--depart=prologue" in OS.get_cmdline_user_args(),
		"depart_direct": true, "evaluation_menus_combat": false, "profilage": false, "controle_headless": control,
		"secondes": seconds, "image_debut": frames,
		"image_fin": Engine.get_process_frames(), "bot": driver.report if driver != null else {},
		"reperes": driver.get("events") if driver != null else [],
		"enchainement_sans_reinitialisation": chain, "phases_precedentes": phases}
	for event: Dictionary in report.reperes:
		event["seconde_film"] = snappedf((int(event.image) - frames) / 24.0, 0.01)
	var file := FileAccess.open(folder.path_join("session.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "  "))
	print("SESSION_COMPLETE ", JSON.stringify(report.get("bot", {})))
