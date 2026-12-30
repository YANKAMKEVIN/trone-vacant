class_name BotRoute
extends RefCounted
## Parcours du bot (`data/bot/<lieu>.json`) : suite de points à rejoindre sur le plan (x, z).
## Logique pure : à chaque image, [method steer] reçoit la position du joueur et rend la
## direction à donner (repère monde, comme un joystick si la caméra regardait vers −z).
## Le bot échoue s'il n'avance plus ([member stuck_s]) ou s'il dépasse [member timeout_s].

enum Status { RUNNING, ARRIVED, STUCK, TIMEOUT }

var place: String = ""
var waypoints: Array[Vector2] = []
## Pause à chaque point (secondes, 0 = aucune) : le bot y attend, caché ou devant un garde.
var holds: Array[float] = []
## Le voyage vers un autre lieu termine ce parcours (le bot attend la fin de la scène).
var await_travel: bool = false
var _held: float = 0.0
var arrive_radius: float = 0.35
var run: bool = false
var timeout_s: float = 40.0
var stuck_s: float = 3.0
var expect_flags: Array[String] = []
## Déclencheurs du récit sur lesquels agir quand le bouton contextuel les offre (dans l'ordre).
var act_on: Array[String] = []
## Choix à faire dans les scènes, dans l'ordre (0 par défaut une fois la liste épuisée).
var choices: Array[int] = []
## Gestes dans les écrans du foyer et de la forge, dans l'ordre : « reposer », « attendre »,
## « fabriquer:<recette> », « forger:<compagnon>:<arme> », « partir » (par défaut une fois la
## liste épuisée).
var camp: Array[String] = []
var _camp_done: int = 0
## Destinations choisies à la table de la carte, dans l'ordre ([JourneyLayer]).
var destinations: Array[String] = []
## Gestes dans les écrans du siège ([ArmyLayer]) : « unité:place » au conseil, « couloir:ordre »
## dans la bataille ; tous donnés à l'ouverture d'un écran, puis le conseil est validé.
var army: Array[String] = []
var _army_done: int = 0
var _travelled: int = 0
var _acted: int = 0
var _chosen: int = 0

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
	for point: Variant in data.get("waypoints", []):
		# Un point est [x, z] ou {"position": [x, z], "attendre": secondes}.
		var at: Array = point.get("position", [0, 0]) if point is Dictionary else point
		route.waypoints.append(Vector2(at[0], at[1]))
		route.holds.append(float(point.get("attendre", 0.0)) if point is Dictionary else 0.0)
	route.await_travel = data.get("attendre_voyage", false)
	route.arrive_radius = data.get("arrive_radius", 0.35)
	route.run = data.get("run", false)
	route.timeout_s = data.get("timeout_s", 40.0)
	route.stuck_s = data.get("stuck_s", 3.0)
	for flag in data.get("expect_flags", []):
		route.expect_flags.append(flag)
	for trigger in data.get("agir", []):
		route.act_on.append(str(trigger))
	for option in data.get("choix", []):
		route.choices.append(int(option))
	for command in data.get("camp", []):
		route.camp.append(str(command))
	for command in data.get("armee", []):
		route.army.append(str(command))
	for destination in data.get("destinations", []):
		route.destinations.append(str(destination))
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
		if _held < holds[index]:
			_held += delta
			_since_progress = 0.0
			return Vector2.ZERO
		_held = 0.0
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


## Une scène a emmené le joueur ailleurs dans le même lieu (voyage) : le point où il attendait
## compte comme atteint, et la mesure de progression repart de sa nouvelle position.
func on_travel() -> void:
	if status == Status.RUNNING and _held > 0.0:
		_held = 0.0
		index += 1
		if index >= waypoints.size():
			status = Status.ARRIVED
	_best_distance = INF
	_since_progress = 0.0


## Une mise en scène a déplacé le héros pendant l’action déjà déclenchée à ce point.
## Ne pas le renvoyer vers ce point ; une conversation immobile garde sa pause.
func after_scene(before: Vector2, after: Vector2) -> void:
	if is_holding() and before.distance_to(after) > arrive_radius:
		on_travel()


## Arrivé, ou en marche vers le tout dernier point (une scène du récit peut l'arrêter juste avant).
func at_end() -> bool:
	return status == Status.ARRIVED or (status == Status.RUNNING and index >= waypoints.size() - 1)


## Vrai pendant une pause à un point (le bot peut agir : se cacher, parler).
func is_holding() -> bool:
	return status == Status.RUNNING and _held > 0.0


## Vrai si le bot doit agir sur le déclencheur offert [param trigger_id] (et le compte).
func should_act(trigger_id: String) -> bool:
	if _acted < act_on.size() and act_on[_acted] == trigger_id:
		_acted += 1
		return true
	return false


## Tous les déclencheurs prévus ont été activés.
func acted_all() -> bool:
	return _acted >= act_on.size()


## Prochain choix à faire.
func next_choice() -> int:
	var option := choices[_chosen] if _chosen < choices.size() else 0
	_chosen += 1
	return option


## Prochain geste dans un écran du foyer ou de la forge.
func next_camp() -> String:
	var command := camp[_camp_done] if _camp_done < camp.size() else "partir"
	_camp_done += 1
	return command


## Un repos au foyer reste à faire : le bot garde ses soins du sac, comme un joueur qui
## sait qu'il va dormir au feu.
func rest_planned() -> bool:
	return camp.slice(_camp_done).has("reposer")


## Prochaine destination à choisir sur la carte ("" une fois la liste épuisée : RETOUR).
func next_destination() -> String:
	var id := destinations[_travelled] if _travelled < destinations.size() else ""
	_travelled += 1
	return id


## Gestes du siège pas encore donnés (puis plus rien).
func next_army() -> Array[String]:
	var out := army.slice(_army_done)
	_army_done = army.size()
	return out


func status_name() -> String:
	return Status.keys()[status]
