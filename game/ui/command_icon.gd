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


## Identifiant d'arme fourni par le menu : aucune déduction depuis un texte traduit.
static func weapon_kind(weapon: String) -> String:
	match weapon:
		"lance", "lance_courte", "harpon": return "arme_lance"
		"sabre", "sabre_ramata", "couteau", "dagues": return "arme_lame"
		"masse", "marteau", "pilon": return "arme_masse"
		"baton", "baton_ferre", "perche", "pagaie": return "arme_baton"
		"arc", "arbalete": return "arme_arc"
		"fronde": return "arme_fronde"
		"torche": return "arme_torche"
		"bouclier": return "defendre"
		_: return "arme_mains"


func _draw() -> void:
	var s := minf(size.x, size.y)
	var o := (size - Vector2(s, s)) / 2.0
	if highlight.a > 0.0:
		_shapes(s, o + Vector2.ONE * maxf(1.5, s * 0.025), highlight)
	_shapes(s, o, tint)


func _shapes(s: float, o: Vector2, col: Color) -> void:
	var w := maxf(3.0, s * 0.08)
	var p := func(x: float, y: float) -> Vector2: return o + Vector2(x, y) * s
	if kind.begins_with("arme_"):
		_weapon(s, o, col, w)
		return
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


func _weapon(s: float, o: Vector2, col: Color, w: float) -> void:
	var p := func(x: float, y: float) -> Vector2: return o + Vector2(x, y) * s
	match kind:
		"arme_lance", "arme_baton":
			draw_line(p.call(0.16, 0.84), p.call(0.75, 0.25), col, w, true)
			if kind == "arme_lance":
				draw_colored_polygon(PackedVector2Array([p.call(0.88, 0.12),
					p.call(0.62, 0.24), p.call(0.76, 0.38)]), col)
			else:
				draw_line(p.call(0.75, 0.25), p.call(0.84, 0.16), col, w, true)
		"arme_lame":
			draw_line(p.call(0.2, 0.8), p.call(0.78, 0.22), col, w, true)
			draw_line(p.call(0.13, 0.64), p.call(0.36, 0.87), col, w, true)
			draw_polyline(PackedVector2Array([p.call(0.36, 0.6), p.call(0.68, 0.18),
				p.call(0.88, 0.12), p.call(0.82, 0.32), p.call(0.4, 0.64)]), col, w, true)
		"arme_masse":
			draw_line(p.call(0.2, 0.84), p.call(0.62, 0.42), col, w, true)
			draw_colored_polygon(PackedVector2Array([p.call(0.38, 0.32), p.call(0.65, 0.12),
				p.call(0.88, 0.35), p.call(0.68, 0.62)]), col)
		"arme_arc":
			draw_arc(p.call(0.3, 0.5), s * 0.38, -PI * 0.5, PI * 0.5, 24, col, w, true)
			draw_line(p.call(0.3, 0.12), p.call(0.3, 0.88), col, w * 0.5, true)
			draw_line(p.call(0.15, 0.5), p.call(0.88, 0.5), col, w * 0.7, true)
		"arme_fronde":
			draw_polyline(PackedVector2Array([p.call(0.22, 0.12), p.call(0.4, 0.78),
				p.call(0.6, 0.78), p.call(0.78, 0.12)]), col, w, true)
			draw_circle(p.call(0.5, 0.74), s * 0.13, col)
		"arme_torche":
			draw_line(p.call(0.3, 0.88), p.call(0.6, 0.42), col, w, true)
			draw_polyline(PackedVector2Array([p.call(0.5, 0.45), p.call(0.43, 0.25),
				p.call(0.68, 0.1), p.call(0.8, 0.3), p.call(0.7, 0.47)]), col, w, true)
		"arme_mains":
			draw_polyline(PackedVector2Array([p.call(0.24, 0.8), p.call(0.24, 0.4),
				p.call(0.36, 0.3), p.call(0.72, 0.3), p.call(0.8, 0.46),
				p.call(0.65, 0.8), p.call(0.24, 0.8)]), col, w, true)
