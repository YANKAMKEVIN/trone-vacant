class_name PracticeScreen
extends Control
## Arène indépendante du monde et de la partie, utilisable même depuis un menu en pause.

signal closed
var painted: bool = false
var _painting: TextureRect
var scene: BattleScene
var viewport: SubViewport
var _holder: SubViewportContainer
var current: String = ""
var _root: Control
var _menu_scroll: ScrollContainer
var _menu: VBoxContainer
var _bar: PanelContainer
var _tip: Label
var _report: Label
var _previous_disable_3d: bool = false
var coach := PracticeCoach.new()
var exercise_buttons: Dictionary = {}
var _next: Button


func _ready() -> void:
	painted = painted or OS.has_feature("deux_d") or get_tree().get_first_node_in_group("edition_2d") != null
	# Parcourable à la manette ([PadNavigator]).
	PadNavigator.screen_root(self)
	process_mode = Node.PROCESS_MODE_ALWAYS
	_previous_disable_3d = get_viewport().disable_3d
	get_viewport().disable_3d = true
	var layer := CanvasLayer.new()
	layer.layer = 50
	add_child(layer)
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(_root)
	var background := ColorRect.new()
	background.color = UiTokens.color("PRATIQUE_FOND")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(background)
	if painted:
		_painting = TextureRect.new()
		_painting.texture = load("res://assets/deux_d/combat/cour_armes.webp")
		_painting.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_painting.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_painting.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_root.add_child(_painting)
		Ambience2D.attach_backdrop(_painting, "cour_armes")
		_painting.hide()
	var holder := SubViewportContainer.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.stretch = true
	_root.add_child(holder)
	_holder = holder
	_holder.hide()
	viewport = SubViewport.new()
	viewport.size = Vector2i(get_viewport_rect().size)
	viewport.transparent_bg = painted
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	holder.add_child(viewport)
	_menu = VBoxContainer.new()
	var width := UiTokens.size("pratique_largeur")
	_menu.position = Vector2((_root.get_viewport_rect().size.x - width) * 0.5,
		UiTokens.size("marge_ecran"))
	_menu.custom_minimum_size.x = width
	_menu.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	_menu_scroll = ScrollContainer.new()
	_menu_scroll.position = _menu.position
	_menu_scroll.size = Vector2(width, _root.get_viewport_rect().size.y - 2.0*UiTokens.size("marge_ecran"))
	_menu_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_root.add_child(_menu_scroll)
	_menu.position = Vector2.ZERO
	_menu.custom_minimum_size.x = width - UiTokens.size("espacement")
	_menu_scroll.add_child(_menu)
	var d := PracticeCatalog.data()
	_menu.add_child(UiStyle.label(str(d.titre), "titre"))
	var safe := UiStyle.label(str(d.sans_risque), "legende")
	safe.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_menu.add_child(safe)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", int(UiTokens.size("espacement")))
	grid.add_theme_constant_override("v_separation", int(UiTokens.size("espacement")))
	_menu.add_child(grid)
	for id: String in d.scenarios:
		if d.scenarios[id].get("conduit", false) and not painted:
			continue
		var button := UiStyle.button(str(d.scenarios[id].nom))
		button.pressed.connect(start.bind(id))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(button)
		exercise_buttons[id] = button
	var leave := UiStyle.button(str(d.quitter))
	leave.pressed.connect(close)
	_menu.add_child(leave)
	# Une seule bande basse de 170 px : aide à gauche sur fond sombre, commandes à droite.
	_bar = PanelContainer.new()
	_bar.name = "Bandeau"
	_bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_bar.offset_left = UiTokens.size("marge_ecran")
	_bar.offset_right = -UiTokens.size("marge_ecran")
	_bar.offset_top = UiTokens.size("espacement")
	_bar.offset_bottom = UiTokens.size("pratique_bandeau")
	_bar.add_theme_stylebox_override("panel", CombatUi.panel())
	_root.add_child(_bar)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	_bar.add_child(row)
	var texts := VBoxContainer.new()
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(texts)
	_tip = UiStyle.label("", "legende")
	_tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CombatUi.readable(_tip)
	texts.add_child(_tip)
	_report = UiStyle.label(str(d.sans_risque), "legende")
	_report.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CombatUi.readable(_report)
	texts.add_child(_report)
	var buttons := HBoxContainer.new()
	buttons.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(buttons)
	_next = CombatUi.button(ReactionFeedback.text("suivant"))
	_next.pressed.connect(func() -> void: start(_next_id()))
	buttons.add_child(_next)
	_next.hide()
	for key in ["reessayer", "choisir", "quitter"]:
		var button := CombatUi.button(str(d[key]))
		button.pressed.connect(close if key == "quitter" else
			(show_menu if key == "choisir" else retry))
		buttons.add_child(button)
	_bar.visible = false


