class_name Patrol
extends RefCounted
## Un garde qui patrouille (dossier 00 : traverser le couloir des servantes sans être vu, puis la
## forêt). Logique pure, sur le plan (x, z) : le garde suit sa ronde en boucle à vitesse fixe,
## marque une pause à chaque point, et voit Kamé dans un cône (distance, demi-angle), sauf
## quand Kamé est caché. Le temps est la seule entrée : la ronde est rejouée à l'identique.

var id: String = ""
var points: Array[Vector2] = []
var speed: float = 1.2
## Pause à chaque point de la ronde (secondes).
var pause: float = 1.0
var view_distance: float = 6.0
var half_angle_deg: float = 35.0
var _legs: Array[float] = []
var _cycle: float = 0.0


static func from_data(data: Dictionary) -> Patrol:
	var patrol := Patrol.new()
	patrol.id = str(data.get("id", ""))
	for point: Variant in data.get("ronde", []):
		patrol.points.append(Vector2(point[0], point[1]))
	patrol.speed = maxf(0.05, float(data.get("vitesse", 1.2)))
	patrol.pause = maxf(0.0, float(data.get("pause", 1.0)))
	patrol.view_distance = float(data.get("vue", 6.0))
	patrol.half_angle_deg = float(data.get("angle", 35.0))
	patrol._measure()
	return patrol


func _measure() -> void:
	_legs.clear()
	_cycle = 0.0
	for i in points.size():
		var length := points[i].distance_to(points[(i + 1) % points.size()])
		_legs.append(length / speed)
		_cycle += pause + length / speed


## Position et direction du regard au temps [param time] : {"at": Vector2, "look": Vector2}.
func state_at(time: float) -> Dictionary:
	if points.is_empty():
		return {"at": Vector2.ZERO, "look": Vector2(0, -1)}
	if points.size() == 1 or _cycle <= 0.0:
		return {"at": points[0], "look": Vector2(0, -1)}
	var t := fposmod(time, _cycle)
	for i in points.size():
		var from := points[i]
		var to := points[(i + 1) % points.size()]
		var direction := (to - from).normalized() if from != to else Vector2(0, -1)
		if t < pause:
			# Pendant la pause, le garde regarde déjà vers le point suivant.
			return {"at": from, "look": direction}
		t -= pause
		if t < _legs[i]:
			return {"at": from.lerp(to, t / _legs[i]) if _legs[i] > 0.0 else to, "look": direction}
		t -= _legs[i]
	return {"at": points[0], "look": (points[1] - points[0]).normalized()}


## Vrai si le garde voit le point [param target] au temps [param time].
func sees(target: Vector2, time: float, hidden: bool = false) -> bool:
	if hidden:
		return false
	var state := state_at(time)
	var offset: Vector2 = target - (state.at as Vector2)
	var distance := offset.length()
	if distance > view_distance:
		return false
	if distance < 0.6:
		return true
	return (state.look as Vector2).dot(offset / distance) >= cos(deg_to_rad(half_angle_deg))


## Durée d'un tour de ronde (secondes).
func cycle() -> float:
	return _cycle
