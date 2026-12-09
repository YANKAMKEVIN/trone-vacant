class_name Player
extends CharacterBody3D
## Le joueur (Kamé). Socle : une capsule neutre ; le modèle 3D et ses animations Mixamo
## arrivent en phase 2 sans changer ce contrat (déplacement par [PlayerMotor]).
##
## Entrée : [member forced_input] (bot) sinon le joystick tactile, sinon le clavier.

const HEIGHT: float = 1.75
const RADIUS: float = 0.32

var motor: PlayerMotor = PlayerMotor.load_default()
## Orientation de la caméra, pour que « vers le haut du joystick » parte devant l'écran.
var camera_yaw: float = 0.0
## Joystick tactile (facultatif).
var stick: TouchStick
## Entrée imposée par le bot ; Vector2.INF = aucune.
var forced_input: Vector2 = Vector2.INF
var forced_run: bool = false
var facing: float = 0.0
var _body: Node3D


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
	var mesh := CapsuleMesh.new()
	mesh.radius = RADIUS
	mesh.height = HEIGHT
	var capsule := MeshInstance3D.new()
	capsule.mesh = mesh
	capsule.position.y = HEIGHT / 2
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("b08a68")
	capsule.material_override = material
	_body.add_child(capsule)
	var front := MeshInstance3D.new()
	var front_mesh := BoxMesh.new()
	front_mesh.size = Vector3(0.18, 0.08, 0.12)
	front.mesh = front_mesh
	front.position = Vector3(0, HEIGHT * 0.82, -RADIUS)
	front.material_override = material
	_body.add_child(front)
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
	var flat := motor.step_velocity(Vector2(velocity.x, velocity.z), raw, run, camera_yaw, delta)
	velocity.x = flat.x
	velocity.z = flat.y
	velocity.y = 0.0 if is_on_floor() else velocity.y - motor.gravity * delta
	move_and_slide()
	if flat.length() > 0.05:
		set_facing(motor.turn_toward(facing, PlayerMotor.facing_yaw(flat), delta))


## Vitesse horizontale (m/s), pour les animations à venir.
func ground_speed() -> float:
	return Vector2(velocity.x, velocity.z).length()
