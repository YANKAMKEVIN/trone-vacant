class_name JourneyMap
extends Control
## La carte du royaume dessinée depuis `data/monde/carte.json` (repère de 1000 × 680, nord en
## haut) : le Grand Fleuve et l'affluent de la Source, les routes entre les régions, le nom des
## régions, et une borne par destination ([Journey]). Toucher une borne la choisit.

signal picked(id: String)

const MAP_SIZE: Vector2 = Vector2(1000.0, 680.0)
const MARK_RADIUS: float = 22.0
## Distance (unités de la carte) sous laquelle le nom d'une région cède la place à une destination.
const LABEL_CLEARANCE: float = 70.0
## Marge minimale [D] (px écran) entre une étiquette et le cadre de la carte (« La crête des
## Paratonnerres » touchait le bord).
const LABEL_MARGIN: float = 12.0

var destinations: Array[Dictionary] = []
var chosen: String = ""
## Bornes : id → bouton invisible posé sur la borne (cible tactile, tests).
var marks: Dictionary = {}
## Cadre de la carte à l'écran (rempli à chaque dessin) : les étiquettes y restent à [constant LABEL_MARGIN].
var _frame: Rect2 = Rect2()


func set_destinations(found: Array[Dictionary], selected: String) -> void:
	destinations = found
	chosen = selected
	_rebuild_marks()
	queue_redraw()


func _ready() -> void:
	resized.connect(_rebuild_marks)
	resized.connect(queue_redraw)


## Échelle et décalage qui font tenir la carte dans le contrôle, proportions gardées.
func _fit() -> Transform2D:
	var s := minf(size.x / MAP_SIZE.x, size.y / MAP_SIZE.y)
	var offset := (size - MAP_SIZE * s) * 0.5
	return Transform2D(0.0, Vector2(s, s), 0.0, offset)


func to_screen(at: Vector2) -> Vector2:
	return _fit() * at


func _rebuild_marks() -> void:
	for b: Control in marks.values():
		remove_child(b)
		b.queue_free()
	marks.clear()
	var side := maxf(UiTokens.size("cible_min"), MARK_RADIUS * 2.0)
	for d in destinations:
		var b := Button.new()
		b.name = "Borne_" + str(d.id)
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.size = Vector2(side, side)
		b.position = to_screen(d.carte) - b.size * 0.5
		b.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		b.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
		b.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		b.pressed.connect(func() -> void: picked.emit(str(d.id)))
		add_child(b)
		marks[str(d.id)] = b


func _draw() -> void:
	var map := Journey.map_data()
	var fit := _fit()
	var scale_k := fit.get_scale().x
	_frame = Rect2(fit.origin, MAP_SIZE * scale_k)
	draw_rect(_frame, UiTokens.color("NUIT_FORTE"))
	var regions: Dictionary = map.get("regions", {})
	for route: Dictionary in map.get("routes", []):
		var a: Dictionary = regions.get(str(route.get("de", "")), {})
		var b: Dictionary = regions.get(str(route.get("a", "")), {})
		if a.is_empty() or b.is_empty():
			continue
		var dashed := str(route.get("type", "")) == "piste"
		var from := fit * _vec(a.position)
		var to := fit * _vec(b.position)
		if dashed:
			draw_dashed_line(from, to, UiTokens.color("LAITON"), 2.0, 8.0)
		else:
			draw_line(from, to, UiTokens.color("LAITON"), 2.0, true)
	var river: Dictionary = map.get("fleuve", {})
	_polyline(river.get("trace", []), fit, UiTokens.color("TURQUOISE"), 5.0)
	_polyline(river.get("affluent_de_la_source", []), fit, UiTokens.color("TURQUOISE"), 3.0)
	var font := UiStyle.font(UiStyle.TEXT_FONT)
	var font_size := int(UiTokens.font_size("legende"))
	draw_rect(Rect2(fit.origin, MAP_SIZE * scale_k), UiTokens.color("LAITON"), false, 2.0)
	for id: String in regions:
		var r: Dictionary = regions[id]
		var spot := _vec(r.position)
		draw_circle(fit * spot, 4.0, UiTokens.color("LAITON"))
		if _near_destination(spot):
			continue
		_centered(font, fit * spot + Vector2(0.0, 30.0), Journey.region_name(id), font_size,
			UiTokens.color("IVOIRE_DOUX"))
	for d in destinations:
		_mark(d, fit * Vector2(d.carte), font, font_size)


## Vrai si une destination est posée près de [param spot] (son nom suffit, la région se tait).
func _near_destination(spot: Vector2) -> bool:
	for d in destinations:
		if Vector2(d.carte).distance_to(spot) < LABEL_CLEARANCE:
			return true
	return false


func _centered(font: Font, at: Vector2, text: String, font_size: int, color: Color) -> void:
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var left := label_left(at.x, width, _frame.position.x, _frame.end.x)
	draw_string(font, Vector2(left, at.y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


## Bord gauche d'une étiquette de [param width] centrée sur [param center_x], ramenée à
## [constant LABEL_MARGIN] au moins des bords [param frame_left] et [param frame_right] (cadre sans
## taille : pas de bornes). Pure, testée sans écran.
static func label_left(center_x: float, width: float, frame_left: float, frame_right: float) -> float:
	var left := center_x - width * 0.5
	if frame_right <= frame_left:
		return left
	var lo := frame_left + LABEL_MARGIN
	var hi := frame_right - LABEL_MARGIN - width
	if hi < lo:
		return (frame_left + frame_right - width) * 0.5
	return clampf(left, lo, hi)


func _mark(d: Dictionary, at: Vector2, font: Font, font_size: int) -> void:
	var color := UiTokens.color("OR") if bool(d.ouverte) else UiTokens.color("ETEINT")
	if bool(d.ici):
		color = UiTokens.color("IVOIRE")
	if str(d.id) == chosen:
		draw_circle(at, MARK_RADIUS * 1.5, UiTokens.color("LUEUR"))
	draw_circle(at, MARK_RADIUS, UiTokens.color("NUIT"))
	draw_arc(at, MARK_RADIUS, 0.0, TAU, 32, color, 3.0, true)
	if not str(d.quete).is_empty() and not bool(d.faite):
		draw_circle(at, MARK_RADIUS * 0.45, UiTokens.color("TURQUOISE"))
	elif bool(d.faite):
		draw_circle(at, MARK_RADIUS * 0.3, UiTokens.color("LAITON"))
	_centered(font, at + Vector2(0.0, -MARK_RADIUS - 10.0), str(d.nom), font_size, UiTokens.color("IVOIRE"))


func _polyline(points: Array, fit: Transform2D, color: Color, width: float) -> void:
	var line := PackedVector2Array()
	for p: Variant in points:
		line.append(fit * _vec(p))
	if line.size() >= 2:
		draw_polyline(line, color, width, true)


static func _vec(p: Variant) -> Vector2:
	var a: Array = p if p is Array else [0.0, 0.0]
	return Vector2(float(a[0]), float(a[1]))
