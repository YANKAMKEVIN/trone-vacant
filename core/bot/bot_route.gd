class_name BotRoute
extends RefCounted
## Parcours du bot (`data/bot/<lieu>.json`) : suite de points à rejoindre sur le plan (x, z).
## Logique pure : à chaque image, [method steer] reçoit la position du joueur et rend la
## direction à donner (repère monde, comme un joystick si la caméra regardait vers −z).
## Le bot échoue s'il n'avance plus ([member stuck_s]) ou s'il dépasse [member timeout_s].

enum Status { RUNNING, ARRIVED, STUCK, TIMEOUT }

var place: String = ""
var waypoints: Array[Vector2] = []
var arrive_radius: float = 0.35
var run: bool = false
var timeout_s: float = 40.0
var stuck_s: float = 3.0
var expect_flags: Array[String] = []

var index: int = 0
var elapsed: float = 0.0
var status: Status = Status.RUNNING
var _best_distance: float = INF
var _since_progress: float = 0.0


static func load_route(id: String) -> BotRoute:
	return BotRoute.from_data(DataFile.load_dict("res://data/bot/%s.json" % id))


static func from_data(data: Dictionary) -> BotRoute:
	var route := BotRoute.new()
	route.place = data.get("place", "")
	for point in data.get("waypoints", []):
		route.waypoints.append(Vector2(point[0], point[1]))
	route.arrive_radius = data.get("arrive_radius", 0.35)
	route.run = data.get("run", false)
	route.timeout_s = data.get("timeout_s", 40.0)
	route.stuck_s = data.get("stuck_s", 3.0)
	for flag in data.get("expect_flags", []):
		route.expect_flags.append(flag)
	if route.waypoints.is_empty():
		route.status = Status.ARRIVED
	return route


## Direction (longueur 1, ou nulle une fois arrivé ou en échec) pour la position [param at]
## après [param delta] secondes.
func steer(at: Vector2, delta: float) -> Vector2:
	if status != Status.RUNNING:
		return Vector2.ZERO
	elapsed += delta
	if elapsed > timeout_s:
		status = Status.TIMEOUT
		return Vector2.ZERO
	var target := waypoints[index]
	var distance := at.distance_to(target)
	if distance <= arrive_radius:
		index += 1
		_best_distance = INF
		_since_progress = 0.0
		if index >= waypoints.size():
			status = Status.ARRIVED
			return Vector2.ZERO
		target = waypoints[index]
		distance = at.distance_to(target)
	if distance < _best_distance - 0.01:
		_best_distance = distance
		_since_progress = 0.0
	else:
		_since_progress += delta
		if _since_progress > stuck_s:
			status = Status.STUCK
			return Vector2.ZERO
	return (target - at).normalized()


## Direction monde convertie en entrée de joystick pour une caméra tournée de [param camera_yaw]
## (inverse de [method PlayerMotor.world_direction]).
static func to_stick(world: Vector2, camera_yaw: float) -> Vector2:
	var forward := Vector2(-sin(camera_yaw), -cos(camera_yaw))
	var right := Vector2(cos(camera_yaw), -sin(camera_yaw))
	return Vector2(world.dot(right), world.dot(forward))


func status_name() -> String:
	return Status.keys()[status]
