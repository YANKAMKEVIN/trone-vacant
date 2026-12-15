class_name MotionPlayer
extends Control
## Joue une cinématique en motion design ([MotionReel], `data/cinematiques/<id>.json`) :
## tableaux peints en plein écran qui glissent et se fondent, poussière dorée, voile bas pour
## le texte, lignes de récit écrites mot à mot (chaque mot monte et s'éclaire), puis le titre
## gravé. Un toucher écrit d'un coup la ligne en cours, puis passe à la suite ; il montre aussi PASSER en haut à droite ; le toucher de PASSER
## achève la cinématique en fondu. Les images se chargent une par une en arrière-plan (au
## plus trois en mémoire : le budget du S21).

signal finished

## Montée d'un mot qui apparaît, en pixels de référence [D].
const WORD_RISE_PX: float = 18.0
## PASSER reste visible ce temps après le dernier toucher [D].
const SKIP_SHOWN_S: float = 3.0
const SKIP_FADE_S: float = 0.4
## Poussière dorée : nombre de grains [D] (léger pour le S21).
const DUST_AMOUNT: int = 36

var reel: MotionReel
## Temps écoulé (s) ; [method seek] le pose (captures, tests).
var time: float = 0.0
var playing: bool = true
var done: bool = false

var _black: ColorRect
var _layers: Array[TextureRect] = []
var _textures: Dictionary = {}
var _requested: Dictionary = {}
var _veil: TextureRect
var _vignette: TextureRect
var _dust: CPUParticles2D
var _caption: VBoxContainer
var _line_rows: Array[HBoxContainer] = []
var _shown_lines: PackedStringArray = []
var _title: VBoxContainer
## Carte du voyage et cartons gravés ([MotionMap], [MotionCardView]).
var map_view: MotionMap
var card_view: MotionCardView
var skip_button: Button
var _skip_timer: float = 0.0
var _closing: bool = false


static func create(motion: MotionReel) -> MotionPlayer:
	var p := MotionPlayer.new()
	p.name = "Cinematique_" + motion.id
	p.reel = motion
	return p


func _ready() -> void:
	position = Vector2.ZERO
	mouse_filter = Control.MOUSE_FILTER_STOP
	_black = ColorRect.new()
	_black.color = Color.BLACK
	_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_black)
	for i in 2:
		var layer := TextureRect.new()
		layer.name = "Tableau%d" % i
		layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		layer.stretch_mode = TextureRect.STRETCH_SCALE
		layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.visible = false
		add_child(layer)
		_layers.append(layer)
	map_view = MotionMap.new()
	map_view.name = "Carte"
	add_child(map_view)
	_vignette = _gradient_rect("Vignette", true)
	add_child(_vignette)
	_dust = _make_dust()
	add_child(_dust)
	_veil = _gradient_rect("VoileBas", false)
	add_child(_veil)
	_caption = VBoxContainer.new()
	_caption.name = "Recit"
	_caption.alignment = BoxContainer.ALIGNMENT_END
	_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_caption)
	card_view = MotionCardView.new()
	card_view.name = "Cartons"
	add_child(card_view)
	_title = _make_title()
	add_child(_title)
	skip_button = UiStyle.button(I18n.t("Passer"))
	skip_button.name = "Passer"
	skip_button.modulate.a = 0.0
	skip_button.visible = false
	skip_button.pressed.connect(skip)
	add_child(skip_button)
	get_viewport().size_changed.connect(_layout)
	_layout()
	# Par le chemin du nœud : le lecteur sert aussi aux scripts d'outil, sans autoloads compilés.
	var audio := get_node_or_null("/root/Audio")
	if audio != null and not reel.music.is_empty():
		audio.play_music(reel.music)
	_apply(reel.frame(time))


func _process(delta: float) -> void:
	if _skip_timer > 0.0:
		_skip_timer -= delta
		skip_button.modulate.a = clampf(_skip_timer / SKIP_FADE_S, 0.0, 1.0)
		skip_button.visible = _skip_timer > 0.0
	if not playing or done:
		return
	time += delta
	var f := reel.frame(time)
	_apply(f)
	if f.fini:
		_finish()


## Pose la cinématique à [param t] secondes (sans rien jouer de plus).
func seek(t: float) -> void:
	time = maxf(0.0, t)
	_apply(reel.frame(time))


## Montre PASSER (au toucher, au clic ou à une touche).
func _gui_input(event: InputEvent) -> void:
	if (event is InputEventScreenTouch and event.pressed) or (event is InputEventMouseButton and event.pressed):
		reveal_skip()
		tap()
		accept_event()


## Un bouton de manette : comme une touche (A ou B passe une fois PASSER montré).
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventJoypadButton:
		_unhandled_key_input(event)


