class_name DialogueClearance
extends RefCounted
## Cherche une vue dégagée sans pousser la caméra à l'intérieur du visage.


static func solve(pose: Dictionary, face: Vector3, kind: String, other: Vector3,
		side: float, settings: Dictionary, ray: Callable) -> Dictionary:
	var rules: Dictionary = settings.get("degagement", {})
	var minimum := float(rules.get("distance_min", 0.6))
	var margin := float(rules.get("marge", 0.15))
	var clipped := _clip(pose, face, minimum, margin, ray)
	if not clipped.is_empty():
		return clipped
	var plans: Dictionary = settings.get("plans", {})
	# Garder d'abord le contre-angle déjà utilisé par le moteur.
	if kind != "rapproche":
		var opposite := DialogueFrame.frame("rapproche", face, other, -side, plans)
		clipped = _clip(opposite, face, minimum, margin, ray)
		if not clipped.is_empty():
			return clipped
	for angle: Variant in rules.get("angles_deg", [45.0, 65.0, 80.0]):
		var alternatives := plans.duplicate(true)
		var close: Dictionary = alternatives.get("rapproche", {})
		close["angle_deg"] = float(angle)
		alternatives["rapproche"] = close
		for direction: float in [side, -side]:
			var candidate := DialogueFrame.frame("rapproche", face, other, direction, alternatives)
			clipped = _clip(candidate, face, minimum, margin, ray)
			if not clipped.is_empty():
				return clipped
	# Aucune vue sûre : conserver le recul écrit, jamais une caméra dans le crâne.
	return pose


static func _clip(pose: Dictionary, face: Vector3, minimum: float, margin: float,
		ray: Callable) -> Dictionary:
	var hit: Dictionary = ray.call(face, pose.oeil)
	if hit.is_empty():
		return pose
	var at: Vector3 = hit.position
	if face.distance_to(at) - margin < minimum:
		return {}
	var eye := at + (face - at).normalized() * margin
	var fov := float(pose.fov)
	return {"oeil": eye, "vise": DialogueFrame.aim_for(eye, face, fov, 0.3), "fov": fov}
