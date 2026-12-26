class_name TrailField
extends RefCounted
## Terrain d'un lieu tracé ([TrailLayout]) sur une grille d'un mètre qui couvre le lieu et sa
## marge : distance au bord praticable (`f`, négative dedans), hauteur du sol où l'on marche
## (`height`, pour la collision) et hauteur du sol visible (`ground` : les ravins plongent sous
## les ponts). Le contour f = 0 donne les bords invisibles ([method contour]).
## Logique pure, calculée une fois au chargement du lieu.

## Taille d'une case, en mètres [D] (collision et maillage du terrain).
const CELL: float = 1.0
## Au-delà de cette distance au tracé, la grille garde la valeur de la case remplie la plus
## proche [D].
const REACH: float = 12.0

var trail: TrailLayout
## Coin (x, z) de la première case et nombre de points de grille sur x et z.
var origin: Vector2 = Vector2.ZERO
var columns: int = 0
var rows: int = 0
var f: PackedFloat32Array = PackedFloat32Array()
var height: PackedFloat32Array = PackedFloat32Array()
var ground: PackedFloat32Array = PackedFloat32Array()
var _base: PackedFloat32Array = PackedFloat32Array()
var _hung: PackedByteArray = PackedByteArray()
## Eaux où l'on nage : distance au bord de l'eau ouverte (négative dedans), INF ailleurs.
var _swim_d: PackedFloat32Array = PackedFloat32Array()
var _noise: FastNoiseLite


## Terrain de [param trail] pour un lieu de [param size] (largeur x, profondeur z), centré.
static func build(trail: TrailLayout, size: Vector2) -> TrailField:
	var field := TrailField.new()
	field.trail = trail
	var half := size / 2.0 + Vector2.ONE * trail.marge
	field.columns = int(ceil(half.x * 2.0 / CELL)) + 1
	field.rows = int(ceil(half.y * 2.0 / CELL)) + 1
	field.origin = -Vector2((field.columns - 1) * CELL, (field.rows - 1) * CELL) / 2.0
	field._noise = FastNoiseLite.new()
	field._noise.seed = 7
	field._noise.frequency = 0.09
	field._rasterize()
	field._fill_far()
	field._blend_levels()
	field._mark_swim()
	field._shape()
	field._open_swim()
	return field


func index(column: int, row: int) -> int:
	return row * columns + column


func point(column: int, row: int) -> Vector2:
	return origin + Vector2(column, row) * CELL


## Distance de chaque point de grille au tracé, et hauteur de la voie la plus proche : chaque
## segment ne touche que les cases à sa portée.
func _rasterize() -> void:
	var count := columns * rows
	f.resize(count)
	f.fill(INF)
	_base.resize(count)
	_base.fill(0.0)
	_hung.resize(count)
	_hung.fill(0)
	for v in trail.voies:
		var half: float = v.largeur / 2.0 + v.accotement
		var samples: PackedVector3Array = v.samples
		for i in range(1, samples.size()):
			var a := samples[i - 1]
			var b := samples[i]
			var lo := Vector2(minf(a.x, b.x), minf(a.z, b.z)) - Vector2.ONE * (half + REACH)
			var hi := Vector2(maxf(a.x, b.x), maxf(a.z, b.z)) + Vector2.ONE * (half + REACH)
			_each_cell(lo, hi, func(k: int, at: Vector2) -> void:
				var hit := TrailLayout.closest_on_segment(at, a, b)
				var d: float = hit.z - half
				if d < f[k]:
					f[k] = d
					_base[k] = hit.y
					_hung[k] = 1 if v.suspendu else 0)
	# Une clairière est un palier : dans son disque, sa hauteur l'emporte (sauf sous un pont).
	var inside := PackedFloat32Array()
	inside.resize(f.size())
	inside.fill(INF)
	for c in trail.clairieres:
		var reach := Vector2.ONE * (float(c.rayon) + REACH)
		_each_cell(c.centre - reach, c.centre + reach, func(k: int, at: Vector2) -> void:
			var d: float = at.distance_to(c.centre) - float(c.rayon)
			if d <= 0.0 and d < inside[k] and _hung[k] == 0:
				inside[k] = d
				_base[k] = float(c.y)
			if d < f[k]:
				f[k] = d
				if inside[k] == INF:
					_base[k] = float(c.y)
					_hung[k] = 0)



