class_name EngravedIcon
extends RefCounted
## Icônes gravées de la bible (« traits fins de laiton, style gravure, une famille unique »),
## dessinées au trait par le code : aucune image, aucun droit à suivre, nettes à toute taille.
## Chaque icône tient dans un carré de côté [param s] centré sur [param c].

const KINDS: Array[String] = ["equipe", "sac", "serments", "carte", "chroniques", "reglages",
	"menu", "retour", "soins", "combat", "histoire", "tresor", "jouer", "nouveau", "materiaux",
	"feu", "attendre", "forge", "bestiaire", "photo"]


static func draw(ci: CanvasItem, kind: String, c: Vector2, s: float, color: Color, w: float) -> void:
	var h := s / 2.0
	match kind:
		"equipe":
			ci.draw_arc(c + Vector2(-h * 0.32, -h * 0.38), h * 0.26, 0, TAU, 32, color, w, true)
			ci.draw_arc(c + Vector2(h * 0.34, -h * 0.3), h * 0.22, 0, TAU, 32, color, w, true)
			ci.draw_arc(c + Vector2(-h * 0.32, h * 0.62), h * 0.58, PI, TAU, 24, color, w, true)
			ci.draw_arc(c + Vector2(h * 0.34, h * 0.62), h * 0.5, PI + 0.5, TAU, 20, color, w, true)
		"sac":
			var body := PackedVector2Array([c + Vector2(-h * 0.62, -h * 0.2), c + Vector2(h * 0.62, -h * 0.2),
				c + Vector2(h * 0.72, h * 0.8), c + Vector2(-h * 0.72, h * 0.8), c + Vector2(-h * 0.62, -h * 0.2)])
			ci.draw_polyline(body, color, w, true)
			ci.draw_arc(c + Vector2(0, -h * 0.2), h * 0.36, PI, TAU, 20, color, w, true)
		"serments":
			ci.draw_line(c + Vector2(0, -h * 0.9), c + Vector2(0, h * 0.8), color, w, true)
			ci.draw_line(c + Vector2(-h * 0.8, -h * 0.55), c + Vector2(h * 0.8, -h * 0.55), color, w, true)
			ci.draw_line(c + Vector2(-h * 0.4, h * 0.8), c + Vector2(h * 0.4, h * 0.8), color, w, true)
			for side in [-1.0, 1.0]:
				var top := c + Vector2(side * h * 0.65, -h * 0.55)
				ci.draw_polyline(PackedVector2Array([top, top + Vector2(-h * 0.28, h * 0.6),
					top + Vector2(h * 0.28, h * 0.6), top]), color, w, true)
		"carte":
			var xs := [-0.8, -0.27, 0.27, 0.8]
			var ys := [-0.6, -0.8, -0.6, -0.8]
			var top := PackedVector2Array()
			var bottom := PackedVector2Array()
			for i in 4:
				top.append(c + Vector2(xs[i] * h, ys[i] * h))
				bottom.append(c + Vector2(xs[i] * h, (ys[i] + 1.5) * h))
			ci.draw_polyline(top, color, w, true)
			ci.draw_polyline(bottom, color, w, true)
			for i in 4:
				ci.draw_line(top[i], bottom[i], color, w, true)
		"chroniques":
			var page := PackedVector2Array([c + Vector2(-h * 0.6, -h * 0.85), c + Vector2(h * 0.3, -h * 0.85),
				c + Vector2(h * 0.62, -h * 0.52), c + Vector2(h * 0.62, h * 0.85), c + Vector2(-h * 0.6, h * 0.85),
				c + Vector2(-h * 0.6, -h * 0.85)])
			ci.draw_polyline(page, color, w, true)
			ci.draw_polyline(PackedVector2Array([c + Vector2(h * 0.3, -h * 0.85), c + Vector2(h * 0.3, -h * 0.52),
				c + Vector2(h * 0.62, -h * 0.52)]), color, w, true)
			for y in [-0.15, 0.2, 0.55]:
				ci.draw_line(c + Vector2(-h * 0.35, y * h), c + Vector2(h * 0.38, y * h), color, w, true)
		"reglages":
			ci.draw_arc(c, h * 0.32, 0, TAU, 32, color, w, true)
			for i in 8:
				var d := Vector2.RIGHT.rotated(i * TAU / 8.0)
				ci.draw_line(c + d * h * 0.55, c + d * h * 0.85, color, w, true)
		"menu":
			for y in [-0.45, 0.0, 0.45]:
				ci.draw_line(c + Vector2(-h * 0.6, y * h), c + Vector2(h * 0.6, y * h), color, w, true)
		"retour":
			ci.draw_polyline(PackedVector2Array([c + Vector2(h * 0.25, -h * 0.6), c + Vector2(-h * 0.35, 0),
				c + Vector2(h * 0.25, h * 0.6)]), color, w, true)
		"jouer":
			ci.draw_polyline(PackedVector2Array([c + Vector2(-h * 0.4, -h * 0.65), c + Vector2(h * 0.6, 0),
				c + Vector2(-h * 0.4, h * 0.65), c + Vector2(-h * 0.4, -h * 0.65)]), color, w, true)
		"nouveau":
			# Soleil levant sur l'horizon (un soleil entier ressemblait aux réglages, contrôle du 12/12).
			var o := c + Vector2(0, h * 0.35)
			ci.draw_line(o + Vector2(-h * 0.85, 0), o + Vector2(h * 0.85, 0), color, w, true)
			ci.draw_arc(o, h * 0.38, PI, TAU, 20, color, w, true)
			for i in 5:
				var d := Vector2.LEFT.rotated(i * PI / 4.0)
				ci.draw_line(o + d * h * 0.58, o + d * h * 0.85, color, w, true)
		"soins":
			ci.draw_arc(c + Vector2(0, h * 0.25), h * 0.5, -0.35, PI + 0.35, 24, color, w, true)
			ci.draw_polyline(PackedVector2Array([c + Vector2(-h * 0.47, h * 0.08), c + Vector2(0, -h * 0.85),
				c + Vector2(h * 0.47, h * 0.08)]), color, w, true)
		"combat":
			ci.draw_polyline(PackedVector2Array([c + Vector2(h * 0.2, -h * 0.9), c + Vector2(-h * 0.4, h * 0.1),
				c + Vector2(h * 0.1, h * 0.1), c + Vector2(-h * 0.2, h * 0.9), c + Vector2(h * 0.45, -h * 0.15),
				c + Vector2(-h * 0.05, -h * 0.15), c + Vector2(h * 0.2, -h * 0.9)]), color, w, true)
		"histoire":
			ci.draw_arc(c + Vector2(0, -h * 0.45), h * 0.32, 0, TAU, 28, color, w, true)
			ci.draw_line(c + Vector2(0, -h * 0.13), c + Vector2(0, h * 0.9), color, w, true)
			ci.draw_line(c + Vector2(0, h * 0.45), c + Vector2(h * 0.32, h * 0.45), color, w, true)
			ci.draw_line(c + Vector2(0, h * 0.75), c + Vector2(h * 0.22, h * 0.75), color, w, true)
		"tresor":
			var gem := PackedVector2Array([c + Vector2(-h * 0.75, -h * 0.25), c + Vector2(-h * 0.4, -h * 0.7),
				c + Vector2(h * 0.4, -h * 0.7), c + Vector2(h * 0.75, -h * 0.25), c + Vector2(0, h * 0.85),
				c + Vector2(-h * 0.75, -h * 0.25), c + Vector2(h * 0.75, -h * 0.25)])
			ci.draw_polyline(gem, color, w, true)
		"materiaux":
			ci.draw_line(c + Vector2(0, h * 0.9), c + Vector2(0, -h * 0.2), color, w, true)
			for side in [-1.0, 1.0]:
				for y in [0.45, -0.05]:
					var base := c + Vector2(0, h * y)
					ci.draw_polyline(PackedVector2Array([base, base + Vector2(side * h * 0.55, -h * 0.35),
						base + Vector2(side * h * 0.2, -h * 0.5), base]), color, w, true)
			ci.draw_arc(c + Vector2(0, -h * 0.5), h * 0.28, 0, TAU, 20, color, w, true)
		"feu":
			ci.draw_polyline(PackedVector2Array([c + Vector2(0, -h * 0.9), c + Vector2(h * 0.5, h * 0.05),
				c + Vector2(h * 0.3, h * 0.55), c + Vector2(-h * 0.3, h * 0.55), c + Vector2(-h * 0.5, h * 0.05),
				c + Vector2(0, -h * 0.9)]), color, w, true)
			ci.draw_line(c + Vector2(-h * 0.75, h * 0.8), c + Vector2(h * 0.75, h * 0.8), color, w, true)
		"attendre":
			ci.draw_arc(c + Vector2(-h * 0.15, 0), h * 0.6, PI * 0.35, PI * 1.65, 28, color, w, true)
			ci.draw_arc(c + Vector2(h * 0.2, -h * 0.1), h * 0.42, PI * 0.55, PI * 1.45, 20, color, w, true)
			ci.draw_line(c + Vector2(h * 0.55, h * 0.45), c + Vector2(h * 0.85, h * 0.75), color, w, true)
		"forge":
			ci.draw_polyline(PackedVector2Array([c + Vector2(-h * 0.85, -h * 0.1), c + Vector2(h * 0.85, -h * 0.1),
				c + Vector2(h * 0.5, h * 0.25), c + Vector2(-h * 0.5, h * 0.25), c + Vector2(-h * 0.85, -h * 0.1)]),
				color, w, true)
			ci.draw_line(c + Vector2(-h * 0.25, h * 0.25), c + Vector2(-h * 0.4, h * 0.85), color, w, true)
			ci.draw_line(c + Vector2(h * 0.25, h * 0.25), c + Vector2(h * 0.4, h * 0.85), color, w, true)
			ci.draw_line(c + Vector2(-h * 0.2, -h * 0.35), c + Vector2(h * 0.4, -h * 0.9), color, w, true)
		"bestiaire":
			# Empreinte de bête : le coussinet et quatre doigts griffus.
			var pad := PackedVector2Array()
			for i in 25:
				var a := TAU * i / 24.0
				pad.append(c + Vector2(cos(a) * h * 0.46, h * 0.38 + sin(a) * h * 0.36))
			ci.draw_polyline(pad, color, w, true)
			for t: Vector2 in [Vector2(-0.68, -0.18), Vector2(-0.27, -0.6), Vector2(0.27, -0.6), Vector2(0.68, -0.18)]:
				var toe := c + t * h
				ci.draw_arc(toe, h * 0.17, 0, TAU, 18, color, w, true)
				ci.draw_line(toe + t.normalized() * h * 0.17, toe + t.normalized() * h * 0.36, color, w, true)
		"photo":
			# Boîtier d'appareil à soufflet : corps, viseur, objectif à deux bagues.
			var box := PackedVector2Array([c + Vector2(-h * 0.85, -h * 0.45), c + Vector2(-h * 0.3, -h * 0.45),
				c + Vector2(-h * 0.18, -h * 0.68), c + Vector2(h * 0.18, -h * 0.68), c + Vector2(h * 0.3, -h * 0.45),
				c + Vector2(h * 0.85, -h * 0.45), c + Vector2(h * 0.85, h * 0.62), c + Vector2(-h * 0.85, h * 0.62),
				c + Vector2(-h * 0.85, -h * 0.45)])
			ci.draw_polyline(box, color, w, true)
			ci.draw_arc(c + Vector2(0, h * 0.08), h * 0.36, 0, TAU, 32, color, w, true)
			ci.draw_arc(c + Vector2(0, h * 0.08), h * 0.16, 0, TAU, 20, color, w, true)
			ci.draw_line(c + Vector2(h * 0.55, -h * 0.28), c + Vector2(h * 0.7, -h * 0.28), color, w, true)
		_:
			ci.draw_arc(c, h * 0.5, 0, TAU, 24, color, w, true)


## Chevron gravé du palais (ornement des titres et séparateurs, jamais sur un bouton) : deux
## filets de [param half_width] de part et d'autre d'un petit losange turquoise.
static func chevron(ci: CanvasItem, c: Vector2, half_width: float, line: Color, gem: Color, w: float) -> void:
	var g := 7.0
	ci.draw_line(c + Vector2(-half_width, 0), c + Vector2(-g * 2.2, 0), line, w, true)
	ci.draw_line(c + Vector2(g * 2.2, 0), c + Vector2(half_width, 0), line, w, true)
	for dx in [-g * 1.1, g * 1.1]:
		var p := c + Vector2(dx, 0)
		ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -g * 0.8), p + Vector2(g * 0.8, 0),
			p + Vector2(0, g * 0.8), p + Vector2(-g * 0.8, 0)]), gem if dx < 0 else line)
