class_name StoryHistory
extends Control
## Historique des dernières répliques (bouton HISTORIQUE ou appui long sur le panneau de
## dialogue). Un panneau NUIT au centre, qui défile au doigt quand il dépasse l'écran ; un
## toucher bref n'importe où le ferme (un glissé fait défiler sans fermer).

signal closed

## Un toucher qui bouge de plus que cela (px) est un glissé : il fait défiler [D].
const DRAG_PX: float = 24.0

var _list: VBoxContainer
var _box: PanelContainer
var _scroll: ScrollContainer
var _press_at: Vector2 = Vector2.ZERO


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
	_scroll = ScrollContainer.new()
	_scroll.name = "Defilement"
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	_box.add_child(_scroll)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	_list.mouse_filter = Control.MOUSE_FILTER_PASS
	_scroll.add_child(_list)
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
		line.add_theme_font_size_override("font_size", UiTokens.reading_size("legende" if told else "dialogue"))
		line.mouse_filter = Control.MOUSE_FILTER_PASS
		line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_list.add_child(line)
	var screen := get_viewport_rect().size
	position = Vector2.ZERO
	size = screen
	var width := screen.x * UiTokens.size("dialogue_largeur")
	var margin := UiTokens.size("marge_ecran")
	var inner := width - UiTokens.size("marge_interne") * 2.0
	_list.custom_minimum_size.x = inner
	_scroll.custom_minimum_size = Vector2(inner, minf(_list.get_combined_minimum_size().y, screen.y - margin * 2.0 - 64.0))
	_box.custom_minimum_size.x = width
	_box.reset_size()
	_box.position = Vector2((screen.x - width) / 2.0, margin)
	_scroll.scroll_vertical = 1_000_000  # les plus récentes d'abord à l'œil : on arrive en bas
	visible = true


func _gui_input(event: InputEvent) -> void:
	if not event is InputEventScreenTouch:
		return
	var touch := event as InputEventScreenTouch
	if touch.pressed:
		_press_at = touch.position
		return
	accept_event()
	if touch.position.distance_to(_press_at) < DRAG_PX:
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
