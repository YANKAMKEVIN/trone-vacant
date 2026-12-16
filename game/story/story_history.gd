class_name StoryHistory
extends Control
## Historique des dix dernières répliques (appui long sur le panneau de dialogue). Un panneau
## NUIT au centre ; toucher n'importe où le ferme.

signal closed

var _list: VBoxContainer
var _box: PanelContainer


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var veil := ColorRect.new()
	veil.color = Color(0, 0, 0, 0.45)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(veil)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_box = PanelContainer.new()
	_box.add_theme_stylebox_override("panel", UiStyle.panel("NUIT_FORTE"))
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_box)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	_box.add_child(_list)
	visible = false


## Montre les entrées de [param log] ; [param names] = Callable(id) -> nom affiché.
func open(log: StoryLog, names: Callable) -> void:
	for child in _list.get_children():
		child.queue_free()
	for entry in log.entries:
		var speaker := str(entry.qui)
		var who := "KAMÉ ›" if speaker.is_empty() else str(names.call(speaker)).to_upper()
		var told := StageDirection.covers(str(entry.texte))
		var line := UiStyle.label(str(entry.texte) if told else "%s   %s" % [who, entry.texte], "texte",
			"legende" if speaker.is_empty() or told else "")
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_list.add_child(line)
	var screen := get_viewport_rect().size
	position = Vector2.ZERO
	size = screen
	var width := screen.x * UiTokens.size("dialogue_largeur")
	_box.custom_minimum_size.x = width
	_box.reset_size()
	_box.position = Vector2((screen.x - width) / 2.0, UiTokens.size("marge_ecran"))
	visible = true


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		accept_event()
		visible = false
		closed.emit()


## Manette ou clavier : A, B ou Y referment.
func _unhandled_input(event: InputEvent) -> void:
	if not visible or event.is_echo():
		return
	for action in ["ui_accept", "ui_cancel", "interact", "historique"]:
		if event.is_action_pressed(action):
			get_viewport().set_input_as_handled()
			visible = false
			closed.emit()
			return
