class_name DialogueNameplate
extends Control
## Cartouche du nom de celui qui parle (maquettes 1 et 3 de Codex). Roman visuel : un cartouche
## hexagonal à cheval sur le haut de la boîte, avec l'humeur dans un second cartouche accolé
## (« Résolu »). Cinéma : un seul cartouche, le nom au-dessus de l'humeur.

const NAVY: Color = Color("0e1a2e")
const NAVY_DEEP: Color = Color("08111f")

var stacked: bool = false
var _name: Label
var _mood: Label
var _name_rect: Rect2 = Rect2()
var _mood_rect: Rect2 = Rect2()


func _init() -> void:
	name = "Cartouche"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_name = UiStyle.label("", "titre", "nom_scene")
	_name.add_theme_color_override("font_color", UiTokens.color("IVOIRE"))
	_mood = UiStyle.label("", "titre", "humeur_scene")
	_mood.add_theme_color_override("font_color", UiTokens.color("OR"))
	for label: Label in [_name, _mood]:
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(label)
	visible = false


## Écrit [param who] et [param mood] ("" = sans humeur) et en redessine le cartouche.
func set_content(who: String, mood: String) -> void:
	_name.text = who
	_mood.text = mood
	_mood.visible = not mood.is_empty()
	_name.add_theme_color_override("font_color", UiTokens.color("OR" if stacked else "IVOIRE"))
	_relayout()


func _relayout() -> void:
	var name_size := _name.get_minimum_size()
	var mood_size := _mood.get_minimum_size() if _mood.visible else Vector2.ZERO
	var pad := name_size.y * 0.55
	_mood_rect = Rect2()
	if stacked:
		var width := maxf(name_size.x, mood_size.x) + pad * 2.6
		var height := name_size.y + mood_size.y + pad * 0.7
		_name_rect = Rect2(0, 0, width, height)
		_name.position = Vector2((width - name_size.x) / 2.0, pad * 0.25)
		_mood.position = Vector2((width - mood_size.x) / 2.0, pad * 0.25 + name_size.y)
		custom_minimum_size = _name_rect.size
		size = _name_rect.size
		queue_redraw()
		return
	var height_name := name_size.y + pad * 0.7
	_name_rect = Rect2(0, 0, name_size.x + pad * 2.4, height_name)
	_name.position = Vector2(pad * 1.2, pad * 0.35)
	var total := _name_rect.size
	if _mood.visible:
		var tab_h := height_name * 0.84
		var icon := tab_h * 0.8
		var tab_w := icon + mood_size.x + pad * 1.6
		_mood_rect = Rect2(_name_rect.end.x - pad * 0.6, height_name - tab_h, tab_w, tab_h)
		_mood.position = Vector2(_mood_rect.position.x + pad * 0.5 + icon, _mood_rect.position.y + (tab_h - mood_size.y) / 2.0)
		total.x = _mood_rect.end.x
	custom_minimum_size = total
	size = total
	queue_redraw()


func _draw() -> void:
	if _mood_rect.size != Vector2.ZERO:
		_tab(_mood_rect, NAVY_DEEP, false)
		_laurel(Vector2(_mood_rect.position.x + _mood_rect.size.y * 0.5, _mood_rect.get_center().y), _mood_rect.size.y * 0.36)
	_tab(_name_rect, NAVY, true)


## Hexagone allongé aux pointes latérales : fond, filet or, losanges turquoise aux deux bouts.
func _tab(rect: Rect2, fill: Color, ornaments: bool) -> void:
	var c := rect.size.y * 0.42
	var a := rect.position
	var b := rect.end
	var mid := rect.get_center().y
	var shape := PackedVector2Array([Vector2(a.x, mid), Vector2(a.x + c, a.y), Vector2(b.x - c, a.y),
		Vector2(b.x, mid), Vector2(b.x - c, b.y), Vector2(a.x + c, b.y)])
	draw_colored_polygon(shape, fill)
	var closed := shape.duplicate()
	closed.append(shape[0])
	draw_polyline(closed, UiTokens.color("OR"), 4.0, true)
	var inner := PackedVector2Array()
	var shrink := 8.0
	for point: Vector2 in shape:
		inner.append(point + (rect.get_center() - point).normalized() * shrink)
	inner.append(inner[0])
	draw_polyline(inner, Color(UiTokens.color("TURQUOISE"), 0.55), 1.5, true)
	if ornaments:
		var r := rect.size.y * 0.09
		for x in [a.x + c * 0.78, b.x - c * 0.78]:
			var p := Vector2(x, mid)
			draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r), p + Vector2(r, 0), p + Vector2(0, r), p + Vector2(-r, 0)]),
				UiTokens.color("TURQUOISE"))


## Petite couronne de lauriers dorée (humeur).
func _laurel(center: Vector2, radius: float) -> void:
	var gold := UiTokens.color("OR")
	draw_arc(center, radius, deg_to_rad(110), deg_to_rad(250), 12, gold, 3.0, true)
	draw_arc(center, radius, deg_to_rad(-70), deg_to_rad(70), 12, gold, 3.0, true)
	draw_colored_polygon(PackedVector2Array([center + Vector2(0, -radius * 0.5), center + Vector2(radius * 0.3, radius * 0.5),
		center + Vector2(-radius * 0.3, radius * 0.5)]), gold)
