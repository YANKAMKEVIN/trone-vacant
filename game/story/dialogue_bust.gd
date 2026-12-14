class_name DialogueBust
extends Control
## Grand buste peint de celui qui parle (Trône vacant 2D), deux mises en scène choisies par Kevin :
## « roman visuel » (dialogue courant : le buste se tient dans le coin de son côté, derrière la boîte
## de texte, et déborde de l'écran) et « cinéma » (scène forte : bandes noires, gros plan dans un
## cadre doré). Kamé à gauche, les autres à droite ; l'expression suit l'humeur de la réplique.
## Données : data/deux_d/portraits.json, bloc « bustes ».

const ENTER_SECONDS: float = 0.24
const ENTER_SLIDE: float = 0.10
## Part du buste qui reste visible au-dessus de la boîte ; le reste passe derrière [D].
const BAR_SHARE: float = 0.085
## Gros plan : part haute de la case montrée dans le cadre [D].
const MAX_WIDTH: float = 0.4
const CLOSE_UP: float = 0.6
## Gros plan : part centrale de la largeur de la case montrée dans le cadre [D].
const CLOSE_WIDTH: float = 0.8
const GOLD_BACK_TOP: Color = Color("3a2b2c")
const GOLD_BACK_BOTTOM: Color = Color("171019")

var cinema: bool = false
var _panel: DialoguePanel
var _bust: TextureRect = TextureRect.new()
var _frame: Panel = Panel.new()
var _close: TextureRect = TextureRect.new()
var _bar_top: ColorRect = ColorRect.new()
var _bar_bottom: ColorRect = ColorRect.new()
var _who: String = ""
var _tween: Tween


func _init(panel: DialoguePanel) -> void:
	_panel = panel
	name = "Buste"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	for bar: ColorRect in [_bar_top, _bar_bottom]:
		bar.color = Color(0.03, 0.02, 0.05, 0.96)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bar)
	_bust.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bust.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bust.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	add_child(_bust)
	_build_frame()
	visible = false


func _build_frame() -> void:
	var style := UiStyle.flat_panel("NUIT_FORTE", "LAITON")
	style.set_border_width_all(maxi(3, roundi(UiTokens.size("filet") * 3.0)))
	style.set_corner_radius_all(int(UiTokens.size("coin_coupe")) * 2)
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
	style.shadow_size = 18
	_frame.add_theme_stylebox_override("panel", style)
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	add_child(_frame)
	var glow := GradientTexture2D.new()
	glow.gradient = Gradient.new()
	glow.gradient.colors = PackedColorArray([GOLD_BACK_TOP, GOLD_BACK_BOTTOM])
	glow.fill_from = Vector2(0.5, 0.0)
	glow.fill_to = Vector2(0.5, 1.0)
	var back := TextureRect.new()
	back.texture = glow
	back.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(back)
	_close.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_close.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_close.set_anchors_preset(Control.PRESET_FULL_RECT)
	_close.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(_close)
	var rim := Panel.new()
	var line := UiStyle.flat_panel("NUIT_FORTE", "LAITON")
	line.draw_center = false
	line.set_border_width_all(maxi(4, roundi(UiTokens.size("filet") * 3.0)))
	line.set_corner_radius_all(int(UiTokens.size("coin_coupe")) * 2)
	rim.add_theme_stylebox_override("panel", line)
	rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_frame.add_child(rim)


## Montre [param who] avec l'expression de [param step] ; [param sheet] est sa planche de bustes.
func show_bust(who: String, sheet: Texture2D, step: Dictionary) -> void:
	var settings := PortraitData2D.data()
	var grid: Dictionary = settings.get("bustes", {})
	var columns := int(grid.get("colonnes", 4))
	var rows := int(grid.get("lignes", 3))
	var cell := PortraitData2D.bust_cell_of(DialogueCut.mood_of(step), settings)
	var size_px := Vector2(sheet.get_width() / float(columns), sheet.get_height() / float(rows))
	var origin := Vector2(cell % columns, floori(cell / float(columns))) * size_px
	cinema = PortraitData2D.is_cinema(step, settings)
	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	atlas.region = Rect2(origin, size_px)
	_bust.texture = atlas
	var close := AtlasTexture.new()
	close.atlas = sheet
	close.region = Rect2(origin + Vector2(size_px.x * (1.0 - CLOSE_WIDTH) / 2.0, 0.0),
		Vector2(size_px.x * CLOSE_WIDTH, size_px.y * CLOSE_UP))
	_close.texture = close
	var changed := who != _who or not visible
	_who = who
	_layout(PortraitData2D.is_left(who), size_px)
	if changed:
		_enter(PortraitData2D.is_left(who))
	visible = true


func hide_bust() -> void:
	_who = ""
	visible = false


func _layout(left: bool, cell_px: Vector2) -> void:
	var screen := get_viewport_rect().size
	var grid: Dictionary = PortraitData2D.data().get("bustes", {})
	_bust.visible = not cinema
	_frame.visible = cinema
	var bar := screen.y * BAR_SHARE
	_bar_top.visible = cinema
	_bar_bottom.visible = cinema
	_bar_top.position = Vector2.ZERO
	_bar_top.size = Vector2(screen.x, bar)
	_bar_bottom.position = Vector2(0.0, screen.y - bar)
	_bar_bottom.size = Vector2(screen.x, bar)
	var box := _panel.box
	if cinema:
		var height := screen.y * 0.52
		var width := height * (cell_px.x * CLOSE_WIDTH) / (cell_px.y * CLOSE_UP)
		var x := screen.x * 0.05 if left else screen.x - width - screen.x * 0.05
		_frame.size = Vector2(width, height)
		_frame.position = Vector2(x, box.position.y - height - screen.y * 0.03)
		return
	var tall := screen.y * float(grid.get("hauteur_ecran", 0.78))
	var wide := tall * cell_px.x / cell_px.y
	if wide > screen.x * MAX_WIDTH:  # écran étroit : un buste ne prend jamais plus de deux cinquièmes
		wide = screen.x * MAX_WIDTH
		tall = wide * cell_px.y / cell_px.x
	# Le buste déborde de l'écran (côté et bas) ; la boîte de texte passe devant son torse.
	var bleed := wide * 0.06
	_bust.size = Vector2(wide, tall)
	_bust.position = Vector2(-bleed if left else screen.x - wide + bleed, screen.y - tall * 0.94)


func _enter(left: bool) -> void:
	if _tween != null:
		_tween.kill()
	var target: Control = _frame if cinema else _bust
	target.modulate.a = 0.0
	var slide := 0.0 if Settings.values.switch("mouvements_reduits") else target.size.x * ENTER_SLIDE
	var home := target.position.x
	target.position.x = home - slide if left else home + slide
	_tween = create_tween().set_parallel()
	_tween.tween_property(target, "modulate:a", 1.0, ENTER_SECONDS)
	_tween.tween_property(target, "position:x", home, ENTER_SECONDS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	for bar: ColorRect in [_bar_top, _bar_bottom]:
		bar.modulate.a = 0.0
		_tween.tween_property(bar, "modulate:a", 1.0, ENTER_SECONDS * 1.5)
