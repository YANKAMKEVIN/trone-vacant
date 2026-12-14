class_name Drift2D
extends Node2D
## Petites vies légères d'un lieu peint, dessinées en une passe : papillons, phalènes autour des
## flammes, feuilles et pétales qui tombent, poissons sous la surface. Trajets calculés depuis le
## temps (aucun nœud par bête) ; papillons et poissons s'écartent de Kamé.

## Une troupe : {genre, zone (Rect2, px de la carte), nombre, taille (px), couleurs, graine, sens}.
var troops: Array[Dictionary] = []
var hero: Node2D
var shy: float = 110.0
var _time: float = 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var view := get_canvas_transform().affine_inverse() * get_viewport_rect()
	for troop in troops:
		var zone: Rect2 = troop.zone
		if not view.grow(60.0).intersects(zone):
			continue
		for i in int(troop.nombre):
			var key := fposmod((i + 1) * 0.618 + float(troop.graine) * 0.37, 1.0)
			match str(troop.genre):
				"papillons": _butterfly(troop, zone, key, i)
				"phalenes": _moth(troop, zone, key, i)
				"feuilles": _leaf(troop, zone, key, i)
				"poissons": _fish(troop, zone, key, i)


func _color(troop: Dictionary, index: int) -> Color:
	var list: Array = troop.couleurs
	return Color(str(list[index % list.size()]))


## Point d'une promenade sans à-coups dans [param zone].
static func wander(zone: Rect2, key: float, time: float) -> Vector2:
	var a := time * (0.11 + key * 0.07) + key * 40.0
	return zone.get_center() + Vector2(sin(a) * 0.62 + sin(a * 2.7 + key * 9.0) * 0.3,
		cos(a * 1.3 + key * 5.0) * 0.6 + sin(a * 3.1) * 0.3) * zone.size * 0.5


func _away(at: Vector2) -> Vector2:
	if hero == null:
		return at
	var gap := at - (hero.position + Vector2(0, -40))
	var near := 1.0 - minf(1.0, gap.length() / shy)
	return at + gap.normalized() * near * shy * 0.8


func _butterfly(troop: Dictionary, zone: Rect2, key: float, index: int) -> void:
	var size := float(troop.taille) * (0.8 + key * 0.4)
	var at := _away(wander(zone, key, _time)) + Vector2(sin(_time * 5.0 + key * 30.0), sin(_time * 7.3 + key * 11.0) * 1.6) * size * 0.35
	var ahead := wander(zone, key, _time + 0.1) - wander(zone, key, _time)
	_wings(at, size, 0.25 + 0.75 * absf(sin(_time * (9.0 + key * 4.0) + key * 20.0)), clampf(ahead.x * 0.2, -0.7, 0.7), _color(troop, index))


func _moth(troop: Dictionary, zone: Rect2, key: float, index: int) -> void:
	var a := _time * (1.6 + key * 1.5) * (1.0 if index % 2 == 0 else -1.0) + key * TAU
	var reach := 0.65 + 0.35 * sin(_time * 0.9 + key * 17.0)
	var at := zone.get_center() + Vector2(cos(a), sin(a * 1.4) * 0.75) * zone.size * 0.5 * reach
	_wings(at, float(troop.taille), 0.3 + 0.7 * absf(sin(_time * 21.0 + key * 9.0)), sin(a) * 0.5, _color(troop, index))


func _wings(at: Vector2, size: float, open: float, tilt: float, color: Color) -> void:
	draw_set_transform(at, tilt, Vector2.ONE)
	var ink := color.darkened(0.5)
	for side: float in [-1.0, 1.0]:
		var w := side * size * open
		var top := PackedVector2Array([Vector2.ZERO, Vector2(w * 0.5, -size * 0.75), Vector2(w, -size * 0.6), Vector2(w * 0.85, -size * 0.05)])
		var low := PackedVector2Array([Vector2.ZERO, Vector2(w * 0.8, 0.0), Vector2(w * 0.62, size * 0.5), Vector2(w * 0.2, size * 0.4)])
		draw_colored_polygon(top, color)
		draw_colored_polygon(low, color.darkened(0.14))
		draw_polyline(top, ink, maxf(1.0, size * 0.09), true)
	draw_line(Vector2(0, -size * 0.4), Vector2(0, size * 0.4), ink, maxf(1.0, size * 0.16), true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _leaf(troop: Dictionary, zone: Rect2, key: float, index: int) -> void:
	var life := fposmod(_time * (0.045 + key * 0.03) + key * 3.7, 1.0)
	var size := float(troop.taille) * (0.7 + key * 0.6)
	var sway := sin(_time * 1.4 + key * 25.0)
	var column := fposmod(key * 7.3 + floorf(_time * (0.045 + key * 0.03) + key * 3.7) * 0.37, 1.0)
	var at := zone.position + Vector2(column * zone.size.x + sway * size * 2.2 + life * size * 6.0, life * zone.size.y)
	var color := _color(troop, index)
	color.a = smoothstep(0.0, 0.08, life) * smoothstep(1.0, 0.86, life)
	draw_set_transform(at, sway * 0.9 + key * TAU, Vector2(1.0, 0.35 + 0.65 * absf(cos(_time * 1.9 + key * 13.0))))
	var blade := PackedVector2Array([Vector2(-size, 0), Vector2(-size * 0.3, -size * 0.42), Vector2(size * 0.5, -size * 0.3),
		Vector2(size, 0), Vector2(size * 0.5, size * 0.3), Vector2(-size * 0.3, size * 0.42)])
	draw_colored_polygon(blade, color)
	if size > 5.0:  # un pétale ou une feuille minuscule n'a pas de nervure visible
		draw_line(Vector2(-size, 0), Vector2(size * 0.7, 0), Color(color.darkened(0.3), color.a * 0.7), 1.0, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _fish(troop: Dictionary, zone: Rect2, key: float, index: int) -> void:
	var size := float(troop.taille) * (0.75 + key * 0.5)
	var inner := zone.grow(-size)
	var at := wander(inner, key, _time * 1.5).clamp(inner.position, inner.end)
	var ahead := wander(inner, key, _time * 1.5 + 0.2) - wander(inner, key, _time * 1.5)
	draw_set_transform(at, ahead.angle(), Vector2.ONE)
	var color := _color(troop, index)
	var wag := sin(_time * 7.0 + key * 20.0) * size * 0.22
	draw_colored_polygon(PackedVector2Array([Vector2(size, 0), Vector2(size * 0.45, -size * 0.26), Vector2(-size * 0.5, -size * 0.1 + wag * 0.4),
		Vector2(-size * 1.05, -size * 0.28 + wag), Vector2(-size * 0.9, wag), Vector2(-size * 1.05, size * 0.28 + wag),
		Vector2(-size * 0.5, size * 0.1 + wag * 0.4), Vector2(size * 0.45, size * 0.26)]), color)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
