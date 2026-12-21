class_name MapLayout2D
extends RefCounted
## Carte d'un lieu du Trône vacant 2D (`data/deux_d/lieux/<id>.json`) : décor peint en couches,
## murs, et **plan** qui relie le lieu 2D au lieu du récit.
##
## Le récit (scènes, déclencheurs, acteurs, voyages) est écrit une seule fois, en mètres sur le
## plan (x, z) du lieu (`data/recit/declencheurs/<id>.json`). La carte 2D le reprend tel quel par
## une transformation affine : `px = origine + (x × echelle.x, z × echelle.y)` (l'échelle verticale
## est plus courte : vue de trois quarts). Quand la peinture ne suit pas le lieu, la carte replace
## un déclencheur ou un acteur par son identifiant (`declencheurs`, `acteurs` : position en px).
## Logique pure : aucun nœud, testable sans écran.

const ROOT: String = "res://data/deux_d/lieux/"
## Lieux du récit, pour le nom et le contexte (une seule source, déjà traduite).
const STORY_PLACES: String = "res://data/lieux/"

var id: String = ""
var data: Dictionary = {}
## Taille de la carte, en px.
var size: Vector2 = Vector2.ZERO
var origin: Vector2 = Vector2.ZERO
## px par mètre, sur x et sur z.
var scale: Vector2 = Vector2(140.0, 100.0)
## Couches peintes : {"image": chemin, "z": ordre, "position": Vector2}.
var layers: Array[Dictionary] = []
## Murs et meubles infranchissables : polygones en px.
var walls: Array[PackedVector2Array] = []
## Départ (px) et regard (radians) quand la partie n'a pas de position.
var spawn: Vector2 = Vector2.ZERO
var spawn_yaw: float = 0.0
## Zoom de la caméra (`zoom`, 1 par défaut) : une peinture étroite (sentier tout en hauteur)
## est agrandie pour remplir l'écran au lieu d'être posée entre deux bandes noires.
var zoom: float = 1.0
## Partie de la peinture que la caméra peut montrer (`cadre` : x, y, largeur, hauteur en px) : une pièce
## peinte en coupe a du noir sur ses bords, qu'on ne montre jamais. Toute la carte par défaut.
var frame: Rect2 = Rect2()
## Taille des personnages par rapport à l'échelle du plan (`taille_figures`, 1 par défaut) : les
## objets peints (portes, torches, piliers) n'ont pas la même échelle sur toutes les peintures ;
## les corps suivent le décor sans toucher aux positions, déclencheurs ni vitesses.
var figure_size: float = 1.0
## Problèmes de lecture (vides pour une carte saine) : lus par les tests et `check_data`.
var problems: Array[String] = []


static func exists(place_id: String) -> bool:
	return FileAccess.file_exists(ROOT + place_id + ".json")


static func load_place(place_id: String) -> MapLayout2D:
	var layout := MapLayout2D.new()
	if not exists(place_id):
		layout.problems.append("carte 2D absente : %s" % place_id)
		return layout
	return from_dict(DataFile.load_dict(ROOT + place_id + ".json"))


static func from_dict(source: Dictionary) -> MapLayout2D:
	var layout := MapLayout2D.new()
	layout.data = source.duplicate(true)
	layout.id = str(source.get("id", ""))
	if layout.id.is_empty():
		layout.problems.append("carte sans id")
	layout.size = _vec(source.get("taille"), Vector2.ZERO)
	if layout.size.x <= 0.0 or layout.size.y <= 0.0:
		layout.problems.append("%s : taille absente" % layout.id)
	var plan: Dictionary = source.get("plan", {})
	layout.origin = _vec(plan.get("origine"), layout.size / 2.0)
	layout.scale = _vec(plan.get("echelle"), layout.scale)
	if layout.scale.x <= 0.0 or layout.scale.y <= 0.0:
		layout.problems.append("%s : échelle nulle" % layout.id)
		layout.scale = Vector2(140.0, 100.0)
	layout.figure_size = float(source.get("taille_figures", 1.0))
	if layout.figure_size <= 0.0:
		layout.problems.append("%s : taille_figures nulle" % layout.id)
		layout.figure_size = 1.0
	for raw: Variant in source.get("couches", []):
		if raw is Dictionary and str(raw.get("image", "")) != "":
			layout.layers.append({"image": str(raw.image), "z": int(raw.get("z", 0)),
				"position": _vec(raw.get("position"), Vector2.ZERO)})
		else:
			layout.problems.append("%s : couche sans image" % layout.id)
	for raw: Variant in source.get("murs", []):
		var polygon := PackedVector2Array()
		if raw is Array:
			for point: Variant in raw:
				polygon.append(_vec(point, Vector2.INF))
		if polygon.size() < 3 or polygon.has(Vector2.INF):
			layout.problems.append("%s : mur mal formé" % layout.id)
			continue
		layout.walls.append(polygon)
	layout.zoom = float(source.get("zoom", 1.0))
	if layout.zoom <= 0.0:
		layout.problems.append("%s : zoom nul" % layout.id)
		layout.zoom = 1.0
	layout.frame = Rect2(Vector2.ZERO, layout.size)
	var cadre: Variant = source.get("cadre", null)
	if cadre is Array and cadre.size() == 4:
		layout.frame = Rect2(float(cadre[0]), float(cadre[1]), float(cadre[2]), float(cadre[3]))
	var start: Dictionary = source.get("depart", {})
	layout.spawn = _vec(start.get("position"), layout.origin)
	layout.spawn_yaw = deg_to_rad(float(start.get("regard_deg", 0.0)))
	return layout


