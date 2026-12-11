class_name PracticeScreen
extends Control
## Arène indépendante du monde et de la partie, utilisable même depuis un menu en pause.

signal closed
var scene: BattleScene
var viewport: SubViewport
var _holder: SubViewportContainer
var current: String = ""
var _root: Control
var _menu: VBoxContainer
var _bar: VBoxContainer
var _tip: Label
var _report: Label
var _previous_disable_3d: bool = false
var _recorded: int = 0
var _success: int = 0
var _attempts: int = 0


func _ready() -> void:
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
	var holder := SubViewportContainer.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.stretch = true
	_root.add_child(holder)
	_holder = holder
	_holder.hide()
	viewport = SubViewport.new()
	viewport.size = Vector2i(get_viewport_rect().size)
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	holder.add_child(viewport)
	_menu = VBoxContainer.new()
	var width := UiTokens.size("pratique_largeur")
	_menu.position = Vector2((_root.get_viewport_rect().size.x - width) * 0.5,
		UiTokens.size("marge_ecran"))
	_menu.custom_minimum_size.x = width
	_menu.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	_root.add_child(_menu)
	var d := PracticeCatalog.data()
	_menu.add_child(UiStyle.label(str(d.titre), "titre"))
	var safe := UiStyle.label(str(d.sans_risque), "legende")
	safe.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_menu.add_child(safe)
	for id: String in d.scenarios:
		var button := UiStyle.button(str(d.scenarios[id].nom))
		button.pressed.connect(start.bind(id))
		_menu.add_child(button)
	var leave := UiStyle.button(str(d.quitter))
	leave.pressed.connect(close)
	_menu.add_child(leave)
	_bar = VBoxContainer.new()
	_bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_bar.offset_left = UiTokens.size("marge_ecran")
	_bar.offset_right = -UiTokens.size("marge_ecran")
	_bar.offset_top = UiTokens.size("marge_ecran")
	_bar.offset_bottom = UiTokens.size("pratique_bandeau")
	_root.add_child(_bar)
	_tip = UiStyle.label("", "legende")
	_tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CombatUi.readable(_tip)
	_bar.add_child(_tip)
	_report = UiStyle.label(str(d.sans_risque), "legende")
	CombatUi.readable(_report)
	_bar.add_child(_report)
	var buttons := HBoxContainer.new()
	_bar.add_child(buttons)
	for key in ["reessayer", "choisir", "quitter"]:
		var button := UiStyle.button(str(d[key]))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(close if key == "quitter" else
			(show_menu if key == "choisir" else retry))
		buttons.add_child(button)
	_bar.visible = false


func start(id: String) -> void:
	_stop()
	current = id
	var spec: Dictionary = PracticeCatalog.data().scenarios[id]
	scene = BattleScene.create(String(spec.base), 33)
	scene.battle = Battle.create(PracticeCatalog.make(id), "pratique", 33)
	scene.battle.momentum.configure()
	scene.ai = BattleAI.new(scene.battle, 33 * 7919 + 1)
	scene.practice_mode = true
	scene.practice_defend = bool(spec.get("automatique", false))
	scene.defense_mode = "normale" if scene.defense_mode == "auto" else scene.defense_mode
	scene.finished.connect(func(_results: Dictionary) -> void:
		_report.text = str(PracticeCatalog.data().bilan))
	viewport.add_child(scene)
	scene.hud.practice = true
	scene.hud.order_bar.hide()
	scene.hud.get_node("Vitesse").hide()
	_holder.show()
	_menu.hide()
	_bar.show()
	_tip.text = str(spec.aide)
	_report.text = str(PracticeCatalog.data().sans_risque)
	_recorded = 0
	_success = 0
	_attempts = 0


func retry() -> void:
	if not current.is_empty():
		start(current)


func show_menu() -> void:
	_stop()
	_bar.hide()
	_holder.hide()
	_menu.show()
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
	if scene.battle.outcome != "":
		return
	while _recorded < scene.battle.log.size():
		var action: Dictionary = scene.battle.log[_recorded]
		_recorded += 1
		var grades := String(action.get("timing", action.get("defense", "")))
		if grades.is_empty():
			continue
		for grade in grades.split(","):
			_attempts += 1
			if grade in ["parfait", "bien", "parade", "parade_parfaite", "esquive", "saut"]:
				_success += 1
		_report.text = str(PracticeCatalog.data().resultats).replace("{succes}", str(_success)) \
			.replace("{total}", str(_attempts))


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