## Eaux où l'on nage : lit des ravins « nage » et disques de `trace.nages` ({centre, rayon}).
## Marquées ici, ouvertes après le relief ([method _shape]) : leur sol reste celui du dehors
## (fond du lit, talus sous l'eau), mais elles deviennent praticables (pas de bord invisible).
func _mark_swim() -> void:
	_swim_d.resize(f.size())
	_swim_d.fill(INF)
	for r in trail.ravins:
		if not bool(r.get("nage", false)):
			continue
		var samples: PackedVector2Array = r.samples
		var half: float = float(r.largeur) / 2.0
		for i in range(1, samples.size()):
			var a := samples[i - 1]
			var b := samples[i]
			var lo := Vector2(minf(a.x, b.x), minf(a.y, b.y)) - Vector2.ONE * half
			var hi := Vector2(maxf(a.x, b.x), maxf(a.y, b.y)) + Vector2.ONE * half
			_each_cell(lo, hi, func(k: int, at: Vector2) -> void:
				var d := at.distance_to(Geometry2D.get_closest_point_to_segment(at, a, b)) - half
				if d < 0.0 and _hung[k] == 0:
					_swim_d[k] = minf(_swim_d[k], d))
	for w in trail.nages:
		var reach := Vector2.ONE * float(w.rayon)
		_each_cell(w.centre - reach, w.centre + reach, func(k: int, at: Vector2) -> void:
			var d: float = at.distance_to(w.centre) - float(w.rayon)
			if d < 0.0 and _hung[k] == 0:
				_swim_d[k] = minf(_swim_d[k], d))


## Ouvre les eaux marquées : praticables, sol inchangé.
func _open_swim() -> void:
	for k in f.size():
		if _swim_d[k] < 0.0:
			f[k] = minf(f[k], _swim_d[k])


## Vrai si l'on peut nager en (x, z) (eau ouverte du tracé).
func swim_open(at: Vector2) -> bool:
	return sample(_swim_d, at) < 0.0 if not _swim_d.is_empty() else false

func _each_cell(lo: Vector2, hi: Vector2, visit: Callable) -> void:
	var c0 := clampi(int(floor((lo.x - origin.x) / CELL)), 0, columns - 1)
	var c1 := clampi(int(ceil((hi.x - origin.x) / CELL)), 0, columns - 1)
	var r0 := clampi(int(floor((lo.y - origin.y) / CELL)), 0, rows - 1)
	var r1 := clampi(int(ceil((hi.y - origin.y) / CELL)), 0, rows - 1)
	for row in range(r0, r1 + 1):
		for column in range(c0, c1 + 1):
			visit.call(index(column, row), point(column, row))


## Cases hors de portée : la hauteur de la case remplie la plus proche (parcours en largeur).
func _fill_far() -> void:
	var queue: Array[int] = []
	for k in f.size():
		if f[k] != INF:
			queue.append(k)
	if queue.is_empty():
		f.fill(REACH)
		return
	var head := 0
	while head < queue.size():
		var k := queue[head]
		head += 1
		var column := k % columns
		var row := k / columns
		for step: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var c := column + step.x
			var r := row + step.y
			if c < 0 or r < 0 or c >= columns or r >= rows:
				continue
			var n := index(c, r)
			if f[n] == INF:
				f[n] = maxf(f[k], REACH)
				_base[n] = _base[k]
				queue.append(n)


## Entre des paliers de hauteurs différentes, le sol passe de l'un à l'autre en pente douce au lieu
## d'une marche à mi-chemin : les cases praticables sont fixes, les autres prennent la moyenne de
## leurs voisines ([member TrailLayout.lissage] fois).
func _blend_levels() -> void:
	for turn in trail.lissage:
		for row in range(1, rows - 1):
			for column in range(1, columns - 1):
				var k := index(column, row)
				if f[k] > 0.0:
					_base[k] = (_base[k - 1] + _base[k + 1] + _base[k - columns]
						+ _base[k + columns]) * 0.25


## Hauteurs : la voie dedans ; dehors, le talus monte avec la distance et ondule ; les ravins
## creusent le sol visible, et la collision aussi hors des voies.
func _shape() -> void:
	height.resize(f.size())
	ground.resize(f.size())
	var rise: float = trail.talus.hauteur
	var span: float = maxf(0.1, trail.talus.largeur)
	var bumps: float = trail.talus.bruit
	# Retombée au bord du terrain (voie C, lot C2) : le sol redescend vers le bord du lieu au lieu
	# d'y finir en plateau ; le bord naturel ([FarEdge]) prend la suite jusqu'aux nuages.
	var fall := float(trail.talus.get("chute", 0.0))
	var fall_span := maxf(0.1, float(trail.talus.get("retombee", 8.0)))
	var far_corner := origin + Vector2(columns - 1, rows - 1) * CELL
	for k in f.size():
		var at := point(k % columns, k / columns)
		var d := f[k]
		var y := _base[k]
		if d > 0.0:
			var ramp := smoothstep(0.0, span, d)
			y += rise * ramp + bumps * _noise.get_noise_2dv(at) * smoothstep(0.0, 2.0, d)
			if fall > 0.0:
				var border := minf(minf(at.x - origin.x, far_corner.x - at.x),
					minf(at.y - origin.y, far_corner.y - at.y))
				y -= fall * (1.0 - smoothstep(0.0, fall_span, border)) * smoothstep(0.0, span, d)
			y += _shaped(at) * smoothstep(0.0, span * 0.5, d)
		var dip := _ravine_depth(at)
		var walk := d <= 0.0
		height[k] = y - dip if not walk else y
		ground[k] = y - dip if (not walk or _hung[k] == 1) else y