## Nom et contexte du lieu, repris du lieu du récit (`data/lieux/<id>.json`).
func place_data() -> Dictionary:
	var story_place := STORY_PLACES + id + ".json"
	var out := {}
	if FileAccess.file_exists(story_place):
		var base := DataFile.load_dict(story_place)
		out = {"nom": base.get("nom", ""), "contexte": base.get("contexte", "")}
	for key in ["nom", "contexte"]:
		if data.has(key):
			out[key] = data[key]
	return out


## Mètres du récit → px de la carte.
func to_px(meters: Vector2) -> Vector2:
	return origin + meters * scale


## px de la carte → mètres du récit.
func to_m(pixels: Vector2) -> Vector2:
	return (pixels - origin) / scale


## Les déclencheurs du récit placés sur la carte (positions et rayons en mètres, comme le
## récit les attend). Une position replacée par la carte (`declencheurs.<id>.position`, px)
## gagne ; `"absent": true` retire le déclencheur de la carte.
func place_triggers(story: Array[Dictionary]) -> Array[Dictionary]:
	return _place_entries(story, data.get("declencheurs", {}))


## Les acteurs du récit placés sur la carte, positions en mètres.
func place_actors(story: Array[Dictionary]) -> Array[Dictionary]:
	return _place_entries(story, data.get("acteurs", {}))


## Récolte et trouvailles du lieu du récit ([param kind] : `recolte` ou `trouvailles`), posées sur la
## carte, positions en mètres. Les objets modelés de la 3D n'ont pas de peinture : seule la lueur se voit.
func place_pickups(kind: String) -> Array[Dictionary]:
	var story: Array[Dictionary] = []
	story.assign(RoomLayout.load_place(id).data.get(kind, []))
	return _place_entries(story, data.get(kind, {}))


## Point d'arrivée en px d'un voyage vers ce lieu : l'arrivée nommée par le lieu de départ
## (`arrivees.<lieu>`), sinon la position du voyage (mètres du récit), sinon le départ.
func arrival(from_place: String, step_position: Variant) -> Vector2:
	# `arrivees_recit` : une arrivée pour un voyage précis du récit (« depuis@x,y » : le lieu de départ et la
	# position du pas, en mètres, au dixième), quand le même lieu de départ mène ici par deux scènes.
	if step_position is Array and (step_position as Array).size() >= 2:
		var key := "%s@%.1f,%.1f" % [from_place, float(step_position[0]), float(step_position[1])]
		var told: Dictionary = data.get("arrivees_recit", {})
		if told.has(key):
			return _vec(told[key], spawn)
	var arrivals: Dictionary = data.get("arrivees", {})
	if arrivals.has(from_place):
		return _vec(arrivals[from_place], spawn)
	if step_position is Array and (step_position as Array).size() >= 2:
		return to_px(Vector2(float(step_position[0]), float(step_position[1])))
	return spawn


## Vrai si [param point] (px) est dans un mur ou hors de la carte.
func blocked(point: Vector2) -> bool:
	if point.x < 0.0 or point.y < 0.0 or point.x > size.x or point.y > size.y:
		return true
	for wall in walls:
		if Geometry2D.is_point_in_polygon(point, wall):
			return true
	return false


func _place_entries(story: Array[Dictionary], overrides: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for entry in story:
		var copy := entry.duplicate(true)
		var change: Variant = overrides.get(str(entry.get("id", "")), {})
		if change is Dictionary:
			if change.get("absent", false):
				continue
			if change.has("position"):
				var at := to_m(_vec(change.position, Vector2.ZERO))
				copy["position"] = [at.x, at.y]
			if change.has("rayon"):
				copy["rayon"] = float(change.rayon)
			if change.has("orientation_deg"):
				copy["orientation_deg"] = float(change.orientation_deg)
		out.append(copy)
	return out


static func _vec(value: Variant, fallback: Vector2) -> Vector2:
	if value is Array and (value as Array).size() >= 2 and (value[0] is float or value[0] is int) \
			and (value[1] is float or value[1] is int):
		return Vector2(float(value[0]), float(value[1]))
	return fallback


## Zoom de la caméra pour une vue de [param view] px : au moins celui de la carte, et assez pour que
## la peinture couvre toute la vue (jamais de noir autour d'une pièce étroite : retour du contrôle du
## 14/12). Une peinture plus grande que la vue garde son zoom.
func cover_zoom(view: Vector2) -> float:
	if frame.size.x <= 0.0 or frame.size.y <= 0.0:
		return zoom
	return maxf(zoom, maxf(view.x / frame.size.x, view.y / frame.size.y))
