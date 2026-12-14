class_name MemberCard
extends Control
## Carte d'un compagnon (écran Équipe, choix de la cible dans le Sac) : portrait en médaillon
## cerclé d'or, nom en Marcellus, niveau, barres de vie et d'Énergie, arme et posture.
## Choisie : filet TURQUOISE et LUEUR (bible). Place libre : cadre en pointillés et son mot.
## [member compact] : version en ligne (portrait à gauche), pour le Sac.

signal pressed(card: MemberCard)

const MASK: Shader = preload("res://game/ui/menu/disc_mask.gdshader")

## Carte de [method TeamModel.card] ({} = place libre).
var data: Dictionary = {}
## Zone de la place : TeamModel.ACTIVE ou TeamModel.RESERVE.
var zone: String = TeamModel.ACTIVE
var empty_text: String = ""
var compact: bool = false
var chosen: bool = false:
	set(value):
		chosen = value
		queue_redraw()
var _portrait: TextureRect
var _initial: Label
var _texts: VBoxContainer


static func create(card_data: Dictionary, card_zone: String, card_size: Vector2, is_compact := false) -> MemberCard:
	var c := MemberCard.new()
	c.data = card_data
	c.zone = card_zone
	c.compact = is_compact
	c.custom_minimum_size = card_size
	c.size = card_size
	c.name = "Carte_" + (str(card_data.get("id")) if not card_data.is_empty() else "libre_" + card_zone)
	PadNavigator.target(c, func() -> void: c.pressed.emit(c))
	return c


func member_id() -> String:
	return str(data.get("id", ""))


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	if data.is_empty():
		var l := UiStyle.label(empty_text, "legende")
		l.set_anchors_preset(Control.PRESET_FULL_RECT)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(l)
		return
	var disc := _disc_rect()
	_portrait = TextureRect.new()
	_portrait.name = "Portrait"
	var path := str(data.get("portrait", ""))
	_portrait.texture = load(path) if not path.is_empty() and ResourceLoader.exists(path) else null
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.position = disc.position
	_portrait.size = disc.size
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = MASK
	_portrait.material = material
	add_child(_portrait)
	if _portrait.texture == null:
		_initial = UiStyle.label(str(data.get("nom", "?")).left(1), "titre", "lieu")
		_initial.position = disc.position
		_initial.size = disc.size
		_initial.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_initial.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		add_child(_initial)
	_texts = VBoxContainer.new()
	_texts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_texts.add_theme_constant_override("separation", 0)
	var pad := UiTokens.size("espacement")
	if compact:
		_texts.position = Vector2(disc.end.x + pad, pad * 0.3)
		_texts.size = Vector2(size.x - disc.end.x - pad * 2.0, size.y * 0.4)
	else:
		_texts.position = Vector2(pad, disc.end.y + pad * 0.5)
		_texts.size = Vector2(size.x - pad * 2.0, size.y * 0.3)
	add_child(_texts)
	var title := UiStyle.label(str(data.get("nom", "")), "titre", "locuteur")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if compact else HORIZONTAL_ALIGNMENT_CENTER
	_texts.add_child(title)
	if not compact:
		var level := UiStyle.label(TeamModel.text("niveau", {"n": int(data.get("niveau", 1))}), "legende")
		level.horizontal_alignment = title.horizontal_alignment
		_texts.add_child(level)
		var line := UiStyle.label(str(data.get("ligne", "")), "legende")
		line.name = "Ligne"
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		line.clip_text = true
		line.add_theme_color_override("font_color", UiTokens.color("IVOIRE_DOUX"))
		_texts.add_child(line)


