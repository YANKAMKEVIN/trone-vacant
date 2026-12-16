extends RefCounted

signal capture_finished
## Corps de qa_parcours.gd (chargé après les autoloads).

var _capturing: bool = false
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
var _speed: float = 3.0
var _duree: float = 1500.0
var _pas: float = 6.0
var _dialogues: bool = false
var _without_images: bool = false
var _holding: bool = false
var _pending: Dictionary = {}
var _lines: int = 0


func run(tree: SceneTree) -> void:
	_tree = tree
	var out := "res://build/qa/parcours"
	var speed := 3.0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--sortie="): out = arg.get_slice("=", 1)
		elif arg.begins_with("--vitesse="): speed = float(arg.get_slice("=", 1))
		elif arg.begins_with("--max="): _max = int(arg.get_slice("=", 1))
		elif arg.begins_with("--duree="): _duree = float(arg.get_slice("=", 1))
		elif arg.begins_with("--pas-combat="): _pas = float(arg.get_slice("=", 1))
		elif arg == "--dialogues": _dialogues = true
		elif arg == "--sans-images": _without_images = true
	_speed = speed
	_dir = ProjectSettings.globalize_path(out)
	DirAccess.make_dir_recursive_absolute(_dir)
	Engine.time_scale = speed
	var boot: Node = (load("res://game/deux_d/boot_2d.tscn") as PackedScene).instantiate()
	tree.node_added.connect(_on_added)
	tree.root.add_child(boot)
	_journal = FileAccess.open(_dir + "/journal.txt", FileAccess.WRITE)
	var t := 0.0
	while is_instance_valid(boot) and t < _duree:
		await tree.create_timer(0.2, true, false, true).timeout
		t += 0.2 * speed
		if _holding:
			continue
		_bot = boot.get("bot")
		_poll(boot)
		if not _pending.is_empty():
			await _hold_line()
		var bot: Variant = boot.get("bot")
		if bot != null and bot.get("done") == true:
			await _shot("fin")
			break
		if _n >= _max:
			break
	print("Parcours QA terminé : ", _n, " captures, ", t, " s de jeu")
	tree.quit(0)


## Journal écrit au fil de l'eau : le bot ferme le jeu lui-même à la fin du parcours.
func _say(line: String) -> void:
	_journal.store_line(line)
	_journal.flush()


func _poll(boot: Node) -> void:
	var place: Variant = boot.get("place")
	if place == null or not is_instance_valid(place):
		return
	var id: String = str(place.layout.id)
	if id != _last_place:
		_last_place = id
		_say("%03d lieu %s" % [_n, id])
		_tree.create_timer(1.2, true, false, true).timeout.connect(func() -> void: _shot("lieu_" + id))
	var story: StoryDirector = place.story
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
	var field := place.get_node_or_null("Rencontres") as EncounterField2D
	var fighting := field != null and field.busy and field.battle_scene != null
	if fighting:
		_fight_t += 0.2
		if not _last_fight or _fight_t > _pas:
			_fight_t = 0.0
			_shot("combat")
	_last_fight = fighting


## Ralentit le bot sur une réplique : boîte écrite en entier, portrait entré, puis capture.
func _hold_line() -> void:
	var line := _pending
	_pending = {}
	_holding = true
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
	# La lecture ne déplace pas les patrouilles pendant que le bot est arrêté.
	_tree.paused = true
	Engine.time_scale = 1.0
	await _tree.create_timer(1.3, true, false, true).timeout
	if is_instance_valid(story) and story.panel != null and story.panel.is_visible_in_tree():
		if not story.panel.is_waiting() and not story.choices.visible:
			story.panel.tap()  # achève la page
			await _tree.create_timer(0.3, true, false, true).timeout
		_lines += 1
		await _shot("dlg_%03d_%s" % [_lines, line.who])
		# Un seul toucher pour avancer : le double toucher du bot sur une page déjà écrite
		# toucherait la boîte cachée d'une étape « combat » et sauterait le combat.
		if not story.choices.visible and story.panel.visible:
			story.panel.tap()
	_tree.paused = was_paused
	for node in visuals:
		if is_instance_valid(node):
			node.process_mode = int(visuals[node])
	if ui_mode >= 0 and is_instance_valid(story):
		story.layer.process_mode = ui_mode
	Engine.time_scale = _speed
	# Réplique suivante déjà montrée par le toucher : le bot reste arrêté jusqu'à sa capture.
	if is_instance_valid(_bot) and _pending.is_empty() and not _waiting_place:
		_bot.process_mode = Node.PROCESS_MODE_INHERIT
	_holding = false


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
	var field := place.get_node_or_null("Rencontres") as EncounterField2D
	if field != null:
		field.autoplay = true
		field.bot_defense = "parade"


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
	for k in 12:
		var c := img.get_pixel(int(img.get_width() * (0.1 + 0.07 * k)), int(img.get_height() * (0.2 + 0.05 * k)))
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
	if not _is_black(img):
		img.save_png("%s/%03d_%s.png" % [_dir, _n, tag])
		_n += 1
	_capturing = false
	capture_finished.emit()


## La logique du panneau peut être complète avant que sa dernière lettre soit dessinée.
func _render_image() -> Image:
	await RenderingServer.frame_post_draw
	return _tree.root.get_texture().get_image()


func _panel_text(node: Node) -> String:
	for c in node.find_children("*", "RichTextLabel", true, false):
		if (c as RichTextLabel).is_visible_in_tree() and not (c as RichTextLabel).get_parsed_text().strip_edges().is_empty():
			return (c as RichTextLabel).get_parsed_text()
	for c in node.find_children("*", "Label", true, false):
		if (c as Label).is_visible_in_tree() and (c as Label).text.length() > 12:
			return (c as Label).text
	return ""
