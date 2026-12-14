class_name AmbienceMix
extends RefCounted
## Ce que l'on entend dans un lieu (`data/climat/sons.json`) : quatre couches en boucle (fond,
## milieu, vie, météo) et des sons ponctuels joués de loin en loin, d'après les conditions du
## lieu ([ClimateResolver]). Logique pure : le lecteur ([AmbiencePlayer]) suit ce mélange.

const PATH: String = "res://data/climat/sons.json"
const LAYERS: Array[String] = ["fond", "milieu", "vie", "meteo"]

static var _data: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


## {couches: {fond, milieu, vie, meteo → id de boucle ou ""}, ponctuels: [ids],
## intervalle_s: Vector2}. En intérieur ou sans climat : tout muet.
static func build(conditions: Dictionary, source: Dictionary = {}) -> Dictionary:
	if source.is_empty():
		source = data()
	var layers := {}
	for layer in LAYERS:
		layers[layer] = ""
	var mix := {"couches": layers, "ponctuels": [] as Array[String], "intervalle_s": Vector2(10, 20)}
	if conditions.is_empty() or bool(conditions.get("interieur", false)):
		return mix
	var region: Dictionary = (source.get("ambiances", {}) as Dictionary).get(
		String(conditions.get("region", "")), {})
	var entry: Dictionary = region.get(String(conditions.get("moment", "")), {})
	for layer in ["fond", "milieu", "vie"]:
		layers[layer] = String(entry.get(layer, ""))
	var shots: Array[String] = []
	shots.assign(entry.get("ponctuels", []))
	for weather: String in conditions.get("meteo", []):
		var effect: Dictionary = (source.get("meteo", {}) as Dictionary).get(weather, {})
		var loop := String(effect.get("boucle", ""))
		if not loop.is_empty() and String(layers.meteo).is_empty():
			layers.meteo = loop
		for shot: String in effect.get("ponctuels", []):
			if not shot in shots:
				shots.append(shot)
	# Le grand vent de la météo remplace le vent de fond (jamais deux vents à la fois).
	if String(layers.meteo).begins_with("vent") and String(layers.fond).begins_with("vent"):
		layers.fond = ""
	mix.ponctuels = shots
	var gap: Array = entry.get("intervalle_s", [10, 20])
	mix.intervalle_s = Vector2(float(gap[0]), float(gap[1]))
	return mix


## Couches qui changent entre deux mélanges (à fondre).
static func changed_layers(before: Dictionary, after: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for layer in LAYERS:
		if (before.get("couches", {}) as Dictionary).get(layer, "") != (after.couches as Dictionary).get(layer, ""):
			out.append(layer)
	return out


## Ponctuels [param shots] sans ceux dont le fichier est dans [param files] (une bête visible
## porte déjà ce cri : il ne vient plus « de nulle part »).
static func without_files(shots: Array, files: Array, source: Dictionary = {}) -> Array[String]:
	if source.is_empty():
		source = data()
	var entries: Dictionary = source.get("ponctuels", {})
	var out: Array[String] = []
	for id: String in shots:
		if not String((entries.get(id, {}) as Dictionary).get("fichier", "")) in files:
			out.append(id)
	return out
