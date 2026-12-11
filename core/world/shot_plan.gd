class_name ShotPlan
extends RefCounted
## Les plans de caméra du voyage (voie C, lot C3), lus dans la section `plans` d'un lieu :
## - `arrivee` : à la première venue dans le lieu, la caméra part d'un point haut qui regarde le
##   paysage (`depuis`, `vise`) et descend se poser derrière Kamé en `duree` secondes ;
## - `seuils.<lieu suivant>` : avant le fondu d'un voyage, la caméra quitte Kamé pour regarder là
##   où l'on va (`depuis`, `vise`), si bien qu'on voit le lieu suivant avant d'y être.
## Logique pure : quel plan jouer, et la pose de la caméra à chaque instant.

## Drapeau posé à la première venue dans un lieu (gardé dans la partie, sans changer son format).
const SEEN_PREFIX: String = "vu."
const DEFAULT_ARRIVAL: float = 3.0
const DEFAULT_THRESHOLD: float = 2.2


## Plan d'arrivée à jouer dans le lieu [param place] ; vide s'il n'en a pas ou s'il a déjà été vu.
static func arrival(place: Dictionary, flags: Dictionary) -> Dictionary:
	var spec: Dictionary = (place.get("plans", {}) as Dictionary).get("arrivee", {})
	if spec.is_empty() or flags.get(seen_flag(String(place.get("id", ""))), false):
		return {}
	return _shot(spec, DEFAULT_ARRIVAL)


## Plan de seuil vers [param destination] ; vide sans plan.
static func threshold(place: Dictionary, destination: String) -> Dictionary:
	var spec: Dictionary = ((place.get("plans", {}) as Dictionary).get("seuils", {}) as Dictionary).get(destination, {})
	return _shot(spec, DEFAULT_THRESHOLD) if not spec.is_empty() else {}


static func seen_flag(place_id: String) -> String:
	return SEEN_PREFIX + place_id


## Pose de la caméra à l'instant [param t] (0 à 1) d'un passage de (œil, visée) [param from] à
## [param to], adouci aux deux bouts : {"oeil", "vise"}.
static func pose(from_eye: Vector3, from_aim: Vector3, to_eye: Vector3, to_aim: Vector3, t: float) -> Dictionary:
	var k := smoothstep(0.0, 1.0, clampf(t, 0.0, 1.0))
	return {"oeil": from_eye.lerp(to_eye, k), "vise": from_aim.lerp(to_aim, k)}


static func _shot(spec: Dictionary, default_duration: float) -> Dictionary:
	return {
		"depuis": _vec3(spec.get("depuis", [0, 10, 10])),
		"vise": _vec3(spec.get("vise", [0, 0, 0])),
		"duree": maxf(float(spec.get("duree", default_duration)), 0.1),
	}


static func _vec3(value: Variant) -> Vector3:
	var a: Array = value
	return Vector3(float(a[0]), float(a[1]), float(a[2]))
