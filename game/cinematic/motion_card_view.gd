class_name MotionCardView
extends Control
## Carton gravé au centre d'une cinématique ([MotionCards]) : surtitre en capitales espacées
## (« CHAPITRE 5 », un rôle du générique), titre en Marcellus dont chaque mot monte et
## s'éclaire, rail du palais qui se déploie dessous, sur un halo sombre qui garde le texte
## lisible sur n'importe quel tableau.

## Taille du titre d'un carton, en pixels de référence [D] (entre le titre d'écran et celui du jeu).
const TITLE_SIZE: int = 84
const SUR_SIZE: int = 30
const WORD_RISE_PX: float = 22.0

var _halo: TextureRect
var _box: VBoxContainer
var _sur: Label
var _row: HBoxContainer
var _rail: Control
var _shown: String = ""


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_halo = TextureRect.new()
	_halo.name = "Halo"
	_halo.texture = _halo_texture()
	_halo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_halo.stretch_mode = TextureRect.STRETCH_SCALE
	_halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_halo)
	_box = VBoxContainer.new()
	_box.name = "Carton"
	_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.add_theme_constant_override("separation", 14)
	add_child(_box)
	_sur = UiStyle.label("", "titre")
	_sur.name = "Surtitre"
	_sur.add_theme_font_override("font", UiStyle.spaced_title_font(8))
	_sur.add_theme_font_size_override("font_size", SUR_SIZE)
	_sur.add_theme_color_override("font_color", UiTokens.color("OR"))
	_shadow(_sur)
	_sur.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_box.add_child(_sur)
	_row = HBoxContainer.new()
	_row.name = "Titre"
	_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_row.add_theme_constant_override("separation", 18)
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.add_child(_row)
	_rail = PalaceDraw.rail_node(UiTokens.size("objectif_largeur") * 0.6)
	_rail.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_box.add_child(_rail)
	visible = false


## Pose le carton visible ([param cards] : états de [method MotionCards.card_state] ; le
## premier seulement, les cartons d'un tableau ne se chevauchent pas).
func apply(cards: Array, view: Vector2) -> void:
	size = view
	_halo.size = Vector2(view.x * 0.9, view.y * 0.62)
	_halo.position = (view - _halo.size) * 0.5
	_box.size = Vector2(view.x, view.y)
	_box.position = Vector2.ZERO
	if cards.is_empty():
		visible = false
		return
	var c: Dictionary = cards[0]
	var key := str(c.sur) + "|" + str(c.titre)
	if key != _shown:
		_shown = key
		_sur.text = str(c.sur).to_upper()
		_sur.visible = not str(c.sur).is_empty()
		_fill_words(str(c.titre))
	visible = true
	modulate.a = float(c.alpha)
	_halo.modulate.a = 0.85 * float(c.sur_alpha)
	_sur.modulate.a = float(c.sur_alpha)
	var progress: PackedFloat32Array = c.mots
	for w in mini(progress.size(), _row.get_child_count()):
		var word := _row.get_child(w).get_child(0) as Label
		var k := ease(progress[w], 0.4)
		word.modulate.a = k
		word.position.y = (1.0 - k) * WORD_RISE_PX
	_rail.modulate.a = float(c.rail)
	_rail.scale = Vector2(maxf(0.01, ease(float(c.rail), 0.5)), 1.0)
	_rail.pivot_offset = _rail.size * 0.5


func title_text() -> String:
	var words := PackedStringArray()
	for slot in _row.get_children():
		words.append((slot.get_child(0) as Label).text)
	return " ".join(words)


func _fill_words(title: String) -> void:
	for slot in _row.get_children():
		_row.remove_child(slot)
		slot.queue_free()
	var font := UiStyle.font(UiStyle.TITLE_FONT)
	for w in title.split(" ", false):
		var slot := Control.new()
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var word := UiStyle.label(w, "titre")
		word.add_theme_font_size_override("font_size", TITLE_SIZE)
		word.add_theme_color_override("font_color", UiTokens.color("IVOIRE"))
		_shadow(word)
		word.modulate.a = 0.0
		var measured := font.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, TITLE_SIZE)
		slot.custom_minimum_size = Vector2(measured.x + 4.0, measured.y + WORD_RISE_PX)
		slot.add_child(word)
		_row.add_child(slot)


static func _shadow(l: Label) -> void:
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("shadow_outline_size", 12)
	l.add_theme_constant_override("shadow_offset_y", 2)


static func _halo_texture() -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, Color(0, 0, 0, 0.62))
	g.set_color(1, Color(0, 0, 0, 0.0))
	g.add_point(0.45, Color(0, 0, 0, 0.42))
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.width = 256
	tex.height = 128
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	return tex
