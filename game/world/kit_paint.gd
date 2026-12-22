class_name KitPaint
extends RefCounted
## Pièces unies d'une bâtisse ([KitVillage]) réunies en un seul maillage coloré par sommet, donc un
## seul appel de dessin : encadrement de porte, frises peintes, bûches, clôtures. Chaque face reçoit
## une direction « dehors » qui règle son sens et sa normale.

var tool := SurfaceTool.new()


func _init() -> void:
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)


func mesh() -> ArrayMesh:
	return tool.commit()


## Triangle ou polygone convexe [param points], visible depuis [param out]. [param weights] : alpha de
## chaque sommet (le ballant d'un tissu), 1 par défaut.
func face(points: Array, color: Color, out: Vector3, weights: Array = []) -> void:
	var a: Vector3 = points[0]
	var b: Vector3 = points[1]
	var c: Vector3 = points[2]
	var cross: Vector3 = (b - a).cross(c - a)
	var normal := cross.normalized()
	var flip := normal.dot(out) > 0.0
	if not flip:
		normal = -normal
	for k in range(1, points.size() - 1):
		for i: int in ([0, k + 1, k] if flip else [0, k, k + 1]):
			tool.set_color(Color(color, float(weights[i]) if not weights.is_empty() else 1.0))
			tool.set_normal(normal)
			tool.add_vertex(points[i])


## Boîte de [param size] centrée en [param at], tournée par [param basis] ; sans dessous.
func box(at: Vector3, size: Vector3, color: Color, basis: Basis = Basis.IDENTITY) -> void:
	var h := size / 2.0
	for axis: Array in [[Vector3.RIGHT, Vector3.UP, Vector3.BACK], [Vector3.UP, Vector3.BACK, Vector3.RIGHT],
			[Vector3.BACK, Vector3.RIGHT, Vector3.UP]]:
		for side: float in [-1.0, 1.0]:
			var out: Vector3 = axis[0] * side
			var u: Vector3 = axis[1]
			var v: Vector3 = axis[2]
			var corners: Array = []
			for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				corners.append(at + basis * ((out + u * c.x + v * c.y) * h))
			face(corners, color.darkened(0.12) if side < 0.0 else color, basis * out)


## Bûche ou piquet de [param from] à [param to] : six pans, bouts coupés plus clairs.
func pole(from: Vector3, to: Vector3, radius: float, color: Color, cut: Color, thin: float = 1.0) -> void:
	var along := (to - from).normalized()
	var side := along.cross(Vector3.UP if absf(along.y) < 0.9 else Vector3.RIGHT).normalized()
	var up := side.cross(along)
	var a: Array = []
	var b: Array = []
	for i in 6:
		var out := side * cos(TAU * i / 6.0) + up * sin(TAU * i / 6.0)
		a.append(from + out * radius)
		b.append(to + out * radius * thin)
	for i in 6:
		var j := (i + 1) % 6
		var out := side * cos(TAU * (i + 0.5) / 6.0) + up * sin(TAU * (i + 0.5) / 6.0)
		face([a[i], a[j], b[j], b[i]], color.darkened(0.08 * (i % 3)), out)
	face(a, cut, -along)
	face(b, cut, along)


## Bûche fendue à la hache de [param from] à [param to] : ronde, un peu irrégulière ([param seed_at]),
## avec un anneau d'écorce sombre autour de la coupe claire.
func log_end_to_end(from: Vector3, to: Vector3, radius: float, bark: Color, cut: Color, seed_at: float) -> void:
	const SIDES: int = 9
	var along := (to - from).normalized()
	var side := along.cross(Vector3.UP).normalized()
	var up := side.cross(along)
	var ring: Array[Vector3] = []
	for i in SIDES:
		var angle := TAU * i / SIDES + seed_at
		var bump := 1.0 + 0.07 * sin(angle * 2.0 + seed_at * 5.0) + 0.05 * sin(angle * 3.0 + seed_at)
		ring.append((side * cos(angle) + up * sin(angle)) * radius * bump)
	for i in SIDES:
		var a := ring[i]
		var b := ring[(i + 1) % SIDES]
		face([from + a, from + b, to + b, to + a], bark.darkened(0.07 * (i % 3)), a + b)
	for end: Array in [[from, -along], [to, along]]:
		var at: Vector3 = end[0]
		var out: Vector3 = end[1]
		face(ring.map(func(p: Vector3) -> Vector3: return at + p), bark.darkened(0.25), out)
		face(ring.map(func(p: Vector3) -> Vector3: return at + p * 0.84 + out * 0.004), cut, out)
		face(ring.map(func(p: Vector3) -> Vector3: return at + p * 0.42 + out * 0.008),
			cut.darkened(0.16), out)


## Frise peinte : [param count] motifs de [param from] à [param to] (hauteurs) le long de
## [param path] (0 à 1 → [position au sol, dehors]). Motifs : triangles, losanges, chevrons.
func frieze(path: Callable, count: int, from: float, to: float, motif: String, colors: Array) -> void:
	var h := to - from
	for i in count:
		# Peinture passée : chaque motif a pris le soleil et la pluie à sa façon.
		var worn := 0.16 * absf(sin(float(i) * 12.9898) * 43.7 - roundf(sin(float(i) * 12.9898) * 43.7))
		var ground: Color = (colors[0] as Color).darkened(worn)
		var left: Array = path.call(float(i) / count)
		var right: Array = path.call(float(i + 1) / count)
		var out: Vector3 = ((left[1] as Vector3) + right[1]).normalized()
		var at := func(u: float, v: float, lift: float) -> Vector3:
			return (left[0] as Vector3).lerp(right[0], u) + Vector3.UP * (from + h * v) + out * lift
		var ink: Color = (colors[1 + i % (colors.size() - 1)] as Color).lerp(ground, worn * 1.6)
		face([at.call(0, 0, 0), at.call(1, 0, 0), at.call(1, 1, 0), at.call(0, 1, 0)], ground, out)
		for edge: Array in [[0.0, 0.1], [0.9, 1.0]]:
			face([at.call(0, edge[0], 0.006), at.call(1, edge[0], 0.006), at.call(1, edge[1], 0.006),
				at.call(0, edge[1], 0.006)], colors[-1], out)
		match motif:
			"losanges":
				face([at.call(0.5, 0.14, 0.006), at.call(0.94, 0.5, 0.006), at.call(0.5, 0.86, 0.006),
					at.call(0.06, 0.5, 0.006)], ink, out)
				face([at.call(0.5, 0.36, 0.011), at.call(0.68, 0.5, 0.011), at.call(0.5, 0.64, 0.011),
					at.call(0.32, 0.5, 0.011)], ground, out)
			"chevrons":
				for k in 2:
					var low := 0.14 + 0.36 * k
					for half: Array in [[0.0, 0.5], [1.0, 0.5]]:
						face([at.call(half[0], low, 0.006), at.call(half[1], low + 0.2, 0.006),
							at.call(half[1], low + 0.36, 0.006), at.call(half[0], low + 0.16, 0.006)], ink, out)
			_:
				face([at.call(0.04, 0.14, 0.006), at.call(0.96, 0.14, 0.006), at.call(0.5, 0.86, 0.006)],
					ink, out)
