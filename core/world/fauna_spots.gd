class_name FaunaSpots
extends RefCounted
## Où poser la faune d'un lieu ([FaunaCatalog]) : au sol hors du chemin ou sur ses bords, dans
## une eau assez profonde, au-dessus du lieu. Logique pure, sans hasard (graine du lieu).

## Pente maximale d'un endroit où une bête se tient (dénivelé par mètre) [D].
const MAX_SLOPE: float = 0.55
## Distance minimale à l'arrivée de Kamé : rien ne fuit dès l'entrée [D].
const SPAWN_CLEAR: float = 9.0
## Pas de la grille des eaux, en mètres [D].
const WATER_STEP: float = 2.0
## Débord admis au-delà du lieu (dans sa marge visible), en mètres [D].
const OUTSIDE: float = 6.0


## Hauteur du sol visible en [param at] (les ravins plongent sous les ponts), 0 sans tracé.
static func visible_ground(layout: RoomLayout, at: Vector2) -> float:
	var field := layout.field()
	return field.sample(field.ground, at) if field != null else 0.0


## Eaux du lieu : zones dont la surface est de l'eau ; chacune {centre, taille, y}.
static func waters(layout: RoomLayout, surfaces: Array[String]) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for zone: Dictionary in layout.data.get("zones", []):
		if not String(zone.get("surface", "")) in surfaces:
			continue
		var at: Array = zone.get("centre", [0.0, 0.0])
		var size: Array = zone.get("taille", [1.0, 1.0])
		out.append({"centre": Vector2(at[0], at[1]), "taille": Vector2(size[0], size[1]),
			"y": float(zone.get("y", zone.get("hauteur", 0.04)))})
	return out


## Surface d'eau visible en [param at] (hauteur), ou NAN s'il n'y a pas d'eau à au moins
## [param depth] mètres au-dessus du sol.
static func water_top(layout: RoomLayout, waters_list: Array[Dictionary], at: Vector2,
		depth: float) -> float:
	for w in waters_list:
		var half: Vector2 = w.taille / 2.0
		var d: Vector2 = (at - w.centre).abs()
		if d.x <= half.x and d.y <= half.y and visible_ground(layout, at) <= float(w.y) - depth:
			return float(w.y)
	return NAN


## [param count] endroits au sol d'un lieu tracé, à une distance du bord praticable comprise
## dans [param band] (négative = sur le chemin), à [param gap] mètres les uns des autres, loin
## de l'arrivée et hors de l'eau. Chaque endroit : (x, hauteur du sol visible, z). Vide sans tracé.
static func ground(layout: RoomLayout, waters_list: Array[Dictionary], count: int, band: Vector2,
		gap: float, seed: int) -> Array[Vector3]:
	var out: Array[Vector3] = []
	var field := layout.field()
	if field == null or count <= 0:
		return out
	var spawn := Vector2(layout.spawn.x, layout.spawn.z)
	var candidates := _shuffled(field.scatter(band, 2.0, seed), seed)
	for c in candidates:
		var at := Vector2(c.x, c.z)
		if not layout.inside(at, -OUTSIDE) or at.distance_to(spawn) < SPAWN_CLEAR:
			continue
		if not is_nan(water_top(layout, waters_list, at, 0.05)) or _slope(layout, at) > MAX_SLOPE:
			continue
		if _crowded(out, at, gap):
			continue
		out.append(Vector3(at.x, visible_ground(layout, at), at.y))
		if out.size() >= count:
			break
	return out


## [param count] endroits dans l'eau, à [param depth] mètres de fond au moins et [param gap]
## mètres les uns des autres. Chaque endroit : (x, hauteur de la surface, z).
static func water(layout: RoomLayout, waters_list: Array[Dictionary], count: int, depth: float,
		gap: float, seed: int) -> Array[Vector3]:
	var grid := PackedVector3Array()
	for w in waters_list:
		var half: Vector2 = w.taille / 2.0
		var x := -half.x + WATER_STEP / 2.0
		while x < half.x:
			var z := -half.y + WATER_STEP / 2.0
			while z < half.y:
				grid.append(Vector3(w.centre.x + x, 0.0, w.centre.y + z))
				z += WATER_STEP
			x += WATER_STEP
	var spawn := Vector2(layout.spawn.x, layout.spawn.z)
	var out: Array[Vector3] = []
	for c in _shuffled(grid, seed):
		var at := Vector2(c.x, c.z)
		if out.size() >= count:
			break
		if not layout.inside(at, -OUTSIDE) or at.distance_to(spawn) < SPAWN_CLEAR * 0.5:
			continue
		var top := water_top(layout, waters_list, at, depth)
		if is_nan(top) or _crowded(out, at, gap):
			continue
		out.append(Vector3(at.x, top, at.y))
	return out


## Centre d'un trajet dans le ciel : un point du lieu, tiré de la graine (y = 0).
static func sky_centre(layout: RoomLayout, seed: int) -> Vector3:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	return Vector3(rng.randf_range(-0.3, 0.3) * layout.size.x, 0.0,
		rng.randf_range(-0.3, 0.3) * layout.size.z)


## [param count] foyers d'insectes : sur le chemin et ses bords (lieu tracé), ou dans la salle
## (sinon). Chaque foyer : (x, hauteur du sol visible, z).
static func swarm_homes(layout: RoomLayout, waters_list: Array[Dictionary], count: int,
		near_water: bool, seed: int) -> Array[Vector3]:
	if near_water:
		var shore: Array[Vector3] = []
		for w in water(layout, waters_list, count * 4, 0.05, 5.0, seed):
			shore.append(w)
			if shore.size() >= count:
				break
		return shore
	if layout.field() != null:
		return ground(layout, waters_list, count, Vector2(-3.0, 4.0), 5.0, seed)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var out: Array[Vector3] = []
	for i in count:
		out.append(Vector3(rng.randf_range(-0.35, 0.35) * layout.size.x, 0.0,
			rng.randf_range(-0.35, 0.35) * layout.size.z))
	return out


static func _slope(layout: RoomLayout, at: Vector2) -> float:
	var dx := visible_ground(layout, at + Vector2(1, 0)) - visible_ground(layout, at - Vector2(1, 0))
	var dz := visible_ground(layout, at + Vector2(0, 1)) - visible_ground(layout, at - Vector2(0, 1))
	return Vector2(dx, dz).length() / 2.0


static func _crowded(taken: Array[Vector3], at: Vector2, gap: float) -> bool:
	for t in taken:
		if Vector2(t.x, t.z).distance_to(at) < gap:
			return true
	return false


static func _shuffled(points: PackedVector3Array, seed: int) -> Array[Vector3]:
	var out: Array[Vector3] = []
	out.assign(points)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed ^ 0x5bd1e995
	for i in range(out.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp := out[i]
		out[i] = out[j]
		out[j] = tmp
	return out
