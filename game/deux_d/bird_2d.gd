class_name Bird2D
extends Node2D
## Un petit oiseau dessiné, à la taille vraie : posé (il picore) ou en vol (ailes qui battent),
## avec son ombre au sol. Origine aux pattes, trié en profondeur avec les personnages.

const FLAP: float = 26.0
## Au-dessus de cette hauteur (px), il passe devant tout le monde.
const ABOVE: float = 40.0

## Contours en dixièmes de la longueur, bec vers la droite, pattes à l'origine.
const BODY: PackedVector2Array = [Vector2(4.0, -7.0), Vector2(2.9, -7.9), Vector2(1.6, -7.1), Vector2(-0.6, -5.7), Vector2(-3.4, -4.2),
	Vector2(-7.0, -2.9), Vector2(-7.2, -2.2), Vector2(-3.6, -2.6), Vector2(-1.4, -1.9), Vector2(1.6, -2.5), Vector2(3.1, -4.6), Vector2(3.9, -5.9)]
const WING: PackedVector2Array = [Vector2(1.3, -4.9), Vector2(-0.2, -5.2), Vector2(-2.8, -4.2), Vector2(-5.6, -2.8), Vector2(-2.6, -2.9), Vector2(0.4, -3.2)]
const BEAK: PackedVector2Array = [Vector2(3.7, -7.1), Vector2(5.4, -6.3), Vector2(3.7, -5.9)]
const FLIGHT: PackedVector2Array = [Vector2(5.0, -5.0), Vector2(4.0, -5.7), Vector2(2.4, -5.3), Vector2(-0.6, -5.3), Vector2(-3.4, -4.6),
	Vector2(-7.2, -5.2), Vector2(-6.7, -4.4), Vector2(-7.4, -3.6), Vector2(-3.4, -3.9), Vector2(-0.4, -3.1), Vector2(2.6, -3.3), Vector2(4.6, -4.2)]
const FLIGHT_BEAK: PackedVector2Array = [Vector2(4.7, -5.2), Vector2(6.3, -4.6), Vector2(4.7, -4.3)]

var length: float = 26.0
var body_color: Color = Color.WHITE
var wing_color: Color = Color.GRAY
var beak_color: Color = Color("c9822e")
var _height: float = 0.0
var _peck: float = 0.0
var _air: bool = false
var _phase: float = 0.0


func show_bird(at: Vector2, height: float, facing: float, peck: float, air: bool, phase: float) -> void:
	position = at
	scale.x = facing
	z_index = 2 if height > ABOVE else 0
	_height = height
	_peck = peck
	_air = air
	_phase = phase
	queue_redraw()


func _draw() -> void:
	var u := length / 10.0
	var ink := body_color.lerp(wing_color, 0.5).darkened(0.62)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.4))
	draw_circle(Vector2.ZERO, u * 3.4, Color(0, 0, 0, 0.26 / (1.0 + _height * 0.012)))
	draw_set_transform(Vector2(0, -_height), 0.0, Vector2.ONE)
	if _air:
		_flying(u, ink)
	else:
		_standing(u, ink)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Posé : tout le corps bascule autour des pattes pour picorer.
func _standing(u: float, ink: Color) -> void:
	for leg: float in [-0.5, 0.5]:
		draw_line(Vector2(leg * u, -2.4 * u), Vector2((leg + 0.25) * u, 0), beak_color.darkened(0.3), maxf(1.0, u * 0.3), true)
	var bow := Transform2D(_peck * 1.05, Vector2(0, -2.4) * u) * Transform2D(0.0, Vector2(u, u), 0.0, Vector2(0, 2.4) * u)
	var parts: Array = [
		[_outline(BEAK, bow, false), beak_color],
		[_outline(BODY, bow, true), body_color],
		[_outline(WING, bow, true), wing_color]]
	_paint(parts, ink, u)
	draw_circle(bow * Vector2(3.3, -6.8), u * 0.34, Color("17110d"), true, -1.0, true)


## En vol : l'aile du fond, le corps allongé, l'aile de devant ; la descente est plus franche.
func _flying(u: float, ink: Color) -> void:
	var beat := sin(_phase * FLAP)
	var tip := Vector2(-2.6 - absf(beat) * 0.6, -4.8 - beat * (7.2 if beat > 0.0 else 5.6))
	var flat := Transform2D(0.0, Vector2(u, u), 0.0, Vector2.ZERO)
	_paint([[_outline(_wing(tip), flat.translated(Vector2(1.3, -0.5) * u), true), wing_color.darkened(0.25)]], ink, u)
	_paint([[_outline(FLIGHT_BEAK, flat, false), beak_color], [_outline(FLIGHT, flat, true), body_color]], ink, u)
	draw_circle(Vector2(4.3, -5.0) * u, u * 0.32, Color("17110d"), true, -1.0, true)
	_paint([[_outline(_wing(tip), flat, true), wing_color]], ink, u)


static func _wing(tip: Vector2) -> PackedVector2Array:
	var front := Vector2(2.0, -4.7)
	var rear := Vector2(-1.9, -4.5)
	return PackedVector2Array([front, front.lerp(tip, 0.55) + Vector2(0.9, 0), tip,
		rear.lerp(tip, 0.6) + Vector2(-1.3, 0), rear.lerp(tip, 0.25) + Vector2(-0.9, 0), rear])


## Contour (arrondi si [param smooth]) posé par [param to].
static func _outline(points: PackedVector2Array, to: Transform2D, smooth: bool) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := points.size()
	for i in n:
		if not smooth:
			out.append(to * points[i])
			continue
		for k in 4:
			out.append(to * points[i].cubic_interpolate(points[(i + 1) % n], points[(i + n - 1) % n], points[(i + 2) % n], k / 4.0))
	return out


## Un seul cerne autour de l'ensemble, puis les aplats modelés : dos clair, ventre dans l'ombre.
func _paint(parts: Array, ink: Color, u: float) -> void:
	for part: Array in parts:
		var loop: PackedVector2Array = (part[0] as PackedVector2Array).duplicate()
		loop.append(loop[0])
		draw_polyline(loop, Color(ink, 0.85), maxf(1.2, u * 0.75), true)
	for part: Array in parts:
		var shape: PackedVector2Array = part[0]
		if Geometry2D.triangulate_polygon(shape).is_empty():
			continue
		var top := INF
		var low := -INF
		for at in shape:
			top = minf(top, at.y)
			low = maxf(low, at.y)
		var tones := PackedColorArray()
		for at in shape:
			var shade := (at.y - top) / maxf(1.0, low - top)
			tones.append((part[1] as Color).lightened(0.16 * (1.0 - shade)).darkened(0.34 * shade))
		draw_polygon(shape, tones)
		var edge := shape.duplicate()
		edge.append(shape[0])
		tones.append(tones[0])
		draw_polyline_colors(edge, tones, 1.0, true)  # bord adouci
