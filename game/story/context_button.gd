class_name ContextButton
extends Control
## Bouton contextuel de la bible UI/UX : rond de 168 px en bas à droite, à 64 px des bords ;
## il apparaît par un fondu de 150 ms seulement près d'un élément utile, et son verbe dit ce qui
## va se passer (PARLER, EXAMINER…). Contour TURQUOISE, disque NUIT, verbe en Barlow Bold.
## À la manette, A (action `interact`) le presse et son bouton est dessiné sur le bord ([PadGlyph]).

signal pressed

var verb: String = ""
var _label: Label
var _tween: Tween
var _shown: bool = false


func _ready() -> void:
	var diameter := UiTokens.size("bouton_action")
	custom_minimum_size = Vector2(diameter, diameter)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_STOP
	_label = UiStyle.label("", "bouton")
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override("font_size", int(UiTokens.font_size("legende") * 1.1))
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)
	_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modulate.a = 0.0
	visible = false
	_fit()
	get_viewport().size_changed.connect(_fit)
	Manette.device_changed.connect(func(_kind: String) -> void: queue_redraw())


func _fit() -> void:
	var screen := get_viewport_rect().size
	var margin := UiTokens.size("marge_ecran")
	position = screen - size - Vector2(margin, margin)


## Montre le bouton avec [param word] ("" le cache).
func offer(word: String) -> void:
	var show := not word.is_empty()
	if show:
		verb = word
		_label.text = VerbLabels.text(word)
	if show == _shown:
		return
	_shown = show
	if _tween != null:
		_tween.kill()
	visible = true
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 1.0 if show else 0.0, UiTokens.duration("contextuel_fondu"))
	if not show:
		_tween.tween_callback(func() -> void: visible = false)


func is_offered() -> bool:
	return _shown


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed and _shown:
		accept_event()
		UiStyle.vibrate("toucher")
		pressed.emit()


## A de la manette (ou E, Espace au clavier) : le même geste que le toucher.
func _unhandled_input(event: InputEvent) -> void:
	if _shown and is_visible_in_tree() and event.is_action_pressed("interact") and not event.is_echo():
		get_viewport().set_input_as_handled()
		pressed.emit()


func _draw() -> void:
	var center := size / 2.0
	var radius := size.x / 2.0
	draw_circle(center, radius - 2.0, UiTokens.color("NUIT_FORTE"))
	draw_arc(center, radius - 4.0, 0.0, TAU, 72, UiTokens.color("LUEUR"), 8.0, true)
	draw_arc(center, radius - 4.0, 0.0, TAU, 72, UiTokens.color("TURQUOISE"), UiTokens.size("filet") * 2.0, true)
	if Manette.is_pad():
		PadGlyph.draw(self, center + Vector2(-radius, -radius) * 0.72, radius * 0.26, Manette.glyph("interact"))
