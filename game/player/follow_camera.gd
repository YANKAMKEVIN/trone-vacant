class_name FollowCamera
extends Node3D
## Caméra à la troisième personne qui suit le joueur ; le pouce droit la fait tourner
## ([method rotate_by]) et l'incline entre deux limites ([method tilt_by]), appelés par
## [TouchStick] côté droit. Un bras à ressort
## ([SpringArm3D]) la rapproche quand un mur ou une colonne passe derrière le joueur : elle ne
## sort jamais de la salle. Réglages : `data/player/camera.json`.

const PATH: String = "res://data/player/camera.json"

var settings: Dictionary = DataFile.load_dict(PATH)

var target: Node3D
var yaw: float = 0.0
## Inclinaison du bras (négative : la caméra regarde vers le bas).
var pitch: float = deg_to_rad(float(settings.get("pitch_deg", -28.0)))
var arm: SpringArm3D
var camera: Camera3D


func _ready() -> void:
	arm = SpringArm3D.new()
	arm.name = "Bras"
	arm.spring_length = float(settings.get("distance", 6.0))
	arm.margin = 0.3
	var probe := SphereShape3D.new()
	probe.radius = 0.3
	arm.shape = probe
	arm.rotation.x = pitch
	if target is CollisionObject3D:
		arm.add_excluded_object((target as CollisionObject3D).get_rid())
	add_child(arm)
	camera = Camera3D.new()
	camera.name = "Camera"
	camera.fov = float(settings.get("fov_deg", 42.0))
	camera.near = float(settings.get("near", 0.1))
	camera.far = float(settings.get("far", 80.0))
	arm.add_child(camera)
	camera.make_current()
	_add_fill_light()
	rotation.y = yaw


func rotate_by(radians: float) -> void:
	yaw = wrapf(yaw + radians, -PI, PI)
	rotation.y = yaw


## Incline la caméra : positif pour regarder plus haut. Bornée par `pitch_min_deg` (le plus
## plongeant) et `pitch_max_deg` (le plus à l'horizontale) pour ne jamais passer sous le sol.
func tilt_by(radians: float) -> void:
	var low := deg_to_rad(float(settings.get("pitch_min_deg", -60.0)))
	var high := deg_to_rad(float(settings.get("pitch_max_deg", -10.0)))
	pitch = clampf(pitch + radians, low, high)
	if arm != null:
		arm.rotation.x = pitch


func snap() -> void:
	if target != null:
		global_position = _goal()


func _physics_process(delta: float) -> void:
	if target == null:
		return
	var rate := float(settings.get("follow", 6.0))
	global_position = global_position.lerp(_goal(), clampf(rate * delta, 0.0, 1.0))


func _goal() -> Vector3:
	return target.global_position + Vector3.UP * float(settings.get("target_height", 1.0))


## Lumière douce qui suit la caméra et n'éclaire que les personnages (couche [constant
## KameModel.CHARACTER_LAYER]) : Kamé reste lisible de dos dans la salle obscure.
func _add_fill_light() -> void:
	var data: Dictionary = settings.get("fill_light", {})
	if data.is_empty():
		return
	var light := OmniLight3D.new()
	light.name = "LumierePersonnage"
	light.light_color = Color(str(data.get("color", "ffffff")))
	light.light_energy = float(data.get("energy", 0.5))
	light.omni_range = float(data.get("range", 8.0))
	light.position.y = float(data.get("height", 1.5))
	light.light_cull_mask = 1 << (KameModel.CHARACTER_LAYER - 1)
	light.shadow_enabled = false
	camera.add_child(light)
