extends RefCounted
## Corps de qa_parcours.gd (chargé après les autoloads).

signal capture_finished

var _tree: SceneTree
var _dir: String = ""
var _n: int = 0
var _max: int = 160
var _last_place: String = ""
var _waiting_place: bool = false
var _last_story: Object
var _last_fight: bool = false
var _fight_t: float = 0.0
var _last_text: String = ""
var _journal: FileAccess
var _bot: Node
var _speed: float = 2.0
var _dialogues: bool = false
var _without_images: bool = false
var _pending: Dictionary = {}
var _lines: int = 0
var _opening_frame: String = ""
var _performance_frame: String = ""
var _vision_frame: String = ""
var _travel_frame: String = ""
var _capturing: bool = false


func run(tree: SceneTree) -> void:
	_tree = tree
	var out := "res://build/qa3d/parcours"
	var speed := 3.0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--sortie="): out = arg.get_slice("=", 1)
		elif arg.begins_with("--vitesse="): speed = float(arg.get_slice("=", 1))
		elif arg.begins_with("--max="): _max = int(arg.get_slice("=", 1))
		elif arg == "--dialogues": _dialogues = true
		elif arg == "--sans-images": _without_images = true
	_dir = ProjectSettings.globalize_path(out)
	DirAccess.make_dir_recursive_absolute(_dir)
	_journal = FileAccess.open(_dir + "/journal.txt", FileAccess.WRITE)
	_speed = speed
	Engine.time_scale = speed
	if not _without_images:
		RenderingServer.render_loop_enabled = false
	Engine.set_meta("qa", true)
	var boot: Node = (load("res://game/boot/boot.tscn") as PackedScene).instantiate()
	tree.node_added.connect(_on_added)
	tree.root.add_child(boot)
	var t := 0.0
	var polls := 0
	while is_instance_valid(boot) and t < 1500.0:
		await tree.create_timer(0.2, true, false, true).timeout
		t += 0.2 * speed
		_bot = boot.get("driver")
		polls += 1
		if polls % 50 == 0 and is_instance_valid(_bot):
			_say("HORLOGE %.1f pause=%s bot_mode=%s physique=%s pending=%s" % [
				t, tree.paused, _bot.process_mode, _bot.is_physics_processing(),
				not _pending.is_empty()])
		_poll(boot)
		if not _pending.is_empty():
			await _hold_line()
		var bot: Variant = boot.get("driver")
		if bot != null:
			bot.set("quit_on_finish", false)
		if bot != null and not bot.get("report").is_empty():
			_say("RAPPORT " + str(bot.get("report")))
			await _shot("fin")
			break
		if _n >= _max:
			break
	print("Parcours QA terminé : ", _n, " captures, ", t, " s de jeu")
	RenderingServer.render_loop_enabled = true
	tree.quit(0)


func _say(line: String) -> void:
	if _journal != null:
		_journal.store_line(line)
		_journal.flush()


