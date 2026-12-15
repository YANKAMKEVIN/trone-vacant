class_name DialogueBust
extends Control
## Grands bustes peints des dialogues 2D, deux mises en scène choisies par Kevin (maquettes 1 et 3 de
## Codex). « Roman visuel » (dialogue courant) : celui qui parle et celui qui l'écoute se tiennent en
## grand de chaque côté de l'écran, Kamé à gauche, la boîte de texte passant devant leur torse.
## « Cinéma » (humeur `solennel` ou `cinema: true`) : bandes noires, gros plan dans un grand cadre doré
## à gemme du côté de celui qui parle, silhouette de l'auditeur en face, texte sur la bande du bas.
## L'expression suit l'humeur de la réplique. Données : data/deux_d/portraits.json, bloc « bustes ».

const ENTER_SECONDS: float = 0.24
const ENTER_SLIDE: float = 0.10
## Bande noire du haut en part de l'écran ; la bande du bas monte jusqu'au-dessus de la boîte [D].
const BAR_TOP_SHARE: float = 0.09
const BAR_GAP: float = 0.02
## Un buste ne prend jamais plus de deux cinquièmes de la largeur.
const MAX_WIDTH: float = 0.4
## Haut de la tête en part de l'écran, et part du torse qui dépasse sous le haut de la boîte [D].
const HEAD_TOP: float = 0.015
const TORSO_SHARE: float = 0.075
## Gros plan : part de la largeur de la case montrée dans le cadre carré [D].
const CLOSE_TRIM: float = 0.92
const LISTENER_TINT: Color = Color(0.8, 0.82, 0.88)
const SILHOUETTE_TINT: Color = Color(0.03, 0.04, 0.08, 0.94)

var cinema: bool = false
var _panel: DialoguePanel
var _bust: TextureRect = TextureRect.new()
var _other: TextureRect = TextureRect.new()
var _cine: Control = Control.new()
var _frame: Panel = Panel.new()
var _close: TextureRect = TextureRect.new()
var _rim: DialogueRim = DialogueRim.new()
var _bar_top: ColorRect = ColorRect.new()
var _bar_bottom: ColorRect = ColorRect.new()
var _edges: Array[ColorRect] = []
var _who: String = ""
var _tween: Tween


func _init(panel: DialoguePanel) -> void:
	_panel = panel
	name = "Buste"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	for bar: ColorRect in [_bar_top, _bar_bottom]:
		bar.color = Color(0.02, 0.02, 0.04, 0.97)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bar)
	for tint: Color in [UiTokens.color("OR"), UiTokens.color("TURQUOISE"), UiTokens.color("TURQUOISE")]:
		var edge := ColorRect.new()
		edge.color = tint
		edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_edges.append(edge)
		add_child(edge)
	for rect: TextureRect in [_other, _bust]:  # celui qui parle passe devant celui qui écoute
		rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		add_child(rect)
	_build_frame()
	visible = false


func _build_frame() -> void:
	_cine.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cine.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_cine)
	var style := StyleBoxFlat.new()
	style.bg_color = DialogueNameplate.NAVY_DEEP
	style.set_corner_radius_all(22)
	style.corner_detail = 1
	style.anti_aliasing = true
	_frame.add_theme_stylebox_override("panel", style)
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	_cine.add_child(_frame)
	_close.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_close.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_close.set_anchors_preset(Control.PRESET_FULL_RECT)
	_close.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(_close)
	_rim.gem = true
	_rim.cut = 22.0
	_rim.thick = 8.0
	_cine.add_child(_rim)


## Montre [param who] avec l'expression de [param step] ; [param sheet] est sa planche de bustes.
## [param listener_sheet] : la planche de celui qui l'écoute, [param listener] son nom (null : personne).
func show_bust(who: String, sheet: Texture2D, step: Dictionary, listener_sheet: Texture2D = null, listener: String = "") -> void:
	var settings := PortraitData2D.data()
	cinema = PortraitData2D.is_cinema(step, settings)
	var cell := PortraitData2D.bust_cell_of(DialogueCut.mood_of(step), settings)
	_bust.texture = _cell_of(sheet, cell, settings)
	_other.texture = _cell_of(listener_sheet, 0, settings) if listener_sheet != null else null
	_close.texture = _close_up(sheet, cell, settings)
	var changed := who != _who or not visible
	_who = who
	_panel.cinema_look = cinema
	var left := PortraitData2D.is_left(who)
	# Chacun regarde vers le centre de l'écran : on retourne les bustes peints du mauvais côté.
	_bust.flip_h = PortraitData2D.mirrored(who, left, settings)
	_close.flip_h = _bust.flip_h
	_other.flip_h = PortraitData2D.mirrored(listener, not left, settings)
	_layout(left)
	if changed:
		_enter(left)
	visible = true


func hide_bust() -> void:
	_who = ""
	visible = false


