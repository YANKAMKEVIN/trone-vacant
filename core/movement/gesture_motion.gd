class_name GestureMotion
extends RefCounted
## Gestes contextuels d'exploration (sauter un fossé, grimper un rebord, enjamber, se glisser
## sous une branche) : les passages d'un lieu, ce que le bouton d'action propose, et la
## trajectoire du corps pendant le geste. Logique pure (`data/player/gestes.json`, section
## `passages` des lieux).
##
## Un passage : {id, geste, a: [x, z], b: [x, z], deux_sens (vrai par défaut), si}. Il s'offre
## à chaque extrémité permise, avec le geste de ce sens (le retour de « grimper » est
## « descendre »).

const PATH: String = "res://data/player/gestes.json"

var gestures: Dictionary = {}
var radius: float = 1.1


static func load_default() -> GestureMotion:
	return GestureMotion.from_data(DataFile.load_dict(PATH))


static func from_data(data: Dictionary) -> GestureMotion:
	var motion := GestureMotion.new()
	var found: Variant = data.get("gestes", {})
	motion.gestures = found if found is Dictionary else {}
	motion.radius = float(data.get("rayon", motion.radius))
	return motion


## Réglages du geste [param id] ({} s'il est inconnu).
func gesture(id: String) -> Dictionary:
	var found: Variant = gestures.get(id, {})
	return found if found is Dictionary else {}


## Offres d'un passage : [{id, geste, from: Vector2, to: Vector2, verbe}], une par sens permis.
## Un passage au geste inconnu ou sans extrémités n'offre rien (signalé par check_data).
func offers(passage: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var kind := str(passage.get("geste", ""))
	var a: Variant = passage.get("a", [])
	var b: Variant = passage.get("b", [])
	if gesture(kind).is_empty() or not (a is Array and b is Array) or a.size() < 2 or b.size() < 2:
		return result
	var from := Vector2(float(a[0]), float(a[1]))
	var to := Vector2(float(b[0]), float(b[1]))
	var id := str(passage.get("id", kind))
	result.append({"id": id, "geste": kind, "from": from, "to": to,
		"verbe": str(gesture(kind).get("verbe", ""))})
	if bool(passage.get("deux_sens", true)):
		var back := str(gesture(kind).get("retour", kind))
		if not gesture(back).is_empty():
			result.append({"id": id + "_retour", "geste": back, "from": to, "to": from,
				"verbe": str(gesture(back).get("verbe", ""))})
	return result


## Durée (s) du geste [param kind].
func duration(kind: String) -> float:
	return maxf(0.05, float(gesture(kind).get("duree", 0.7)))


## Le corps au temps [param t] (0 → 1) du geste [param kind], de [param start] à [param end] :
## {position: Vector3, crouch: m d'abaissement, speed_ratio: part de l'avance faite à cet
## instant, pour l'animation}. Départ et arrivée exacts aux bornes.
func sample(kind: String, start: Vector3, end: Vector3, t: float) -> Dictionary:
	var g := gesture(kind)
	var s := clampf(t, 0.0, 1.0)
	var ahead := _ease(s)
	var rise := ahead
	if bool(g.get("montee_d_abord", false)):
		rise = _ease(clampf(s / 0.6, 0.0, 1.0))
		ahead = _ease(clampf((s - 0.35) / 0.65, 0.0, 1.0))
	var flat := Vector2(start.x, start.z).lerp(Vector2(end.x, end.z), ahead)
	var bump := 4.0 * s * (1.0 - s)
	var y := lerpf(start.y, end.y, rise) + float(g.get("arc_m", 0.0)) * bump
	return {"position": Vector3(flat.x, y, flat.y),
		"crouch": float(g.get("accroupi", 0.0)) * bump,
		"speed_ratio": ahead}


static func _ease(s: float) -> float:
	return s * s * (3.0 - 2.0 * s)
