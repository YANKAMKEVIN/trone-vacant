class_name CommandIcon
extends Control
## Icône dessinée d'une grande action (traits épais, une seule famille) : lance (frapper),
## étincelle (techniques, voies), bouclier (posture, défendre), sac (objets). Aucune image :
## elle reste nette à toutes les tailles.

var kind: String = ""
var tint: Color = Color.WHITE
## Reflet clair décalé sous le trait (icône gravée dans le laiton) ; transparent = aucun.
var highlight: Color = Color.TRANSPARENT


static func make(kind_: String, side: float, tint_: Color = Color.WHITE) -> CommandIcon:
	var icon := CommandIcon.new()
	icon.kind = kind_
	icon.tint = tint_
	icon.custom_minimum_size = Vector2(side, side)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon


func _draw() -> void:
	var s := minf(size.x, size.y)
	var o := (size - Vector2(s, s)) / 2.0
	if highlight.a > 0.0:
		_shapes(s, o + Vector2.ONE * maxf(1.5, s * 0.025), highlight)
	_shapes(s, o, tint)


func _shapes(s: float, o: Vector2, col: Color) -> void:
	var w := maxf(3.0, s * 0.08)
	var p := func(x: float, y: float) -> Vector2: return o + Vector2(x, y) * s
	match kind:
		"frapper":
			draw_line(p.call(0.18, 0.82), p.call(0.70, 0.30), col, w, true)
			draw_colored_polygon(PackedVector2Array([p.call(0.86, 0.14), p.call(0.62, 0.26),
				p.call(0.74, 0.38)]), col)
			draw_line(p.call(0.12, 0.70), p.call(0.30, 0.88), col, w, true)
		"techniques", "voies":
			var c: Vector2 = p.call(0.5, 0.5)
			var pts := PackedVector2Array()
			for i in 8:
				var r := s * (0.42 if i % 2 == 0 else 0.13)
				var a := i * TAU / 8.0 - PI / 2.0
				pts.append(c + Vector2(cos(a), sin(a)) * r)
			draw_colored_polygon(pts, col)
		"posture", "defendre":
			var shield := PackedVector2Array([p.call(0.5, 0.10), p.call(0.84, 0.22),
				p.call(0.80, 0.56), p.call(0.5, 0.90), p.call(0.20, 0.56), p.call(0.16, 0.22),
				p.call(0.5, 0.10)])
			draw_polyline(shield, col, w, true)
			draw_line(p.call(0.5, 0.26), p.call(0.5, 0.72), col, w * 0.7, true)
		"objets":
			var bag := PackedVector2Array([p.call(0.22, 0.38), p.call(0.78, 0.38),
				p.call(0.84, 0.86), p.call(0.16, 0.86), p.call(0.22, 0.38)])
			draw_polyline(bag, col, w, true)
			draw_arc(p.call(0.5, 0.36), s * 0.16, PI, TAU, 16, col, w, true)
			draw_line(p.call(0.30, 0.56), p.call(0.70, 0.56), col, w * 0.7, true)
