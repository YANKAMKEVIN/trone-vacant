class_name Fauna2D
extends Node2D
## Animaux et petites vies d'un lieu peint (`data/deux_d/faune.json`) : vols d'oiseaux ([Flock2D],
## [Bird2D]), papillons, phalènes, feuilles et poissons ([Drift2D]). Décor seulement : ni
## collision, ni effet sur le jeu. Positions en px de la peinture.

const PATH: String = "res://data/deux_d/faune.json"

var place: Place2D
var flocks: Array[Dictionary] = []
var _time: float = 0.0

static var _data: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


## Groupes de [param id] pour le moment montré (« quand » : jour ou nuit ; absent : toujours).
static func groups(id: String, night: bool) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for group: Dictionary in (data().get("lieux", {}) as Dictionary).get(id, []):
		if str(group.get("quand", "nuit" if night else "jour")) == ("nuit" if night else "jour"):
			out.append(group)
	return out


static func attach(target: Place2D) -> Fauna2D:
	var tints: Dictionary = target.layout.data.get("eclairages", {})
	var light := str(target.state.flags.get("eclairage", ""))
	var night := (light if tints.has(light) else target.state.moment) == "nuit"
	var found := groups(target.layout.id, night)
	if found.is_empty() or target.layout.layers.is_empty():
		return null
	var node := Fauna2D.new()
	node.name = "Faune"
	node.place = target
	target.add_child(node)
	node._build(found)
	return node


func _build(found: Array[Dictionary]) -> void:
	var layer: Dictionary = place.layout.layers[0]
	var to_map := place.layout.size / (load(str(layer.image)) as Texture2D).get_size()
	var meter := place.layout.scale.x * place.layout.figure_size
	var above := _drift("Airs", 3, meter)
	var below := _drift("Poissons", int(layer.z) + 2, meter)
	for i in found.size():
		var group := found[i]
		if str(group.genre) == "oiseaux":
			_add_flock(group, to_map, meter, i)
			continue
		var zones: Array = group.get("zones", [])
		if str(group.genre) == "phalenes":
			zones = AmbienceData2D.load_place(place.layout.id).get("flammes", []).map(func(f: Dictionary) -> Array:
				var r := float(f.rayon) * 0.8
				return [float(f.position[0]) - r, float(f.position[1]) - r * 1.3, r * 2.0, r * 1.6])
		for z in zones.size():
			var zone := Rect2(AmbienceData2D.rect_of(zones[z]).position * to_map, AmbienceData2D.rect_of(zones[z]).size * to_map)
			(below if str(group.genre) == "poissons" else above).troops.append({"genre": str(group.genre), "zone": zone,
				"nombre": int(group.nombre), "taille": float(group.taille_m) * meter, "couleurs": group.couleurs, "graine": i + z * 3 + 1})


func _drift(node_name: String, depth: int, meter: float) -> Drift2D:
	var drift := Drift2D.new()
	drift.name = node_name
	drift.z_index = depth
	drift.hero = place.hero
	drift.shy = meter
	add_child(drift)
	return drift


func _add_flock(group: Dictionary, to_map: Vector2, meter: float, index: int) -> void:
	var spots: Array[Vector2] = []
	for p: Array in group.sol:
		spots.append(Vector2(float(p[0]), float(p[1])) * to_map)
	var kind: Dictionary = data().especes[str(group.espece)]
	var flock := Flock2D.create(spots, int(group.nombre), meter, hash(place.layout.id) + index)
	flock.spot = flock.farthest(place.hero.position)
	var bodies: Array[Bird2D] = []
	for i in flock.birds.size():
		flock.birds[i].at = flock.seat(flock.spot, i)
		var bird := Bird2D.new()
		bird.name = "Oiseau_%d_%d" % [index, i]
		bird.length = float(kind.longueur_m) * meter
		bird.body_color = Color(str(kind.corps))
		bird.wing_color = Color(str(kind.ailes))
		bird.beak_color = Color(str(kind.bec))
		place.world.add_child(bird)
		bodies.append(bird)
	flocks.append({"flock": flock, "bodies": bodies})


func _process(delta: float) -> void:
	_time += delta
	for entry in flocks:
		var flock: Flock2D = entry.flock
		flock.advance(delta, place.hero.position)
		for i in flock.birds.size():
			var b := flock.birds[i]
			(entry.bodies[i] as Bird2D).show_bird(b.at, float(b.height), float(b.facing), flock.peck(b), flock.in_air(b), _time + float(b.seed) * 3.0)