## Case [param cell] de la planche de bustes [param sheet].
static func _cell_of(sheet: Texture2D, cell: int, settings: Dictionary) -> AtlasTexture:
	var grid: Dictionary = settings.get("bustes", {})
	var columns := int(grid.get("colonnes", 4))
	var rows := int(grid.get("lignes", 3))
	var size_px := Vector2(sheet.get_width() / float(columns), sheet.get_height() / float(rows))
	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	atlas.region = Rect2(Vector2(cell % columns, floori(cell / float(columns))) * size_px, size_px)
	return atlas


## Gros plan carré (tête et épaules) pris en haut de la case [param cell].
static func _close_up(sheet: Texture2D, cell: int, settings: Dictionary) -> AtlasTexture:
	var full := _cell_of(sheet, cell, settings)
	var side := minf(full.region.size.x * CLOSE_TRIM, full.region.size.y)
	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	atlas.region = Rect2(full.region.position + Vector2((full.region.size.x - side) / 2.0, 0.0), Vector2(side, side))
	return atlas


## Taille à l'écran d'un buste de hauteur [param tall] ; jamais plus large que [constant MAX_WIDTH].
func _bust_size(texture: Texture2D, tall: float, screen: Vector2) -> Vector2:
	var aspect := texture.get_width() / float(texture.get_height())
	var wide := tall * aspect
	if wide > screen.x * MAX_WIDTH:  # écran étroit
		wide = screen.x * MAX_WIDTH
		tall = wide / aspect
	return Vector2(wide, tall)


func _layout(left: bool) -> void:
	var screen := get_viewport_rect().size
	_bust.visible = not cinema
	_cine.visible = cinema
	_other.visible = _other.texture != null
	for bar: ColorRect in [_bar_top, _bar_bottom]:
		bar.visible = cinema
	for edge in _edges:
		edge.visible = cinema
	var box := _panel.box
	if cinema:
		_layout_cinema(left, screen, box)
		return
	var top := screen.y * HEAD_TOP
	var tall := box.position.y - top + screen.y * TORSO_SHARE
	_bust.size = _bust_size(_bust.texture, tall, screen)
	_bust.position = Vector2(_corner_x(left, _bust.size.x, screen), top)
	if _other.visible:
		_other.modulate = LISTENER_TINT
		_other.size = _bust_size(_other.texture, tall, screen)
		_other.position = Vector2(_corner_x(not left, _other.size.x, screen), top)


## Le buste déborde un peu de l'écran de son côté.
func _corner_x(left: bool, wide: float, screen: Vector2) -> float:
	return -wide * 0.04 if left else screen.x - wide * 0.96


func _layout_cinema(left: bool, screen: Vector2, box: Control) -> void:
	var bar := screen.y * BAR_TOP_SHARE
	var low := box.position.y - screen.y * BAR_GAP
	_bar_top.position = Vector2.ZERO
	_bar_top.size = Vector2(screen.x, bar)
	_bar_bottom.position = Vector2(0.0, low)
	_bar_bottom.size = Vector2(screen.x, screen.y - low)
	_edges[0].position = Vector2(0.0, low - 1.5)
	_edges[0].size = Vector2(screen.x, 3.0)
	_edges[1].position = Vector2(0.0, low + 3.0)
	_edges[1].size = Vector2(screen.x, 2.0)
	_edges[2].position = Vector2(0.0, bar - 2.0)
	_edges[2].size = Vector2(screen.x, 2.0)
	var side := minf(low - bar - 4.0, screen.x * 0.36)
	var x := screen.x * 0.03 if left else screen.x - side - screen.x * 0.03
	_frame.position = Vector2(x, bar + 2.0)
	_frame.size = Vector2(side, side)
	_rim.position = _frame.position
	_rim.size = _frame.size
	_rim.queue_redraw()
	if _other.visible:  # l'auditeur en silhouette, de l'autre côté
		_other.modulate = SILHOUETTE_TINT
		var tall := (low - bar) * 0.96
		_other.size = _bust_size(_other.texture, tall, screen)
		_other.position = Vector2(_corner_x(not left, _other.size.x, screen), low - _other.size.y)


## Cadre du gros plan à l'écran (cinéma) ; vide hors cinéma.
func frame_rect() -> Rect2:
	return Rect2(_frame.position, _frame.size) if cinema else Rect2()


func _enter(left: bool) -> void:
	if _tween != null:
		_tween.kill()
	var target: Control = _cine if cinema else _bust
	target.modulate.a = 0.0
	var slide := 0.0 if Settings.values.switch("mouvements_reduits") else get_viewport_rect().size.x * ENTER_SLIDE * 0.4
	var home := target.position.x
	target.position.x = home - slide if left else home + slide
	_tween = create_tween().set_parallel()
	_tween.tween_property(target, "modulate:a", 1.0, ENTER_SECONDS)
	_tween.tween_property(target, "position:x", home, ENTER_SECONDS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var fades: Array[Control] = [_bar_top, _bar_bottom, _other]
	for node in fades:
		var rest := 1.0 if node != _other else (SILHOUETTE_TINT.a if cinema else 1.0)
		node.modulate.a = 0.0
		_tween.tween_property(node, "modulate:a", rest, ENTER_SECONDS * 1.5)