## Retouches du relief hors du praticable (`trace.reliefs` : [{centre [x, z], rayon, hauteur}], hauteur négative pour
## creuser) : une vue dégagée, une selle comblée ; ni la voie ni ses bords ne bougent.
func _shaped(at: Vector2) -> float:
	var sum := 0.0
	for r: Dictionary in trail.data.get("reliefs", []):
		var away := at.distance_to(Vector2(r.centre[0], r.centre[1])) / float(r.rayon)
		sum += float(r.hauteur) * (1.0 - smoothstep(0.35, 1.0, away))
	return sum


func _ravine_depth(at: Vector2) -> float:
	var deepest := 0.0
	for r in trail.ravins:
		var samples: PackedVector2Array = r.samples
		var half: float = float(r.largeur) / 2.0
		for i in range(1, samples.size()):
			var closest := Geometry2D.get_closest_point_to_segment(at, samples[i - 1], samples[i])
			var d := at.distance_to(closest)
			if d < half:
				var profile := 1.0 - pow(d / half, 2.0)
				deepest = maxf(deepest, float(r.profondeur) * profile)
	return deepest


## Valeur de [param values] en (x, z), interpolée entre les quatre points de grille voisins.
func sample(values: PackedFloat32Array, at: Vector2) -> float:
	var g := (at - origin) / CELL
	var c := clampi(int(floor(g.x)), 0, columns - 2)
	var r := clampi(int(floor(g.y)), 0, rows - 2)
	var u := clampf(g.x - c, 0.0, 1.0)
	var v := clampf(g.y - r, 0.0, 1.0)
	var top := lerpf(values[index(c, r)], values[index(c + 1, r)], u)
	var bottom := lerpf(values[index(c, r + 1)], values[index(c + 1, r + 1)], u)
	return lerpf(top, bottom, v)


## Hauteur du sol où l'on marche en (x, z) : exacte sur les voies et les clairières.
func height_at(at: Vector2) -> float:
	var p := trail.probe(at)
	if float(p.f) <= 0.0:
		return float(p.y)
	return sample(height, at)


## Bords du praticable (f = 0) par carrés marchants : des segments [a, b, a, b…] sur le plan.
func contour() -> PackedVector2Array:
	var out := PackedVector2Array()
	for row in rows - 1:
		for column in columns - 1:
			var corners := [index(column, row), index(column + 1, row), index(column + 1, row + 1),
				index(column, row + 1)]
			var inside := 0
			for i in 4:
				if f[corners[i]] <= 0.0:
					inside |= 1 << i
			if inside == 0 or inside == 15:
				continue
			var pts := [point(column, row), point(column + 1, row), point(column + 1, row + 1),
				point(column, row + 1)]
			var cuts: Array[Vector2] = []
			for i in 4:
				var j := (i + 1) % 4
				var fa: float = f[corners[i]]
				var fb: float = f[corners[j]]
				if (fa <= 0.0) != (fb <= 0.0):
					var t := fa / (fa - fb)
					cuts.append((pts[i] as Vector2).lerp(pts[j], t))
			# Deux coupes : un segment ; quatre (case en selle) : deux segments, appariés selon le
			# centre de la case.
			if cuts.size() == 2:
				out.append_array([cuts[0], cuts[1]])
			elif cuts.size() == 4:
				var centre := (f[corners[0]] + f[corners[1]] + f[corners[2]] + f[corners[3]]) / 4.0
				if (centre <= 0.0) == (f[corners[0]] <= 0.0):
					out.append_array([cuts[0], cuts[1], cuts[2], cuts[3]])
				else:
					out.append_array([cuts[0], cuts[3], cuts[1], cuts[2]])
	return out


## Points semés hors du praticable, à une distance du bord comprise dans [param gap] (min, max) :
## une graine par case de [param spacing] mètres, décalée au hasard (graine [param seed]), dans
## le lieu et sa marge. Chaque point : (x, angle en radians, z).
func scatter(gap: Vector2, spacing: float, seed: int) -> PackedVector3Array:
	var out := PackedVector3Array()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var span := Vector2((columns - 1) * CELL, (rows - 1) * CELL)
	var count := Vector2i(int(span.x / spacing), int(span.y / spacing))
	for j in count.y:
		for i in count.x:
			var at := origin + Vector2(i + rng.randf(), j + rng.randf()) * spacing
			var turn := rng.randf() * TAU
			var d := sample(f, at)
			if d >= gap.x and d <= gap.y:
				out.append(Vector3(at.x, turn, at.y))
	return out
