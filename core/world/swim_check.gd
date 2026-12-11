class_name SwimCheck
extends RefCounted
## Garde-fous des eaux nageables d'un lieu tracé (`trace.nages`, exploration lot 7) et
## propositions de places : un bassin touche le chemin en un seul endroit (on ne contourne pas
## à la nage un passage gardé ou fermé), reste dans le lieu, sur une eau assez profonde, sans
## objet du décor dedans.

## Pas de la grille d'examen (m) et marge autour d'un bassin où l'on regarde le chemin.
const STEP := 0.5
const RING := 2.5
## Écart au bord du lieu (m) [D] : le bassin reste loin des murs et du lointain.
const EDGE := 3.0


## Problèmes des eaux de [param layout] (vide si tout va bien).
static func problems(layout: RoomLayout, rules: SwimRules) -> Array[String]:
	var out: Array[String] = []
	if layout.trail == null:
		return out
	for w in layout.trail.nages:
		out.append_array(disc_problems(layout, rules, w.centre, float(w.rayon), str(w.id),
			bool(w.get("traversee", false))))
	return out


## Problèmes d'un bassin de centre [param centre] et de rayon [param radius]. Une
## [param crossing] (`"traversee": true`, voulue par le lieu : un bras d'eau à franchir, un quai)
## peut toucher deux rives et border une bâtisse.
static func disc_problems(layout: RoomLayout, rules: SwimRules, centre: Vector2, radius: float,
		id: String = "", crossing: bool = false) -> Array[String]:
	var out: Array[String] = []
	var half := Vector2(layout.size.x, layout.size.z) / 2.0 - Vector2.ONE * (radius + EDGE)
	if absf(centre.x) > half.x or absf(centre.y) > half.y:
		out.append("%s : trop près du bord du lieu" % id)
	var surface := rules.surface_at(centre)
	if not rules.swims(layout.ground_y(centre.x, centre.y), surface):
		out.append("%s : eau trop basse ou absente en son centre" % id)
	var pieces := _touches(layout, centre, radius)
	if pieces == 0:
		out.append("%s : ne touche pas le chemin (on n'y entre pas)" % id)
	elif pieces > 1 and not crossing:
		out.append("%s : touche le chemin en plusieurs endroits (raccourci à la nage)" % id)
	for item in [] if crossing else layout.data.get("props", []) + layout.data.get("batisses", []):
		var at: Array = item.get("position", [0, 0, 0])
		if Vector2(float(at[0]), float(at[2])).distance_to(centre) < radius + 0.5:
			out.append("%s : l'objet %s est dans l'eau" % [id, str(item.get("id", ""))])
	return out


## Nombre de morceaux de chemin (praticable à pied) près du bassin : 1 = une seule rive.
static func _touches(layout: RoomLayout, centre: Vector2, radius: float) -> int:
	var reach := radius + RING
	var n := int(ceil(reach / STEP))
	var size := 2 * n + 1
	var open := PackedByteArray()
	open.resize(size * size)
	for j in size:
		for i in size:
			var at := centre + Vector2(i - n, j - n) * STEP
			if at.distance_to(centre) <= reach and layout.trail.walkable(at):
				open[j * size + i] = 1
	var pieces := 0
	for start in open.size():
		if open[start] != 1:
			continue
		pieces += 1
		var stack: Array[int] = [start]
		open[start] = 2
		while not stack.is_empty():
			var k: int = stack.pop_back()
			var x := k % size
			var y := k / size
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var nx := x + d.x
				var ny := y + d.y
				if nx >= 0 and ny >= 0 and nx < size and ny < size and open[ny * size + nx] == 1:
					open[ny * size + nx] = 2
					stack.append(ny * size + nx)
	return pieces


## Places proposées pour des bassins de rayon [param radius] : au bord du chemin (le disque
## en couvre [param bite] mètres), sans problème ; triées loin des récits du lieu.
static func propose(layout: RoomLayout, rules: SwimRules, radius: float, bite: float,
		avoid: Array[Vector2]) -> Array[Vector3]:
	var out: Array[Vector3] = []
	var half := Vector2(layout.size.x, layout.size.z) / 2.0
	var at := -half
	while at.y <= half.y:
		at.x = -half.x
		while at.x <= half.x:
			var edge := float(layout.trail.probe(at).f)
			if edge > radius - bite - 0.3 and edge < radius - bite + 0.3 \
					and disc_problems(layout, rules, at, radius).is_empty():
				var far := INF
				for p in avoid:
					far = minf(far, p.distance_to(at))
				out.append(Vector3(at.x, at.y, far))
			at.x += 1.0
		at.y += 1.0
	out.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.z > b.z)
	return out
