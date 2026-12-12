class_name DialogueFrame
extends RefCounted
## Cadrages des plans de dialogue (logique pure, section `plans` de `mise_en_scene.json`) : la
## pose de la caméra (œil, point visé, champ) pour filmer celui qui parle, d'après la place des
## deux visages. Le côté de la caméra reste le même toute la scène (règle des 180° : les deux
## personnages gardent leur côté de l'écran d'un plan à l'autre).


## Côté de la ligne entre les deux visages où se tient la caméra [param camera] : +1 ou −1.
## La scène le garde du début à la fin.
static func side_of(speaker: Vector3, listener: Vector3, camera: Vector3) -> float:
	var axis := _flat(speaker - listener)
	var mid := (speaker + listener) * 0.5
	return 1.0 if _perpendicular(axis).dot(_flat_vec(camera - mid)) >= 0.0 else -1.0


## Pose du plan [param kind] sur [param speaker] (visage de celui qui parle), face à
## [param listener] (visage de celui qui écoute), du côté [param side] :
## {"oeil": Vector3, "vise": Vector3, "fov": float}.
static func frame(kind: String, speaker: Vector3, listener: Vector3, side: float,
		plans: Dictionary) -> Dictionary:
	var spec: Dictionary = plans.get(kind, {})
	var axis := _flat(speaker - listener)
	var across := _perpendicular(axis) * side
	var eye: Vector3
	var subject := speaker
	match kind:
		"large":
			subject = (speaker + listener) * 0.5
			var apart := _flat_vec(speaker - listener).length()
			var dist := maxf(float(spec.get("distance_min", 2.6)), apart * float(spec.get("facteur", 1.25)))
			eye = subject + across * dist + Vector3.UP * float(spec.get("hauteur", 0.1))
		"epaule":
			eye = listener - axis * float(spec.get("recul", 0.85)) + across * float(spec.get("cote", 0.5)) \
				+ Vector3.UP * float(spec.get("hauteur", 0.08))
		_:
			var angle := deg_to_rad(float(spec.get("angle_deg", 20.0)))
			var toward := (-axis * cos(angle) + across * sin(angle)).normalized()
			eye = speaker + toward * float(spec.get("distance", 1.5)) + Vector3.UP * float(spec.get("hauteur", 0.0))
	var fov := float(spec.get("fov_deg", 36.0))
	return {"oeil": eye, "vise": aim_for(eye, subject, fov, float(spec.get("cadrage", 0.3))), "fov": fov}


## Point visé pour que [param face] apparaisse remonté de [param framing] demi-hauteur d'image
## au-dessus du centre (le panneau de dialogue occupe le bas de l'écran).
static func aim_for(eye: Vector3, face: Vector3, fov_deg: float, framing: float) -> Vector3:
	var dist := eye.distance_to(face)
	return face - Vector3.UP * dist * tan(deg_to_rad(fov_deg) * 0.5) * framing


## Visage virtuel en face de [param face], à [param reach] mètres dans la direction [param yaw]
## (0 regarde vers −z) : l'interlocuteur d'un personnage seul en scène.
static func ahead_of(face: Vector3, yaw: float, reach: float = 2.0) -> Vector3:
	return face + Vector3(-sin(yaw), 0.0, -cos(yaw)) * reach


## Hauteur d'image (entre −1 en bas et 1 en haut) où [param point] apparaît depuis la pose
## ([param eye], [param aim], [param fov_deg]) ; sert aux tests de cadrage.
static func screen_height(eye: Vector3, aim: Vector3, fov_deg: float, point: Vector3) -> float:
	var forward := (aim - eye).normalized()
	var right := forward.cross(Vector3.UP).normalized()
	var up := right.cross(forward)
	var rel := point - eye
	var depth := rel.dot(forward)
	if depth <= 0.0:
		return INF
	return rel.dot(up) / depth / tan(deg_to_rad(fov_deg) * 0.5)


static func _flat(v: Vector3) -> Vector3:
	var flat := Vector3(v.x, 0.0, v.z)
	return flat.normalized() if flat.length() > 0.001 else Vector3.FORWARD


static func _flat_vec(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


static func _perpendicular(axis: Vector3) -> Vector3:
	return axis.cross(Vector3.UP).normalized()
