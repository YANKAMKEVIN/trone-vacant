class_name StrideMeter
extends RefCounted
## Mesure la foulée d'une animation de déplacement en place. Pendant l'appui (pied au plus
## bas), le pied posé recule sous le corps exactement à la vitesse où le corps doit avancer :
## cette vitesse × la durée du cycle donne la distance d'un cycle (deux pas). Le décalage est
## l'instant (fraction du cycle) où le pied est le plus en avant : il aligne marche et course
## sur la même pose.

const SAMPLES: int = 120
## Le pied est « posé » à moins de cette hauteur (m) au-dessus de son point le plus bas.
const PLANTED: float = 0.01


## Rend {distance, duration, offset} ; [param model] doit être dans l'arbre de scène.
static func measure(model: Node3D, clip: String, foot_bone: String) -> Dictionary:
	var player: AnimationPlayer = model.find_children("*", "AnimationPlayer", true, false)[0]
	var skeleton: Skeleton3D = model.find_children("*", "Skeleton3D", true, false)[0]
	var bone := skeleton.find_bone(foot_bone)
	var length := player.get_animation(clip).length
	player.play(clip)
	var points: Array[Vector3] = []
	for i in SAMPLES:
		player.seek(length * i / SAMPLES, true)
		points.append(skeleton.get_bone_global_pose(bone).origin)
	player.stop()
	var low := INF
	var front := 0
	for i in SAMPLES:
		low = minf(low, points[i].y)
		if points[i].z > points[front].z:
			front = i
	var step := length / SAMPLES
	var speeds: Array[float] = []
	for i in SAMPLES:
		if points[i].y < low + PLANTED:
			var before := points[(i - 1 + SAMPLES) % SAMPLES]
			var after := points[(i + 1) % SAMPLES]
			speeds.append((before.z - after.z) / (2.0 * step))
	speeds.sort()
	var speed: float = speeds[speeds.size() / 2] if not speeds.is_empty() else 0.0
	return {
		"distance": snappedf(speed * length, 0.0001),
		"duration": snappedf(length, 0.0001),
		"offset": snappedf(float(front) / SAMPLES, 0.0001),
	}
