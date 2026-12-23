class_name RoomLayout
extends RefCounted
## Plan d'une salle construite en volumes (`data/lieux/<id>.json`). Logique pure : sert au
## constructeur de scène (game/world/room_builder.gd) et aux vérifications (point de départ
## dans la salle, chemin du bot hors des colonnes).

const DIR: String = "res://data/lieux/"

var id: String = ""
var size: Vector3 = Vector3.ZERO
var spawn: Vector3 = Vector3.ZERO
var spawn_yaw: float = 0.0
var column_radius: float = 0.5
var column_height: float = 8.0
var columns: Array[Vector2] = []
var data: Dictionary = {}
## Éclairage appliqué ("" = celui du lieu).
var lighting: String = ""
## Tracé des routes (section `trace`), null pour une salle sans tracé ([TrailLayout]).
var trail: TrailLayout
var _field: TrailField
## Relief d'une région continue (champ `region`), null pour un lieu ordinaire ([RegionMap]).
var region: RegionMap


## Lieu [param place_id] sous l'éclairage [param lighting] (fête, nuit, aube…) : les clés de
## `eclairages.<lighting>` remplacent celles du lieu ; "" ou inconnu = le lieu tel quel.
static func load_place(place_id: String, lighting: String = "") -> RoomLayout:
	var source := DataFile.load_dict(DIR + place_id + ".json")
	var variants: Dictionary = source.get("eclairages", {})
	if not lighting.is_empty() and variants.has(lighting):
		source = source.duplicate(true)
		for key: String in variants[lighting]:
			source[key] = variants[lighting][key]
		source["eclairage"] = lighting
	return RoomLayout.from_data(source)


static func from_data(source: Dictionary) -> RoomLayout:
	var layout := RoomLayout.new()
	layout.data = source
	layout.id = source.get("id", "")
	layout.lighting = str(source.get("eclairage", ""))
	var room: Dictionary = source.get("size", {})
	layout.size = Vector3(room.get("width", 0.0), room.get("height", 0.0), room.get("depth", 0.0))
	var start: Dictionary = source.get("spawn", {})
	var at: Array = start.get("position", [0.0, 0.0, 0.0])
	layout.spawn = Vector3(at[0], at[1], at[2])
	layout.spawn_yaw = start.get("yaw", 0.0)
	var cols: Dictionary = source.get("columns", {})
	layout.column_radius = cols.get("radius", 0.5)
	layout.column_height = cols.get("height", 8.0)
	for point in cols.get("positions", []):
		layout.columns.append(Vector2(point[0], point[1]))
	if source.has("region"):
		layout.region = RegionMap.load_region(str(source.region))
	if source.has("trace"):
		layout.trail = TrailLayout.from_data(source.trace)
	return layout


## Terrain du tracé, calculé à la première demande ; null sans tracé.
func field() -> TrailField:
	if trail != null and _field == null:
		_field = TrailField.build(trail, Vector2(size.x, size.z))
	return _field


## Hauteur du sol en (x, z) : celle du tracé, 0 dans une salle sans tracé. Tout ce qui se pose
## au sol (objets, personnages, gardes, terrains de combat, Kamé à l'arrivée) s'y règle.
func ground_y(x: float, z: float) -> float:
	if region != null:
		return region.height_at(Vector2(x, z))
	return field().height_at(Vector2(x, z)) if trail != null else 0.0


## Vrai si le sol du lieu a un relief (tracé ou région) : ce qu'on y pose se règle dessus.
func has_relief() -> bool:
	return trail != null or region != null


## Vrai si le point (x, z) est dans la salle, à [param margin] des murs au moins.
func inside(point: Vector2, margin: float = 0.0) -> bool:
	return absf(point.x) <= size.x / 2.0 - margin and absf(point.y) <= size.z / 2.0 - margin


## Vrai si un cercle de rayon [param radius] centré en (x, z) touche une colonne.
func hits_column(point: Vector2, radius: float) -> bool:
	for column in columns:
		if point.distance_to(column) < column_radius + radius:
			return true
	return false


## Vrai si le segment [param from] → [param to] reste à [param radius] des colonnes.
func segment_clear(from: Vector2, to: Vector2, radius: float) -> bool:
	for column in columns:
		var closest := Geometry2D.get_closest_point_to_segment(column, from, to)
		if closest.distance_to(column) < column_radius + radius:
			return false
	return true


## Problèmes du plan (vide si tout va bien).
func validate() -> Array[String]:
	var problems: Array[String] = []
	if id.is_empty():
		problems.append("id absent")
	if size.x <= 0.0 or size.y <= 0.0 or size.z <= 0.0:
		problems.append("dimensions invalides")
	var start := Vector2(spawn.x, spawn.z)
	if not inside(start, 0.5):
		problems.append("départ hors de la salle")
	if hits_column(start, 0.4):
		problems.append("départ dans une colonne")
	for column in columns:
		if not inside(column, column_radius):
			problems.append("colonne hors de la salle : %s" % column)
	if trail != null:
		for problem in trail.validate(Vector2(size.x, size.z)):
			problems.append("tracé : " + problem)
		if not trail.walkable(start, 0.3):
			problems.append("départ hors du tracé")
	return problems