func start(id: String) -> void:
	_stop()
	current = id
	coach.start(id)
	var spec: Dictionary = PracticeCatalog.data().scenarios[id]
	scene = BattleScene.create(String(spec.base), 33)
	scene.battle = Battle.create(PracticeCatalog.make(id), "pratique", 33)
	if painted:
		var stage := BattleStage2D.new()
		stage.frame_for(MapLayout2D.load_place("cour_armes").data.fond_combat)
		stage.speed = scene.stage.speed
		stage.reduced_motion = scene.stage.reduced_motion
		scene.stage.free()
		scene.stage = stage
		_painting.show()
	scene.battle.momentum.configure({}, true)
	scene.ai = BattleAI.new(scene.battle, 33 * 7919 + 1)
	scene.practice_mode = true
	scene.practice_defend = bool(spec.get("automatique", false))
	scene.defense_mode = "normale" if scene.defense_mode == "auto" else scene.defense_mode
	scene.finished.connect(_finish)
	viewport.add_child(scene)
	if painted:
		scene.director.cam.reduced_motion = true
	scene.attack_view.judged.connect(_observe)
	scene.defense_view.judged.connect(_observe)
	scene.hud.practice = true
	scene.hud.order_bar.hide()
	scene.hud.get_node("Vitesse").hide()
	_holder.show()
	_menu_scroll.hide()
	_bar.show()
	_tip.text = Manette.fill(str(spec.get("aide_manette", spec.aide))) if Manette.is_pad() else str(spec.aide)
	_report.text = str(spec.get("pret", PracticeCatalog.data().sans_risque))
	_next.visible = coach.completed.has(id) and not _next_id().is_empty()


func retry() -> void:
	if not current.is_empty():
		start(current)


func show_menu() -> void:
	_stop()
	_bar.hide()
	_holder.hide()
	if _painting != null:
		_painting.hide()
	_menu_scroll.show()
	Audio.resume_place()


func close() -> void:
	_stop()
	Audio.resume_place()
	closed.emit()
	queue_free()


func _stop() -> void:
	if is_instance_valid(scene):
		# Retire immédiatement l'ancien monde avant de créer le suivant.
		viewport.remove_child(scene)
		scene.queue_free()
	scene = null


func _process(_delta: float) -> void:
	if not is_instance_valid(scene):
		return
	_bar.visible = not scene.attack_view.visible and not scene.defense_view.visible


func _observe(judged: Dictionary) -> void:
	coach.observe(judged)
	_report.text = coach.report()
	_next.visible = coach.completed.has(current) and not _next_id().is_empty()
	_refresh_buttons()


func _finish(results: Dictionary) -> void:
	coach.finish(results)
	_report.text = ReactionFeedback.text("bilan").replace("{succes}", str(coach.successes)) \
		.replace("{total}", str(coach.attempts))
	if coach.completed.has(current):
		_report.text += " · " + ReactionFeedback.text("acquis")
	_next.visible = coach.completed.has(current) and not _next_id().is_empty()
	if results.has("tactique"):
		_report.text = preload("res://game/battle/tactical_readability.gd").summary(
			scene.battle, results.tactique)
	_refresh_buttons()


func _refresh_buttons() -> void:
	for id: String in exercise_buttons:
		var label := String(PracticeCatalog.data().scenarios[id].nom)
		if coach.completed.has(id):
			label += " · " + ReactionFeedback.text("acquis")
		(exercise_buttons[id] as Button).text = label.to_upper()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu"):
		get_viewport().set_input_as_handled()
		close()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_inside_tree():
		close()


func _exit_tree() -> void:
	# Le monde couvert par l’arène n’a pas à être rendu une seconde fois.
	get_viewport().disable_3d = _previous_disable_3d


func _next_id() -> String:
	var ids: Array = PracticeCatalog.data().scenarios.keys()
	for index in range(ids.find(current) + 1, ids.size()):
		if exercise_buttons.has(ids[index]):
			return String(ids[index])
	return ""
