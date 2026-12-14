class_name BirdFlock
extends Node3D
## Petits oiseaux posés en groupe ([FlockMind]) : ils picorent, s'envolent ensemble quand Kamé
## approche, tournent au-dessus du lieu puis se posent plus loin. Un seul MultiMesh pour tout
## le vol (volumes provisoires du lot F1, [FaunaMeshes]).

## Dispersion des oiseaux autour du centre, posés puis en vol, en mètres [D].
const SPREAD_PERCHED: float = 1.3
const SPREAD_FLYING: float = 2.2
## Picorer : fréquence et hauteur des petits sauts [D].
const PECK_RATE: float = 3.0
const HOP: float = 0.06

var mind: FlockMind
var size: float = 0.3
var bodies: MultiMeshInstance3D
var offsets: Array[Vector3] = []
var phases: PackedFloat32Array = PackedFloat32Array()
var yaws: PackedFloat32Array = PackedFloat32Array()
## Hauteur du sol visible en (x, z) pour les oiseaux posés ; sans elle, celle de leur endroit.
var ground: Callable
var time: float = 0.0
var _last_centre: Vector3


static func create(def: Dictionary, spots: Array[Vector3], count: int, seed: int) -> BirdFlock:
	var flock := BirdFlock.new()
	flock.name = "Volee"
	flock.mind = FlockMind.create(spots, def)
	flock.size = float(def.get("envergure", 0.3))
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var color := Color(String(def.get("couleur", "#333333")))
	flock.bodies = FaunaMeshes.instance("oiseau", count)
	flock.bodies.name = "Oiseaux"
	flock.add_child(flock.bodies)
	for i in count:
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf())
		flock.offsets.append(Vector3(cos(a) * r, rng.randf_range(-0.4, 0.4), sin(a) * r))
		flock.phases.append(rng.randf())
		flock.yaws.append(rng.randf() * TAU)
		var shade := rng.randf_range(0.85, 1.1)
		flock.bodies.multimesh.set_instance_color(i, Color(color.r * shade, color.g * shade,
			color.b * shade))
	flock._last_centre = flock.mind.centre
	flock.advance(0.0, Vector3(INF, 0, INF))
	return flock


## Avance de [param delta] secondes, Kamé étant en [param player].
func advance(delta: float, player: Vector3) -> void:
	time += delta
	mind.step(delta, Vector2(player.x, player.z))
	var lift := mind.lift
	var flying := mind.state != FlockMind.State.PERCHED
	var travel := mind.centre - _last_centre
	_last_centre = mind.centre
	var course := atan2(travel.x, travel.z) + PI if travel.length_squared() > 0.000001 else 0.0
	var spread := lerpf(SPREAD_PERCHED, SPREAD_FLYING, lift)
	var mm := bodies.multimesh
	for i in offsets.size():
		var o := offsets[i]
		var at := mind.centre + Vector3(o.x, 0.0, o.z) * spread
		var yaw := yaws[i]
		var flap := 0.0
		if flying:
			at.y += o.y * lift * 1.5 + sin(time * 2.0 + phases[i] * TAU) * 0.15 * lift
			yaw = lerp_angle(yaw, course, lift)
			flap = 1.0
		else:
			# Picorer : petits sauts décalés, le bec qui plonge.
			var peck := maxf(0.0, sin(time * PECK_RATE + phases[i] * TAU))
			if ground.is_valid():
				at.y = float(ground.call(Vector2(at.x, at.z)))
			at.y += peck * HOP
			yaw += sin(time * 0.5 + phases[i] * 9.0) * 0.6
		var basis := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, 0.0 if flying else -0.25)
		mm.set_instance_transform(i, Transform3D(basis.scaled(Vector3.ONE * size), at))
		mm.set_instance_custom_data(i, Color(phases[i], flap, 0.0, 0.0))
