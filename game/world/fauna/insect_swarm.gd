class_name InsectSwarm
extends Node3D
## Insectes autour de quelques foyers (papillons, libellules, lucioles) : chacun dessine sa
## boucle lente ([FaunaPaths.wander]) et s'écarte de Kamé quand il passe. Un MultiMesh.

var homes: Array[Vector3] = []
var shape: String = "papillon"
var size: float = 0.09
var radius: float = 2.5
var heights: Vector2 = Vector2(0.4, 1.6)
var rate: float = 0.8
var flee: float = 2.5
var bodies: MultiMeshInstance3D
var home_of: PackedInt32Array = PackedInt32Array()
var lifts: PackedFloat32Array = PackedFloat32Array()
var phases: PackedFloat32Array = PackedFloat32Array()
var time: float = 0.0
## Écart de chaque insecte (lissé, pour qu'il revienne doucement).
var _push: Array[Vector3] = []


static func create(def: Dictionary, home_spots: Array[Vector3], count: int, seed: int) -> InsectSwarm:
	var swarm := InsectSwarm.new()
	swarm.name = "Nuee_" + String(def.get("forme", "papillon"))
	swarm.homes = home_spots
	swarm.shape = String(def.get("forme", "papillon"))
	swarm.size = float(def.get("taille", 0.09))
	swarm.radius = float(def.get("rayon", 2.5))
	var h: Array = def.get("hauteur", [0.4, 1.6])
	swarm.heights = Vector2(float(h[0]), float(h[h.size() - 1]))
	swarm.rate = float(def.get("vitesse", 0.8))
	swarm.flee = float(def.get("fuite", 2.5))
	var colors: Array = def.get("couleurs", ["#FFFFFF"])
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	swarm.bodies = FaunaMeshes.instance(swarm.shape, count)
	swarm.bodies.name = "Insectes"
	swarm.add_child(swarm.bodies)
	for i in count:
		swarm.home_of.append(i % maxi(1, home_spots.size()))
		swarm.lifts.append(rng.randf_range(swarm.heights.x, swarm.heights.y))
		swarm.phases.append(rng.randf() * TAU)
		swarm._push.append(Vector3.ZERO)
		swarm.bodies.multimesh.set_instance_color(i, Color(String(colors[i % colors.size()])))
	swarm.advance(0.0, Vector3(INF, 0, INF))
	return swarm


## Avance de [param delta] secondes, Kamé étant en [param player].
func advance(delta: float, player: Vector3) -> void:
	time += delta
	var mm := bodies.multimesh
	var glow := shape == "luciole"
	for i in home_of.size():
		var home := homes[home_of[i]] if not homes.is_empty() else Vector3.ZERO
		var base := home + Vector3.UP * lifts[i]
		var own := rate * (0.7 + fmod(phases[i], 0.6))
		var at := base + FaunaPaths.wander(time, radius, 0.35, phases[i], own)
		var ahead := base + FaunaPaths.wander(time + 0.05, radius, 0.35, phases[i], own)
		var wanted := FaunaPaths.repel(at, player, flee)
		_push[i] = _push[i].lerp(wanted, minf(1.0, delta * (6.0 if wanted.length() > 0.0 else 1.0)))
		at += _push[i]
		var basis := Basis.IDENTITY
		if not glow:
			basis = Basis(Vector3.UP, FaunaPaths.heading(at - _push[i], ahead) + PI)
		mm.set_instance_transform(i, Transform3D(basis.scaled(Vector3.ONE * size), at))
		mm.set_instance_custom_data(i, Color(phases[i] / TAU, 1.0, 0.0, 0.0))
