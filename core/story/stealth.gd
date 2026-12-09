class_name Stealth
extends RefCounted
## Passage discret d'un lieu (`data/recit/discretion/<lieu>.json`) : des gardes qui patrouillent,
## des cachettes où Kamé se cache (bouton SE CACHER), et une sortie à atteindre. Vu = repris :
## Kamé revient au dernier point sûr et les rondes repartent du début. Logique pure.
##   {"gardes": [{"id", "ronde": [[x, z], …], "vitesse", "pause", "vue", "angle"}],
##    "cachettes": [{"id", "position": [x, z], "rayon"}],
##    "depart": [x, z], "sortie": {"position": [x, z], "rayon", "drapeau"}}

enum Status { SNEAKING, CAUGHT, ESCAPED }

var guards: Array[Patrol] = []
## Cachettes : {"id", "at": Vector2, "radius": float}.
var hideouts: Array[Dictionary] = []
var start: Vector2 = Vector2.ZERO
var exit_at: Vector2 = Vector2.ZERO
var exit_radius: float = 1.0
var exit_flag: String = ""
var time: float = 0.0
var hidden_in: String = ""
var status: Status = Status.SNEAKING
## Nombre de fois où Kamé a été vu (pour le bilan et le bot).
var caught_count: int = 0


static func from_data(data: Dictionary) -> Stealth:
	var stealth := Stealth.new()
	for guard: Variant in data.get("gardes", []):
		stealth.guards.append(Patrol.from_data(guard))
	for spot: Variant in data.get("cachettes", []):
		var at: Array = (spot as Dictionary).get("position", [0, 0])
		stealth.hideouts.append({"id": str(spot.get("id", "")), "at": Vector2(at[0], at[1]),
			"radius": float(spot.get("rayon", 0.8))})
	var from: Array = data.get("depart", [0, 0])
	stealth.start = Vector2(from[0], from[1])
	var exit: Dictionary = data.get("sortie", {})
	var to: Array = exit.get("position", [0, 0])
	stealth.exit_at = Vector2(to[0], to[1])
	stealth.exit_radius = float(exit.get("rayon", 1.0))
	stealth.exit_flag = str(exit.get("drapeau", ""))
	return stealth


## Cachette dont Kamé est assez proche en [param at] ("" = aucune).
func hideout_near(at: Vector2) -> String:
	for spot in hideouts:
		if at.distance_to(spot.at) <= spot.radius:
			return spot.id
	return ""


## Kamé se cache (bouton SE CACHER) ; rend faux s'il n'est près d'aucune cachette.
func hide(at: Vector2) -> bool:
	hidden_in = hideout_near(at)
	return not hidden_in.is_empty()


## Kamé sort de sa cachette (il bouge).
func leave() -> void:
	hidden_in = ""


func is_hidden() -> bool:
	return not hidden_in.is_empty()


## Avance de [param delta] avec Kamé en [param at] ; rend le statut.
func step(at: Vector2, delta: float) -> Status:
	if status != Status.SNEAKING:
		return status
	time += delta
	if at.distance_to(exit_at) <= exit_radius:
		status = Status.ESCAPED
		return status
	for guard in guards:
		if guard.sees(at, time, is_hidden()):
			status = Status.CAUGHT
			caught_count += 1
			return status
	return status


## Après une prise : Kamé repart du départ, les rondes du début.
func reset() -> void:
	time = 0.0
	hidden_in = ""
	status = Status.SNEAKING


func validate() -> Array[String]:
	var problems: Array[String] = []
	for guard in guards:
		if guard.points.is_empty():
			problems.append("garde %s sans ronde" % guard.id)
		if guard.sees(start, 0.0):
			problems.append("le garde %s voit le départ dès le début" % guard.id)
	if exit_flag.is_empty():
		problems.append("sortie sans drapeau")
	return problems