## Carré du portrait.
func _disc_rect() -> Rect2:
	var pad := UiTokens.size("espacement")
	# Palais : l'anneau peint déborde du portrait de 28 % ; le portrait se resserre d'autant.
	var ring := 1.3 if UiStyle.palace() else 1.0
	if compact:
		var d := (size.y - pad * 1.6) / ring
		var inset := pad * 0.8 + d * (ring - 1.0) / 2.0
		return Rect2(Vector2(inset + pad * (ring - 1.0) * 2.0, inset), Vector2(d, d))
	var side := minf(size.x * 0.62, size.y * 0.42) / ring
	return Rect2(Vector2((size.x - side) / 2.0, pad * 1.4 + side * (ring - 1.0) / 2.0), Vector2(side, side))


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	var cut := UiTokens.size("coin_coupe")
	if data.is_empty():
		_dashed(r.grow(-4.0), UiTokens.color("LAITON") if not chosen else UiTokens.color("TURQUOISE"))
		return
	if UiStyle.palace():
		draw_style_box(UiStyle.card(chosen), r)
		var d := _disc_rect()
		PalaceDraw.disc(self, d.get_center(), d.size.x * 0.5 * 1.28, 0.0, 1.0 if chosen else 0.0)
		_bars()
		return
	var fill := UiTokens.color("NUIT_FORTE")
	fill.a = 0.62
	draw_colored_polygon(_cut(r, cut), fill)
	if chosen:
		draw_polyline(_closed(_cut(r.grow(4.0), cut + 4.0)), UiTokens.color("LUEUR"), 8.0, true)
	var border := UiTokens.color("TURQUOISE") if chosen else UiTokens.color("LAITON")
	draw_polyline(_closed(_cut(r, cut)), border, 3.0 if chosen else 1.5, true)
	var disc := _disc_rect()
	var c := disc.get_center()
	if _portrait.texture == null:
		draw_circle(c, disc.size.x / 2.0, UiTokens.color("MEDAILLON_COEUR"))
	draw_arc(c, disc.size.x / 2.0 + 3.0, 0, TAU, 64, UiTokens.color("OR"), 3.0, true)
	draw_arc(c, disc.size.x / 2.0 + 9.0, 0, TAU, 64, UiTokens.color("LAITON"), 1.2, true)
	_bars()


func _bars() -> void:
	var pad := UiTokens.size("espacement")
	var bar_h := UiTokens.size("combat_barre")
	var left := (_disc_rect().end.x + pad) if compact else pad
	var width := size.x - left - pad
	var y := (size.y - pad - bar_h) if compact else (size.y - pad - bar_h * 2.6 - 26.0)
	var ratio := float(data.get("pv", 0)) / maxf(1.0, float(data.get("pv_max", 1)))
	var pv_color := UiTokens.color("PV_HAUT") if ratio > 0.5 else (UiTokens.color("PV_MOYEN") if ratio > 0.2 else UiTokens.color("PV_BAS"))
	var font := UiStyle.font(UiStyle.BOLD_FONT)
	var fs := UiTokens.font_size("legende")
	draw_string(font, Vector2(left, y - 4.0), TeamModel.text("pv"), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UiTokens.color("IVOIRE_DOUX"))
	draw_string(font, Vector2(left, y - 4.0), "%d / %d" % [int(data.get("pv", 0)), int(data.get("pv_max", 0))],
		HORIZONTAL_ALIGNMENT_RIGHT, width, fs, UiTokens.color("IVOIRE"))
	_bar(Rect2(left, y + 4.0, width, bar_h), ratio, pv_color)
	if not compact:
		_bar(Rect2(left, y + bar_h * 1.6 + 8.0, width, bar_h * 0.6), 1.0, UiTokens.color("ENERGIE"))


func _bar(r: Rect2, ratio: float, color: Color) -> void:
	draw_rect(r, UiTokens.color("NUIT"))
	draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(ratio, 0.0, 1.0), r.size.y)), color)
	draw_rect(r, UiTokens.color("LAITON"), false, 1.0)


func _dashed(r: Rect2, color: Color) -> void:
	var points := _closed(_cut(r, UiTokens.size("coin_coupe")))
	for i in points.size() - 1:
		draw_dashed_line(points[i], points[i + 1], color, 2.0, 12.0, true)


static func _cut(r: Rect2, cut: float) -> PackedVector2Array:
	var p := r.position
	var e := r.end
	return PackedVector2Array([Vector2(p.x + cut, p.y), Vector2(e.x - cut, p.y), Vector2(e.x, p.y + cut),
		Vector2(e.x, e.y - cut), Vector2(e.x - cut, e.y), Vector2(p.x + cut, e.y), Vector2(p.x, e.y - cut),
		Vector2(p.x, p.y + cut)])


static func _closed(points: PackedVector2Array) -> PackedVector2Array:
	var closed := points.duplicate()
	closed.append(points[0])
	return closed


func _gui_input(event: InputEvent) -> void:
	if UiStyle.is_tap(event) and event.is_pressed():
		accept_event()
		pressed.emit(self)
