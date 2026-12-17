class_name BattleDecorSight
extends RefCounted
## Les accessoires décoratifs n'ont pas toujours de collision physique (poteaux de la cour).
## Leurs boîtes locales permettent d'écarter un angle qui masque un combattant.


static func meshes(stage: BattleStage) -> Array[MeshInstance3D]:
	var result: Array[MeshInstance3D] = []
	var owner := stage.get_parent()
	var objects: Node
	while owner != null:
		objects = owner.get_node_or_null("Salle/Objets")
		if objects != null:
			break
		owner = owner.get_parent()
	if objects == null:
		return result
	for mesh: MeshInstance3D in objects.find_children("*", "MeshInstance3D", true, false):
		if mesh.is_visible_in_tree() and mesh.get_aabb().size.y >= 0.3:
			result.append(mesh)
	return result


static func blocked(stage: BattleStage, frame: Transform3D, bodies: Array,
		decor: Array[MeshInstance3D]) -> int:
	var count := 0
	var eye := stage.to_global(frame.origin)
	for body: Dictionary in bodies:
		for part: float in [0.25, 0.6, 0.95]:
			var end := stage.to_global((body.pieds as Vector3) + Vector3.UP * float(body.taille) * part)
			for mesh in decor:
				if mesh.get_aabb().intersects_segment(mesh.to_local(eye), mesh.to_local(end)) != null:
					count += 1
					break
	return count


static func angle(stage: BattleStage, lead: Dictionary, enemy: Dictionary, spec: Dictionary) -> float:
	var decor := meshes(stage)
	var best := float(spec.biais_deg)
	var minimum := 7
	for value: float in spec.get("angles_libres", [best]):
		var candidate := spec.duplicate(true)
		candidate.biais_deg = value
		var frame := BattleFraming.base(lead, [], [enemy], candidate, stage.aspect())
		var score := blocked(stage, frame, [lead, enemy], decor)
		if score < minimum:
			minimum = score
			best = value
		if score == 0:
			break
	return best
