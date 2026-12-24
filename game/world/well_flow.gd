class_name WellFlow
extends Node3D
## L'eau soulevée du puits vers sa vasque. Réparation locale, sans son ni particules.

var motion: WindMotion
var drops: MultiMesh
var crown: MeshInstance3D
var _time: float = 0.0
var _fill: float = 0.0


static func attach(model: Node3D, wind: WindMotion) -> WellFlow:
	var flow := WellFlow.new()
	flow.name = "EauRetrouvee"
	flow.motion = wind
	model.add_child(flow)
	return flow


func _ready() -> void:
	var water := StandardMaterial3D.new()
	water.albedo_color = Color("a0d4cc")
	water.metallic = 0.18
	water.roughness = 0.22
	water.emission_enabled = true
	water.emission = Color("327d87")
	water.emission_energy_multiplier = 0.18
	var drop := SphereMesh.new()
	drop.radius = 1.0
	drop.height = 2.0
	drop.radial_segments = 8
	drop.rings = 4
	drop.material = water
	drops = MultiMesh.new()
	drops.transform_format = MultiMesh.TRANSFORM_3D
	drops.mesh = drop
	drops.instance_count = 16
	var body := MultiMeshInstance3D.new()
	body.multimesh = drops
	add_child(body)
	crown = MeshInstance3D.new()
	var rim := TorusMesh.new()
	rim.inner_radius = 0.14
	rim.outer_radius = 0.16
	rim.rings = 32
	rim.ring_segments = 6
	rim.material = water
	crown.mesh = rim
	crown.position.y = 2.19
	add_child(crown)
	_apply(true)
	visible = false


func _process(delta: float) -> void:
	var on := maxf(KitWind.energy, motion.local_energy) > 0.5
	_fill = move_toward(_fill, 1.0 if on else 0.0, delta * 2.5)
	visible = _fill > 0.01
	if not visible: return
	var reduced := Settings.values.switch("mouvements_reduits")
	if not reduced: _time += delta
	_apply(reduced)


func _apply(reduced: bool) -> void:
	for i in drops.instance_count:
		var phase := fposmod(float(i) / float(drops.instance_count) + (0.0 if reduced else _time * 0.62), 1.0)
		var angle := phase * TAU * 1.7 + float(i % 3) * TAU / 3.0
		var radius := 0.055 + 0.025 * sin(phase * PI)
		var at := Vector3(cos(angle) * radius, 0.58 + phase * 1.12 * _fill, sin(angle) * radius)
		var size := Vector3(0.018, 0.038, 0.018) * _fill
		drops.set_instance_transform(i, Transform3D(Basis.from_scale(size), at))
	crown.scale = Vector3.ONE * _fill
	if motion.floating != null:
		crown.position.y = 2.19 + motion.floating.position.y
