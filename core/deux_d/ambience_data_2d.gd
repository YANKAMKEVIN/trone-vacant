class_name AmbienceData2D
extends RefCounted
## Vie des décors peints du 2D (`data/deux_d/ambiances/<lieu>.json`) : les peintures sont fixes,
## on anime par-dessus ce qui doit vivre : l'eau (reflets qui ondulent, éclats), les flammes (lueur
## qui vacille, braises). Les positions sont en px de la PEINTURE (celle de la couche de fond), pas
## de la carte : le jeu les ramène à la carte. Logique pure : aucun nœud, testable sans écran.

const ROOT: String = "res://data/deux_d/ambiances/"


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
	return out


## Vacillement d'une flamme à l'instant [param t] (s), déphasée de [param phase] : toujours entre
## 0,7 et 1 (la lueur ne s'éteint jamais, elle respire).
static func flicker(t: float, phase: float) -> float:
	var v := 0.5 + 0.25 * sin(t * 7.3 + phase) + 0.15 * sin(t * 12.9 + phase * 1.7) \
		+ 0.10 * sin(t * 3.1 + phase * 0.6)
	return 0.7 + 0.3 * clampf(v, 0.0, 1.0)
