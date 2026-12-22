class_name PlayerMotor
extends RefCounted
## Déplacement libre du joueur sur le plan horizontal (`data/player/motor.json`).
## Logique pure : reçoit l'entrée (joystick ou clavier, déjà dans le repère de la caméra) et
## rend la vitesse horizontale et l'orientation. Le corps physique est dans game/player.

const PATH: String = "res://data/player/motor.json"

var walk_speed: float = 2.0
var run_speed: float = 4.8
var acceleration: float = 14.0
var deceleration: float = 20.0
var turn_speed: float = 12.0
var dead_zone: float = 0.15
var run_stick: float = 0.9
var gravity: float = 18.0
## Course lancée de Kamé (décision du 22 décembre : Alma plane, Kamé court) : après
## [member sprint_after] secondes de course sans s'arrêter, il prend [member sprint_speed] ; avec le Vent
## appris aux falaises, [member wind_speed]. [member sprint_top] : le plafond en cours (0 : pas lancé).
var sprint_speed: float = 5.6
var wind_speed: float = 7.4
var sprint_after: float = 0.8
var sprint_top: float = 0.0
var _run_time: float = 0.0


static func load_default() -> PlayerMotor:
	return PlayerMotor.from_data(DataFile.load_dict(PATH))


static func from_data(data: Dictionary) -> PlayerMotor:
	var motor := PlayerMotor.new()
	for key in ["walk_speed", "run_speed", "acceleration", "deceleration", "turn_speed",
			"dead_zone", "run_stick", "gravity", "sprint_speed", "wind_speed", "sprint_after"]:
		if data.has(key):
			motor.set(key, float(data[key]))
	return motor


## Entrée nettoyée : zone morte, longueur ramenée à 1 au plus, puis remise à l'échelle pour que
## la vitesse parte de 0 au bord de la zone morte (pas de saut de vitesse).
func shape_input(raw: Vector2) -> Vector2:
	var length := raw.length()
	if length <= dead_zone:
		return Vector2.ZERO
	var clamped := minf(length, 1.0)
	return raw / length * ((clamped - dead_zone) / (1.0 - dead_zone))


## Vitesse cible pour une entrée nettoyée : marche proportionnelle à l'inclinaison, course
## si [param run] ou si le joystick est poussé au bout ([member run_stick]).
## [param allow_run] faux (le milieu l'interdit : pont de corde sous le vent) : marche au plus.
func target_speed(shaped: Vector2, run: bool, allow_run: bool = true) -> float:
	var amount := shaped.length()
	if amount == 0.0:
		return 0.0
	if allow_run and (run or amount >= run_stick):
		return maxf(run_speed, sprint_top)
	return walk_speed * minf(1.0, amount / run_stick)


## Vrai si l'entrée [param raw] fait courir (bouton ou joystick au bout) et que c'est permis.
func runs(raw: Vector2, run: bool, allow_run: bool = true) -> bool:
	var amount := shape_input(raw).length()
	return allow_run and amount > 0.0 and (run or amount >= run_stick)


## Compte le temps de course : au bout de [member sprint_after], la course se lance ; elle retombe dès
## que Kamé marche, s'arrête, bute ([param speed] réelle trop basse) ou n'y a pas droit.
func track_sprint(is_running: bool, allowed: bool, wind: bool, speed: float, delta: float) -> void:
	if not allowed or not is_running or (_run_time > sprint_after and speed < run_speed * 0.6):
		_run_time = 0.0
		sprint_top = 0.0
		return
	_run_time += delta
	sprint_top = (wind_speed if wind else sprint_speed) if _run_time >= sprint_after else 0.0


## Vrai quand la course est lancée (caméra, vent autour du corps).
func sprinting() -> bool:
	return sprint_top > 0.0


## Nouvelle vitesse horizontale (x, z) depuis [param current] vers la direction de [param raw]
## (x à droite, y vers l'avant de la caméra), la caméra étant tournée de [param camera_yaw].
## [param scale] : vitesse du milieu (boue, gué, lit à sec) ; [param allow_run] : droit de courir.
func step_velocity(current: Vector2, raw: Vector2, run: bool, camera_yaw: float, delta: float,
		allow_run: bool = true, scale: float = 1.0) -> Vector2:
	var shaped := shape_input(raw)
	var speed := target_speed(shaped, run, allow_run) * scale
	var target := Vector2.ZERO
	if speed > 0.0:
		target = world_direction(shaped.normalized(), camera_yaw) * speed
	var rate := acceleration if speed > 0.0 else deceleration
	return current.move_toward(target, rate * delta)


## Direction monde (x, z) d'une entrée écran : y = vers l'avant (−z quand la caméra regarde
## vers −z), tournée de [param camera_yaw].
static func world_direction(input: Vector2, camera_yaw: float) -> Vector2:
	var forward := Vector2(-sin(camera_yaw), -cos(camera_yaw))
	var right := Vector2(cos(camera_yaw), -sin(camera_yaw))
	return (right * input.x + forward * input.y)


## Orientation (radians, autour de y) qui fait face à [param velocity] ; le modèle regarde vers
## −z à 0.
static func facing_yaw(velocity: Vector2) -> float:
	return atan2(-velocity.x, -velocity.y)


## Orientation rapprochée de [param target] sans dépasser [member turn_speed] × delta, par le
## plus court chemin.
func turn_toward(current: float, target: float, delta: float) -> float:
	var difference := wrapf(target - current, -PI, PI)
	var max_step := turn_speed * delta
	return current + clampf(difference, -max_step, max_step)
