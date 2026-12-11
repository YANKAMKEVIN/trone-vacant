class_name ObjectiveBanner
extends Control
## Bandeau d'or aux pointes taillées en bas du menu du royaume : « OBJECTIF » gravé, l'objectif
## en cours, et à droite l'état de la sauvegarde (en BRAISE si une écriture a échoué).

var _objective: Label
var _save: Label
var _caption: Label


static func create() -> ObjectiveBanner:
	var b := ObjectiveBanner.new()
	b.name = "BandeauObjectif"
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.custom_minimum_size = Vector2(0, UiTokens.size("bandeau_hauteur"))
	return b


func _ready() -> void:
	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = UiTokens.size("bandeau_hauteur") * 0.7
	row.offset_right = -UiTokens.size("bandeau_hauteur") * 0.7
	row.add_theme_constant_override("separation", int(UiTokens.size("marge_interne")))
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(row)
	var ink := UiTokens.color("ENCRE")
	_caption = UiStyle.label(I18n.shown(str(KingdomMenuModel.data().get("textes", {}).get("objectif", ""))).to_upper(), "titre", "locuteur")
	_caption.add_theme_font_override("font", UiStyle.spaced_title_font(4))
	_caption.add_theme_color_override("font_color", ink.lightened(0.25))
	_objective = UiStyle.label("", "bouton", "locuteur")
	_objective.add_theme_color_override("font_color", ink)
	_objective.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_objective.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_save = UiStyle.label("", "texte", "legende")
	_save.add_theme_font_override("font", UiStyle.font(UiStyle.BOLD_FONT))
	for l: Label in [_caption, _objective, _save]:
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.size_flags_vertical = Control.SIZE_FILL
		row.add_child(l)


func show_model(model: KingdomMenuModel) -> void:
	_objective.text = model.objective
	_save.text = model.save_text
	var ink := UiTokens.color("ENCRE")
	if UiStyle.palace():
		# Bandeau de bronze sombre : texte ivoire, légende d'or, état de la sauvegarde en turquoise.
		_caption.add_theme_color_override("font_color", UiTokens.color("OR"))
		_objective.add_theme_color_override("font_color", UiTokens.color("IVOIRE"))
		_save.add_theme_color_override("font_color", UiTokens.color("BRAISE") if model.save_failed else UiTokens.color("TURQUOISE"))
		return
	_save.add_theme_color_override("font_color", UiTokens.color("BRAISE").darkened(0.25) if model.save_failed else ink.lightened(0.15))


func save_text() -> String:
	return _save.text


func _draw() -> void:
	if UiStyle.palace():
		draw_style_box(UiPalace.box("bandeau"), Rect2(Vector2.ZERO, size))
		return
	var h := size.y
	var tip := h * 0.55
	var points := PackedVector2Array([Vector2(tip, 0), Vector2(size.x - tip, 0), Vector2(size.x, h / 2.0),
		Vector2(size.x - tip, h), Vector2(tip, h), Vector2(0, h / 2.0)])
	var shadow := PackedVector2Array()
	for p in points:
		shadow.append(p + Vector2(0, 6))
	draw_colored_polygon(shadow, Color(0, 0, 0, 0.4))
	var gold := UiTokens.color("OR")
	var colors := PackedColorArray()
	for p in points:
		colors.append(gold.lightened(0.12) if p.y < h / 2.0 else gold.darkened(0.12))
	draw_polygon(points, colors)
	var inner := PackedVector2Array()
	for p in points:
		inner.append(p + (Vector2(size.x / 2.0, h / 2.0) - p).normalized() * 6.0)
	inner.append(inner[0])
	draw_polyline(inner, UiTokens.color("LAITON").darkened(0.3), 1.5, true)
	points.append(points[0])
	draw_polyline(points, UiTokens.color("LAITON").darkened(0.15), 2.0, true)