func _poll(boot: Node) -> void:
	var place: Variant = boot.get("place")
	if place == null or not is_instance_valid(place):
		return
	var id: String = str(place.layout.id)
	if place.shots != null and place.shots.playing and place.shots.camera != null:
		var progress: float = place.shots._time / maxf(place.shots._duration, 0.01)
		var phase := 2 if progress >= 0.9 else (1 if progress >= 0.45 else 0)
		var key := "%s_%d" % [place.get_instance_id(), phase]
		if key != _travel_frame:
			_travel_frame = key
			_shot("voyage_%s_%d" % [id, phase])
	if id != _last_place:
		_last_place = id
		_say("%03d lieu %s" % [_n, id])
		_tree.create_timer(1.2, true, false, true).timeout.connect(func() -> void: _shot("lieu_" + id))
	var opening := place.get_node_or_null("Ouverture") as SceneOpening
	if opening != null and opening._shot >= 0:
		var half := opening._time >= float(opening.spec.plans[opening._shot].duree) * 0.5
		var key := "%s_%d_%s" % [opening.get_instance_id(), opening._shot, half]
		if key != _opening_frame:
			_opening_frame = key
			_shot("ouverture_%d_%s" % [opening._shot, "milieu" if half else "debut"])
	var story: StoryDirector = place.story
	var vision := _tree.root.get_node_or_null("VisionDuLac") as LakeVision
	if vision != null and not vision.restored:
		var mid := (float(LakeVision.BEATS[vision.beat]) + float(LakeVision.BEATS[vision.beat + 1])) * 0.5
		var key := "%s_%d" % [vision.get_instance_id(), vision.beat]
		if vision.time >= mid and key != _vision_frame:
			_vision_frame = key
			_shot("vision_lac_%d" % vision.beat)
	var performance := place.get_node_or_null("Interpretation") as ScenePerformance
	if performance != null and performance.playing and performance.beat >= 0:
		var shot: Dictionary = performance.spec.plans[performance.beat]
		var half := performance.beat_time >= float(shot.duree) * 0.5
		var key := "%s_%d_%s" % [performance.get_instance_id(), performance.beat, half]
		if key != _performance_frame:
			_performance_frame = key
			_shot("jeu_%s_%d_%s" % [performance.id, performance.beat, "milieu" if half else "debut"])
	if story != _last_story:
		_last_story = story
		story.line_presented.connect(_queue_line.bind(story))
		if _dialogues and story.is_playing() and story.runner.current_kind() in ["dit", "choix"]:
			_queue_line(story.runner.current(), story)
		_waiting_place = false
		if is_instance_valid(_bot) and _pending.is_empty():
			_bot.process_mode = Node.PROCESS_MODE_INHERIT
	if not _dialogues and story.panel != null and story.panel.is_visible_in_tree():
		var lbl := _panel_text(story.panel)
		if lbl != _last_text and not lbl.is_empty():
			_last_text = lbl
			_say("%03d dialogue : %s" % [_n, lbl.left(70)])
			_after_frames(45, "dialogue")
	var field := place.get_node_or_null("Rencontres") as EncounterField
	var fighting := field != null and field.busy and field.battle_scene != null
	if fighting:
		_fight_t += 0.2
		if not _last_fight or _fight_t > 6.0:
			_fight_t = 0.0
			_shot("combat")
	_last_fight = fighting


## Le bot attend : le texte peut être lu, sans confondre plusieurs répliques sur une capture.
func _hold_line() -> void:
	var line := _pending
	_pending = {}
	var was_paused := _tree.paused
	var story: Variant = line.story
	var ui_mode: int = -1
	if is_instance_valid(story) and story.layer != null:
		ui_mode = story.layer.process_mode
		story.layer.process_mode = Node.PROCESS_MODE_ALWAYS
	var visuals: Dictionary = {}
	if is_instance_valid(story):
		for node in [story.get_node_or_null("MiseEnScene"),
				story.get_parent().get_node_or_null("CameraScene")]:
			if node != null:
				visuals[node] = node.process_mode
				node.process_mode = Node.PROCESS_MODE_ALWAYS
		# Un rideau de sortie de combat doit finir, sinon il masque la réplique capturée.
		for layer in story.get_parent().find_children("*", "CanvasLayer", true, false):
			if layer is Curtain2D:
				visuals[layer] = layer.process_mode
				layer.process_mode = Node.PROCESS_MODE_ALWAYS
	# L'arrêt de marche doit atteindre le modèle avant de figer le monde : sinon les bras
	# restent dans la foulée précédente et le dialogue paraît joué en courant.
	await _tree.create_timer(0.25, true, false, true).timeout
	if is_instance_valid(story) and story.staging != null:
		for body: Dictionary in story.staging.bodies.values():
			var frame := body.get("frame") as Node
			if is_instance_valid(frame):
				visuals[frame] = frame.process_mode
				frame.process_mode = Node.PROCESS_MODE_ALWAYS
	# La lecture ne déplace pas les patrouilles pendant que le bot est arrêté.
	_tree.paused = true
	Engine.time_scale = 1.0
	await _tree.create_timer(1.3, true, false, true).timeout
	if is_instance_valid(story) and story.panel != null and story.panel.is_visible_in_tree():
		if not story.panel.is_waiting() and not story.choices.visible:
			story.panel.tap()
			await _tree.create_timer(0.3, true, false, true).timeout
		_lines += 1
		await _shot("dlg_%03d_%s" % [_lines, line.who])
		if not story.choices.visible and story.panel.visible:
			story.panel.tap()
	_tree.paused = was_paused
	for node in visuals:
		if is_instance_valid(node):
			node.process_mode = int(visuals[node])
	if ui_mode >= 0 and is_instance_valid(story):
		story.layer.process_mode = ui_mode
	Engine.time_scale = _speed
	if is_instance_valid(_bot) and _pending.is_empty() and not _waiting_place:
		_bot.process_mode = Node.PROCESS_MODE_INHERIT


