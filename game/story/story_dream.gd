class_name StoryDream
extends Control
## Rêve partagé et fragment de mémoire (dossier 02 ; vision.md : « une silhouette dans la
## lumière, une voix lointaine, la moitié de clé qui brille ») : étape
## `{"evenement": "reve", "lignes": ["…"], "voix": "fatou", "fragment": 1}`.
##
## L'écran passe à la nuit bleu-violet des rêves, des lucioles dérivent, chaque ligne s'écrit au
## centre puis s'efface ; un toucher passe à la suivante. « voix » grave un nom au-dessus des
## lignes (jamais le visage de quelqu'un : aucun personnage n'est montré). Valeurs [D].

signal done

const FADE_S: float = 0.9
const LINE_S: float = 2.6
const FIREFLIES: int = 28
const BACKDROP: Color = Color("1b1838")
const FIREFLY: Color = Color("e2c27a")

var shade: ColorRect
## Calque des lucioles, entre le fond et le texte.
var sky: Control
var speaker: Label
var line: Label
var _flies: Array[Dictionary] = []
var _skip: bool = false
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	shade = ColorRect.new()
	shade.color = BACKDROP
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	sky = Control.new()
	sky.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sky.draw.connect(_draw_flies)
	add_child(sky)
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(box)
	speaker = UiStyle.label("", "locuteur", "locuteur")
	speaker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	speaker.add_theme_color_override("font_color", UiTokens.color("OR"))
	box.add_child(speaker)
	line = UiStyle.label("", "texte", "dialogue")
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.custom_minimum_size = Vector2(1200, 0)
	line.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(line)
	modulate.a = 0.0
	visible = false
	_rng.seed = 7


## Joue les lignes du rêve, puis émet [signal done].
func play(lines: Array, voice: String = "") -> void:
	speaker.text = voice.to_upper()
	speaker.visible = not voice.is_empty()
	line.text = ""
	_seed_flies()
	visible = true
	var fade := create_tween()
	fade.tween_property(self, "modulate:a", 1.0, FADE_S)
	await fade.finished
	for text: Variant in lines:
		line.text = str(text)
		line.visible_ratio = 0.0
		var write := create_tween()
		write.tween_property(line, "visible_ratio", 1.0, 0.6)
		_skip = false
		var left := LINE_S
		while left > 0.0 and not _skip:
			await get_tree().process_frame
			left -= get_process_delta_time()
	var out := create_tween()
	out.tween_property(self, "modulate:a", 0.0, FADE_S)
	await out.finished
	visible = false
	done.emit()


func is_showing() -> bool:
	return visible


## Passe à la ligne suivante (un toucher, ou le bot et les tests).
func skip() -> void:
	_skip = true


func _gui_input(event: InputEvent) -> void:
	if (event is InputEventScreenTouch and event.pressed) \
			or (event is InputEventMouseButton and event.pressed):
		skip()
		accept_event()


## A de la manette (ou E, Espace) : comme un toucher.
func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and not event.is_echo() \
			and (event.is_action_pressed("interact") or event.is_action_pressed("ui_accept")):
		get_viewport().set_input_as_handled()
		skip()


func _seed_flies() -> void:
	_flies.clear()
	for i in FIREFLIES:
		_flies.append({"p": Vector2(_rng.randf(), _rng.randf()), "v": Vector2(_rng.randf_range(-0.01, 0.01),
			_rng.randf_range(-0.02, -0.004)), "phase": _rng.randf() * TAU})


func _process(delta: float) -> void:
	if not visible:
		return
	for f in _flies:
		f.p += f.v * delta
		f.p = Vector2(fposmod(f.p.x, 1.0), fposmod(f.p.y, 1.0))
		f.phase += delta * 2.0
	sky.queue_redraw()


func _draw_flies() -> void:
	for f in _flies:
		var glow := 0.35 + 0.65 * (0.5 + 0.5 * sin(float(f.phase)))
		var at := Vector2(f.p.x * sky.size.x, f.p.y * sky.size.y)
		sky.draw_circle(at, 22.0, Color(FIREFLY, 0.10 * glow))
		sky.draw_circle(at, 6.0, Color(FIREFLY, 0.85 * glow))
