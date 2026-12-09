class_name FollowCamera
extends Node3D
## Caméra à la troisième personne qui suit le joueur ; le pouce droit la fait tourner
## ([method rotate_by], appelé par [TouchStick] côté droit). Un bras à ressort
## ([SpringArm3D]) la rapproche quand un mur ou une colonne passe derrière le joueur : elle ne
## sort jamais de la salle. Valeurs [D] du socle.

const DISTANCE: float = 6.5
const PITCH_DEG: float = -28.0
const HEIGHT: float = 1.5
const FOLLOW: float = 8.0

var target: Node3D
var yaw: float = 0.0
var arm: SpringArm3D
var camera: Camera3D


func _ready() -> void:
	arm = SpringArm3D.new()
	arm.name = "Bras"
	arm.spring_length = DISTANCE
	arm.margin = 0.3
	var probe := SphereShape3D.new()
	probe.radius = 0.3
	arm.shape = probe
	arm.rotation.x = deg_to_rad(PITCH_DEG)
	if target is CollisionObject3D:
		arm.add_excluded_object((target as CollisionObject3D).get_rid())
	add_child(arm)
	camera = Camera3D.new()
	camera.name = "Camera"
	camera.fov = 55.0
	camera.near = 0.1
	camera.far = 80.0
	arm.add_child(camera)
	camera.make_current()
	rotation.y = yaw


func rotate_by(radians: float) -> void:
	yaw = wrapf(yaw + radians, -PI, PI)
	rotation.y = yaw


func snap() -> void:
	if target != null:
		global_position = target.global_position + Vector3.UP * HEIGHT


func _physics_process(delta: float) -> void:
	if target == null:
		return
	var goal := target.global_position + Vector3.UP * HEIGHT
	global_position = global_position.lerp(goal, clampf(FOLLOW * delta, 0.0, 1.0))
