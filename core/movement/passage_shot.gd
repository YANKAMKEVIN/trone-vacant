class_name PassageShot
extends RefCounted
## Caméra de passage (étude d'Expedition 33) : pendant un franchissement (sauter un fossé,
## descendre d'un rebord, planer), la caméra plonge pour montrer le vide ; à l'arrivée, un
## plan large s'attarde un instant avant de rendre la main au joueur. Logique pure : réglages
## `passage` de `data/player/camera.json`.

const DEFAULT_DIVE := {"pitch_deg": -48.0, "distance": 7.5, "duration": 0.35}
const DEFAULT_ARRIVAL := {"pitch_deg": -20.0, "distance": 9.5, "duration": 0.5, "hold_s": 0.7,
	"return_s": 0.8}


## Vrai si le geste [param kind] a sa caméra de passage.
static func applies(kind: String, data: Dictionary) -> bool:
	var kinds: Variant = data.get("gestes", [])
	return kinds is Array and (kinds as Array).has(kind)


## Plan de plongée (pitch_deg, distance, duration), complété par les valeurs par défaut.
static func dive(data: Dictionary) -> Dictionary:
	return _merged(DEFAULT_DIVE, data.get("plongee", {}))


## Plan large d'arrivée (pitch_deg, distance, duration, hold_s, return_s).
static func arrival(data: Dictionary) -> Dictionary:
	return _merged(DEFAULT_ARRIVAL, data.get("arrivee", {}))


static func _merged(base: Dictionary, found: Variant) -> Dictionary:
	var result := base.duplicate()
	if found is Dictionary:
		for key: String in base:
			if (found as Dictionary).has(key):
				result[key] = float((found as Dictionary)[key])
	return result
