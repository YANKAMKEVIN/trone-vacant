class_name ContextTarget
extends RefCounted
## Choix de l'élément du bouton contextuel (bible UI/UX) : il apparaît quand Kamé est à moins
## de [member reach] mètres d'un élément utile et lui fait face ; s'il y en a deux, celui que
## Kamé regarde le plus droit gagne. Logique pure, sur le plan (x, z).

## Distance maximale (1,5 m [D]).
var reach: float = 1.5
## Demi-angle du regard, en degrés (60° [D] : « lui fait face »).
var half_angle_deg: float = 60.0


## Index de la cible choisie dans [param targets] (positions sur le plan, avec leur rayon
## d'approche facultatif), ou -1. [param facing] = orientation du joueur (radians, convention
## de [method PlayerMotor.facing_yaw] : 0 regarde vers −z).
func pick(at: Vector2, facing: float, targets: Array[Vector2], radii: Array[float] = []) -> int:
	var forward := Vector2(-sin(facing), -cos(facing))
	var limit := cos(deg_to_rad(half_angle_deg))
	var best := -1
	var best_score := -INF
	for i in targets.size():
		var offset := targets[i] - at
		var extra := radii[i] if i < radii.size() else 0.0
		var distance := offset.length()
		if distance > reach + extra:
			continue
		var alignment := 1.0 if distance < 0.01 else forward.dot(offset / distance)
		if alignment < limit:
			continue
		var score := alignment - distance * 0.01
		if score > best_score:
			best_score = score
			best = i
	return best
