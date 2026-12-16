class_name DialogueKey
extends RefCounted
## Lumière latérale d'un plan serré de dialogue (étude d'Expedition 33 : une seule source dure
## sur le côté, une moitié du visage dans l'ombre). Logique pure : où poser la lumière et si elle
## s'allume. Réglages dans `lumiere` de `data/recit/mise_en_scene.json`.


## La lumière s'allume-t-elle pour ce plan et ce niveau de graphismes ?
static func applies(kind: String, tier: String, data: Dictionary) -> bool:
	if data.is_empty():
		return false
	return kind in (data.get("plans", []) as Array) and tier in (data.get("niveaux", []) as Array)


## Énergie de la lumière pour [param kind] (0 si le plan n'en reçoit pas).
static func energy(kind: String, data: Dictionary) -> float:
	return float((data.get("energie", {}) as Dictionary).get(kind, 0.0))


## Position de la lumière : sur le côté du visage [param face] vu de la caméra [param eye],
## écartée de l'axe caméra-visage de « angle_deg », du côté opposé à [param side] (celui du
## champ-contrechamp), un peu au-dessus du visage. Le tout dans le plan horizontal de l'axe.
static func position(face: Vector3, eye: Vector3, side: float, data: Dictionary) -> Vector3:
	var axis := Vector3(eye.x - face.x, 0.0, eye.z - face.z)
	axis = Vector3(0.0, 0.0, 1.0) if axis.length() < 0.01 else axis.normalized()
	var turn := deg_to_rad(float(data.get("angle_deg", 68.0))) * (-1.0 if side >= 0.0 else 1.0)
	var dir := axis.rotated(Vector3.UP, turn)
	return face + dir * float(data.get("distance", 1.7)) + Vector3.UP * float(data.get("hauteur", 0.3))