func _unhandled_key_input(event: InputEvent) -> void:
	if event.pressed and not event.is_echo():
		if skip_button.visible and (event.is_action("ui_accept") or event.is_action("ui_cancel")):
			skip()
		else:
			reveal_skip()
		get_viewport().set_input_as_handled()


## Toucher : écrit d'un coup la ligne en cours, puis passe à la suite (ligne, tableau, titre).
func tap() -> void:
	if done or _closing or not playing:
		return
	seek(reel.tap_target(time))


func reveal_skip() -> void:
	if done or _closing:
		return
	_skip_timer = SKIP_SHOWN_S
	skip_button.visible = true
	skip_button.modulate.a = 1.0


## Achève la cinématique en fondu au noir (PASSER).
func skip() -> void:
	if done or _closing:
		return
	_closing = true
	playing = false
	_skip_timer = 0.0
	skip_button.visible = false
	var tween := create_tween()
	tween.tween_property(self, "modulate", Color(0, 0, 0, 1), SKIP_FADE_S)
	await tween.finished
	_finish()


func _finish() -> void:
	if done:
		return
	done = true
	playing = false
	finished.emit()


func _apply(f: Dictionary) -> void:
	var view := size if size != Vector2.ZERO else get_viewport_rect().size
	var plans: Array = f.plans
	for i in _layers.size():
		var layer := _layers[i]
		if i >= plans.size():
			layer.visible = false
			continue
		var p: Dictionary = plans[i]
		layer.texture = _texture(str(p.image))
		layer.visible = layer.texture != null and float(p.alpha) > 0.0
		layer.modulate.a = float(p.alpha)
		var cover := _cover(view, layer.texture)
		var scaled := cover * float(p.zoom)
		var off: Vector2 = p.offset
		layer.size = scaled
		layer.position = (view - scaled) * 0.5 + Vector2(off.x * view.x, off.y * view.y)
	if not plans.is_empty():
		_prefetch(int((plans[plans.size() - 1] as Dictionary).index) + 1)
	_dust.emitting = not plans.is_empty()
	var cards: Array = f.get("cartons", [])
	map_view.apply(f.get("carte", {}), view, 0.0 if cards.is_empty() else float(cards[0].alpha))
	card_view.apply(cards, view)
	_apply_lines(f.lignes)
	_title.modulate.a = float(f.titre)
	_title.visible = float(f.titre) > 0.0


## Taille qui couvre tout l'écran en gardant les proportions du tableau.
static func _cover(view: Vector2, tex: Texture2D) -> Vector2:
	if tex == null or tex.get_height() == 0:
		return view
	var aspect := float(tex.get_width()) / float(tex.get_height())
	if view.x / maxf(1.0, view.y) > aspect:
		return Vector2(view.x, view.x / aspect)
	return Vector2(view.y * aspect, view.y)


func _apply_lines(lines: Array) -> void:
	var texts := PackedStringArray()
	for l: Dictionary in lines:
		texts.append(str(l.texte))
	if texts != _shown_lines:
		_shown_lines = texts
		for row in _line_rows:
			row.queue_free()
		_line_rows.clear()
		for l: Dictionary in lines:
			_line_rows.append(_make_row(str(l.texte)))
	for i in mini(lines.size(), _line_rows.size()):
		var l: Dictionary = lines[i]
		var row := _line_rows[i]
		row.modulate.a = float(l.alpha)
		var progress: PackedFloat32Array = l.mots
		for w in mini(progress.size(), row.get_child_count()):
			var word := row.get_child(w).get_child(0) as Label
			var k := ease(progress[w], 0.4)
			word.modulate.a = k
			word.position.y = (1.0 - k) * WORD_RISE_PX


