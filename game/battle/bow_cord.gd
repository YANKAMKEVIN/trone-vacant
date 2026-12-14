class_name BowCord
extends Node3D
## La corde suit les deux poupées de l'arc et la main qui tire ; elle revient au lâcher réel.

var bow: MeshInstance3D
var skeleton: Skeleton3D
var hand: int = -1
var length_m: float = 1.35
var _draw: bool = false
var _snap: float = 0.0
var _segments: Array[MeshInstance3D] = []
var _arrow: MeshInstance3D


func _ready() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(String(ArmamentMesh.data().palette.corde[0]))
	material.roughness = 0.9
	for i in 2:
		var segment := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.002
		mesh.bottom_radius = 0.002
		mesh.height = 1.0
		mesh.radial_segments = 6
		mesh.rings = 0
		segment.mesh = mesh
		segment.material_override = material
		segment.layers = 3
		add_child(segment)
		_segments.append(segment)

	_arrow = MeshInstance3D.new()
	_arrow.mesh = ArmamentMesh.arrow()
	_arrow.layers = 3
	add_child(_arrow)


func draw() -> void:
	_draw = true
	_snap = 1.0


func release() -> void:
	_draw = false


func _process(delta: float) -> void:
	if not is_instance_valid(bow) or not is_instance_valid(skeleton) or hand < 0:
		return
	if not _draw:
		_snap = move_toward(_snap, 0.0, delta / 0.055)
	var a := to_local(bow.to_global(Vector3(0, -length_m / 2, 0)))
	var b := to_local(bow.to_global(Vector3(0, length_m / 2, 0)))
	var hand_at := to_local(skeleton.to_global(skeleton.get_bone_global_pose(hand).origin))
	var middle := (a + b).lerp(hand_at * 2, _snap) * 0.5
	_arrow.visible = _draw
	var aim := (a + b) / 2 - hand_at
	if _draw and aim.length_squared() > 0.00001:
		_arrow.position = hand_at
		var up := Vector3.RIGHT if absf(aim.normalized().dot(Vector3.UP)) > 0.95 else Vector3.UP
		_arrow.basis = Basis.looking_at(aim, up) * Basis(Vector3.RIGHT, -PI / 2)
	var points: Array[Vector3] = [a, middle, b]
	for i in 2:
		var direction := points[i + 1] - points[i]
		var segment := _segments[i]
		segment.position = (points[i] + points[i + 1]) / 2
		if direction.length_squared() < 0.00001:
			segment.hide()
			continue
		segment.show()
		var up := Vector3.RIGHT if absf(direction.normalized().dot(Vector3.UP)) > 0.95 \
			else Vector3.UP
		segment.basis = Basis.looking_at(direction, up) * Basis(Vector3.RIGHT, PI / 2)
		segment.scale = Vector3(1, direction.length(), 1)