## Le bot attend dès son ajout ou un voyage, avant le prochain sondage à 0,2 s.
func _on_added(node: Node) -> void:
	if not _dialogues:
		return
	if node is Place or node is Place2D:
		_waiting_place = true
		node.ready.connect(_prepare_field.bind(node), CONNECT_ONE_SHOT)
	elif node is BotDriver or node is Bot2D:
		_bot = node
	else:
		return
	if is_instance_valid(_bot):
		_bot.process_mode = Node.PROCESS_MODE_DISABLED


## Le premier dialogue peut lancer un combat avant le premier pas du bot.
func _prepare_field(place: Node) -> void:
	# Le robot relit ici les vrais plans ; les contrôles headless restent sans film.
	if place is Place and not _without_images:
		(place as Place).shots_enabled = DisplayServer.get_name() != "headless"
	var field := place.get_node_or_null("Rencontres") as EncounterField
	if field != null:
		field.autoplay = true


func _queue_line(step: Dictionary, story: StoryDirector) -> void:
	var who := str(step.get("dit", ""))
	_say("%03d réplique %s : %s" % [_n, who, str(step.get("texte", "")).left(90)])
	if _dialogues:
		if is_instance_valid(_bot):
			_bot.process_mode = Node.PROCESS_MODE_DISABLED
		_pending = {"story": story, "who": who if not who.is_empty() else "choix"}


func _after_frames(frames: int, tag: String) -> void:
	for i in frames:
		await _tree.process_frame
	await _shot(tag)


## Écrans noirs (fiches de chapitre, fondus) : ignorés.
func _is_black(img: Image) -> bool:
	# La bande de texte et le titre peuvent être lumineux devant un monde entièrement noir.
	# Échantillonner le décor, au-dessus du panneau et sous le titre.
	for y in [0.18, 0.30, 0.42, 0.54, 0.64]:
		for x in [0.10, 0.25, 0.40, 0.55, 0.70, 0.85]:
			var c := img.get_pixel(int(img.get_width() * x), int(img.get_height() * y))
			if c.r + c.g + c.b > 0.06:
				return false
	return true


func _shot(tag: String) -> void:
	if _without_images:
		return
	while _capturing:
		await capture_finished
	if _n >= _max:
		return
	_capturing = true
	var img: Image = await _render_image()
	var black := _is_black(img)
	if not black or tag.begins_with("dlg_") or tag.begins_with("jeu_") or tag.begins_with("vision_"):
		img.save_png("%s/%03d_%s.png" % [_dir, _n, tag])
		_n += 1
		if black:
			_say("CADRAGE_NOIR " + tag)
			print("CADRAGE_NOIR " + tag)
	_capturing = false
	capture_finished.emit()


## Horloge fixe conservée ; le GPU logiciel ne dessine que les images effectivement relues.
func _render_image() -> Image:
	RenderingServer.render_loop_enabled = true
	await RenderingServer.frame_post_draw
	var img: Image = _tree.root.get_texture().get_image()
	RenderingServer.render_loop_enabled = false
	return img


func _panel_text(node: Node) -> String:
	for c in node.find_children("*", "RichTextLabel", true, false):
		if (c as RichTextLabel).is_visible_in_tree() and not (c as RichTextLabel).get_parsed_text().strip_edges().is_empty():
			return (c as RichTextLabel).get_parsed_text()
	for c in node.find_children("*", "Label", true, false):
		if (c as Label).is_visible_in_tree() and (c as Label).text.length() > 12:
			return (c as Label).text
	return ""
