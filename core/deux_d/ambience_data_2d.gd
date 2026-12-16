class_name AmbienceData2D
extends RefCounted
## Vie des décors peints du 2D (`data/deux_d/ambiances/<lieu>.json`) : les peintures sont fixes,
## on anime par-dessus ce qui doit vivre : l'eau (reflets qui ondulent, éclats), les flammes (lueur
## qui vacille, braises). Les positions sont en px de la PEINTURE (celle de la couche de fond), pas
## de la carte : le jeu les ramène à la carte. Logique pure : aucun nœud, testable sans écran.

const ROOT: String = "res://data/deux_d/ambiances/"
## Au-delà, les plis d'un tissu noircissent et brûlent la peinture (trouvé au QA du 16/12).
const MAX_FOLD := 0.3


## Ambiance du lieu [param place_id] ({} sans fichier).
static func load_place(place_id: String) -> Dictionary:
	var path := ROOT + place_id + ".json"
	if not FileAccess.file_exists(path):
		return {}
	return DataFile.load_dict(path)


## Problèmes de [param data] pour une peinture de [param painting] px (vide si tout va bien).
static func problems(data: Dictionary, painting: Vector2) -> Array[String]:
	var out: Array[String] = []
	for water: Dictionary in data.get("eaux", []):
		var poly: Array = water.get("polygone", [])
		if poly.size() < 3:
			out.append("eau %s : polygone de moins de 3 points" % water.get("id", "?"))
		for p: Array in poly:
			if p[0] < 0 or p[1] < 0 or p[0] > painting.x or p[1] > painting.y:
				out.append("eau %s : point hors de la peinture %s" % [water.get("id", "?"), p])
	for flame: Dictionary in data.get("flammes", []):
		var at: Array = flame.get("position", [-1, -1])
		if at[0] < 0 or at[1] < 0 or at[0] > painting.x or at[1] > painting.y:
			out.append("flamme hors de la peinture : %s" % [at])
		if float(flame.get("rayon", 0.0)) <= 0.0:
			out.append("flamme %s : rayon nul" % [at])
	var frame := Rect2(Vector2.ZERO, painting)
	for fall: Dictionary in data.get("cascades", []):
		if (fall.get("haut", []) as Array).size() != 3 or (fall.get("bas", []) as Array).size() != 3 \
				or (fall.get("bassin", []) as Array).size() != 4:
			out.append("cascade %s : haut [y, x0, x1], bas [y, x0, x1], bassin [x, y, rx, ry]" % fall.get("id", "?"))
		elif not frame.encloses(fall_rect(fall).intersection(frame)) or not frame.intersects(fall_rect(fall)):
			out.append("cascade %s hors de la peinture" % fall.get("id", "?"))
	for kind: String in ["brumes", "souffles", "lucioles", "chutes"]:
		for entry: Dictionary in data.get(kind, []):
			var z: Array = entry.get("zone", [])
			if z.size() != 4 or not frame.encloses(rect_of(z)):
				out.append("%s %s : zone [x, y, largeur, hauteur] dans la peinture" % [kind, entry.get("id", z)])
	# « plis » est la force de la lumière des plis (la peinture est multipliée par 1 ± plis), pas leur nombre.
	for sway: Dictionary in data.get("souffles", []):
		if float(sway.get("plis", 0.0)) > MAX_FOLD:
			out.append("souffle %s : plis %s au-delà de %s (taches noires et blanches)" % [sway.get("zone"), sway.plis, MAX_FOLD])
	for cloud: Dictionary in data.get("nuees", []):
		var poly: Array = cloud.get("polygone", [])
		if poly.size() < 3 or not cloud.has("couleur"):
			out.append("nuée %s : polygone de 3 points au moins, et sa couleur" % cloud.get("id", "?"))
		for p in points(poly):
			if not frame.grow(0.5).has_point(p):
				out.append("nuée %s : point hors de la peinture %s" % [cloud.get("id", "?"), p])
	return out


static func rect_of(z: Array) -> Rect2:
	return Rect2(float(z[0]), float(z[1]), float(z[2]), float(z[3]))


static func corners(r: Rect2) -> PackedVector2Array:
	return PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])


static func points(raw: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p: Array in raw:
		out.append(Vector2(float(p[0]), float(p[1])))
	return out


## Rectangle d'une cascade : la colonne d'eau, le bassin et les embruns autour.
static func fall_rect(fall: Dictionary) -> Rect2:
	var top: Array = fall.haut
	var bottom: Array = fall.bas
	var pool: Array = fall.bassin
	var width := float(top[2]) - float(top[1])
	var left := minf(minf(top[1], bottom[1]) - width * 0.9, float(pool[0]) - float(pool[2]))
	var right := maxf(maxf(top[2], bottom[2]) + width * 0.9, float(pool[0]) + float(pool[2]))
	return Rect2(left, top[0], right - left, float(pool[1]) + float(pool[3]) - float(top[0]))


## Vacillement d'une flamme à l'instant [param t] (s), déphasée de [param phase] : toujours entre
## 0,7 et 1 (la lueur ne s'éteint jamais, elle respire).
static func flicker(t: float, phase: float) -> float:
	var v := 0.5 + 0.25 * sin(t * 7.3 + phase) + 0.15 * sin(t * 12.9 + phase * 1.7) \
		+ 0.10 * sin(t * 3.1 + phase * 0.6)
	return 0.7 + 0.3 * clampf(v, 0.0, 1.0)
