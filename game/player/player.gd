class_name Player
extends CharacterBody3D
## Le joueur (Kamé, ou Sika dans ses chapitres : [member hero]) : corps physique déplacé par [PlayerMotor], corps visible [KameModel]
## (modèle peint et animations Mixamo réglées sur la vitesse réelle).
##
## Entrée : [member forced_input] (bot) sinon le joystick tactile, sinon le clavier.

## Kamé a 12 ans et mesure 1,35 m (data/player/locomotion.json, modèle).
const HEIGHT: float = 1.35
const RADIUS: float = 0.25

var motor: PlayerMotor = PlayerMotor.load_default()
## Orientation de la caméra, pour que « vers le haut du joystick » parte devant l'écran.
var camera_yaw: float = 0.0
## Joystick tactile (facultatif).
var stick: TouchStick
## Entrée imposée par le bot ; Vector2.INF = aucune.
var forced_input: Vector2 = Vector2.INF
var forced_run: bool = false
## Milieu sous les pieds ([ClimateGround]) : vitesse et droit de courir.
var speed_scale: float = 1.0
var run_allowed: bool = true
## Kamé court en ce moment (le guet voit plus loin dans une gorge ou sur les toits).
var running: bool = false
var facing: float = 0.0
var model: KameModel
## Héros joué (`data/partie/heros.json`) : son modèle et ses animations. À poser avant l'entrée
## dans l'arbre.
var hero: String = PartyState.leader()
var _body: Node3D
var _turn_rate: float = 0.0


func _ready() -> void:
	var shape := CapsuleShape3D.new()
	shape.radius = RADIUS
	shape.height = HEIGHT
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = HEIGHT / 2
	add_child(collider)
	_body = Node3D.new()
	_body.name = "Corps"
	add_child(_body)
	model = KameModel.new()
	model.loco = Locomotion.load_hero(hero)
	model.name = "Kame"
	_body.add_child(model)
	floor_snap_length = 0.3
	_body.rotation.y = facing


func set_facing(yaw: float) -> void:
	facing = yaw
	if _body != null:
		_body.rotation.y = yaw


func read_input() -> Vector2:
	if forced_input != Vector2.INF:
		return forced_input
	if stick != null and stick.vector != Vector2.ZERO:
		return stick.vector
	return Input.get_vector("move_left", "move_right", "move_back", "move_forward")


func _physics_process(delta: float) -> void:
	var raw := read_input()
	var run := forced_run if forced_input != Vector2.INF else Input.is_action_pressed("run")
	running = motor.runs(raw, run, run_allowed)
	var flat := motor.step_velocity(Vector2(velocity.x, velocity.z), raw, run, camera_yaw, delta,
		run_allowed, speed_scale)
	velocity.x = flat.x
	velocity.z = flat.y
	velocity.y = 0.0 if is_on_floor() else velocity.y - motor.gravity * delta
	move_and_slide()
	var before := facing
	if flat.length() > 0.05:
		set_facing(motor.turn_toward(facing, PlayerMotor.facing_yaw(flat), delta))
	_turn_rate = wrapf(facing - before, -PI, PI) / delta if delta > 0.0 else 0.0
	# Vitesse réellement parcourue (après les collisions) : un mur arrête aussi les pas.
	model.animate(ground_speed(), _turn_rate, delta)


## Vitesse horizontale réellement parcourue (m/s).
func ground_speed() -> float:
	var real := get_real_velocity()
	return Vector2(real.x, real.z).length()