## Une ligne de récit : un mot par case, pour qu'il puisse monter seul.
func _make_row(text: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for w in text.split(" ", false):
		var slot := Control.new()
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var word := UiStyle.label(w, "titre", "titre_ecran")
		word.add_theme_color_override("font_color", UiTokens.color("IVOIRE"))
		word.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
		word.add_theme_constant_override("shadow_outline_size", 10)
		word.add_theme_constant_override("shadow_offset_y", 2)
		word.modulate.a = 0.0
		# Mesuré à la police : hors de l'arbre, la taille minimale d'un Label n'est pas encore connue.
		var font_size := UiTokens.font_size("titre_ecran")
		var measured := UiStyle.font(UiStyle.TITLE_FONT).get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
		slot.custom_minimum_size = Vector2(measured.x + 4.0, measured.y + WORD_RISE_PX)
		slot.add_child(word)
		row.add_child(slot)
	_caption.add_child(row)
	return row


func _make_title() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.name = "Titre"
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	var label := UiStyle.label(str(reel.title.get("texte", "")).to_upper(), "titre", "titre_jeu")
	label.name = "Texte"
	label.add_theme_font_override("font", UiStyle.spaced_title_font(10))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(label)
	var rail := PalaceDraw.rail_node(UiTokens.size("objectif_largeur") * 0.5)
	rail.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(rail)
	box.visible = false
	return box


func _gradient_rect(node_name: String, radial: bool) -> TextureRect:
	var g := Gradient.new()
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.width = 256
	tex.height = 256
	if radial:
		g.set_color(0, Color(0, 0, 0, 0.0))
		g.set_color(1, Color(0, 0, 0, 0.6))
		g.add_point(0.55, Color(0, 0, 0, 0.0))
		tex.fill = GradientTexture2D.FILL_RADIAL
		tex.fill_from = Vector2(0.5, 0.5)
		tex.fill_to = Vector2(1.05, 1.05)
	else:
		g.set_color(0, Color(0, 0, 0, 0.0))
		g.set_color(1, Color(0, 0, 0, 0.78))
		tex.fill_from = Vector2(0.5, 0.0)
		tex.fill_to = Vector2(0.5, 1.0)
	var r := TextureRect.new()
	r.name = node_name
	r.texture = tex
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


## Grains de poussière dorée qui flottent dans la lumière des tableaux.
func _make_dust() -> CPUParticles2D:
	var d := CPUParticles2D.new()
	d.name = "Poussiere"
	d.amount = DUST_AMOUNT
	d.lifetime = 9.0
	d.preprocess = 9.0
	d.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	d.direction = Vector2(0.3, -1.0)
	d.spread = 35.0
	d.gravity = Vector2.ZERO
	d.initial_velocity_min = 6.0
	d.initial_velocity_max = 22.0
	d.scale_amount_min = 1.5
	d.scale_amount_max = 4.0
	var fade := Gradient.new()
	var gold := UiTokens.color("OR")
	fade.set_color(0, Color(gold, 0.0))
	fade.set_color(1, Color(gold, 0.0))
	fade.add_point(0.3, Color(gold, 0.55))
	fade.add_point(0.7, Color(gold, 0.4))
	d.color_ramp = fade
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	d.material = mat
	return d


func _layout() -> void:
	var view := get_viewport_rect().size
	size = view
	_black.size = view
	_vignette.size = view
	_veil.size = Vector2(view.x, view.y * 0.42)
	_veil.position = Vector2(0, view.y * 0.58)
	_dust.position = view * 0.5
	_dust.emission_rect_extents = view * 0.5
	var margin := UiTokens.size("marge_ecran")
	_caption.size = Vector2(view.x - margin * 2.0, view.y * 0.3)
	_caption.position = Vector2(margin, view.y - margin * 0.9 - _caption.size.y)
	_title.size = Vector2(view.x, view.y)
	_title.position = Vector2.ZERO
	skip_button.reset_size()
	skip_button.position = Vector2(view.x - skip_button.size.x - margin * 0.6, margin * 0.5)
	_apply(reel.frame(time))


## Texture d'un tableau (chargée en arrière-plan si possible ; null si l'image manque).
func _texture(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if _textures.has(path):
		return _textures[path]
	if _requested.has(path) and ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_LOADED:
		_textures[path] = ResourceLoader.load_threaded_get(path)
	elif ResourceLoader.exists(path):
		_textures[path] = load(path)
	else:
		_textures[path] = null
	_trim(path)
	return _textures[path]


## Demande le tableau [param index] en arrière-plan, pour qu'il soit prêt à son fondu.
func _prefetch(index: int) -> void:
	if index < 0 or index >= reel.shots.size():
		return
	var path := str(reel.shots[index].get("image", ""))
	if path.is_empty() or _textures.has(path) or _requested.has(path) or not ResourceLoader.exists(path):
		return
	if ResourceLoader.load_threaded_request(path) == OK:
		_requested[path] = true


## Oublie les tableaux passés : au plus trois en mémoire.
func _trim(keep: String) -> void:
	var order := reel.shots.map(func(s: Dictionary) -> String: return str(s.get("image", "")))
	var at := order.find(keep)
	for path: String in _textures.keys():
		var i := order.find(path)
		if i >= 0 and i < at - 1:
			_textures.erase(path)
			_requested.erase(path)


func loaded_count() -> int:
	return _textures.size()


## Récupère les chargements encore en cours : rien ne reste suspendu après la cinématique.
func _exit_tree() -> void:
	for path: String in _requested.keys():
		if not _textures.has(path):
			ResourceLoader.load_threaded_get(path)
	_requested.clear()
	_textures.clear()
