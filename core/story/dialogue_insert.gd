class_name DialogueInsert
extends RefCounted
## Plan d'insert d'un dialogue (étude d'Expedition 33 : un gros plan d'objet entre deux répliques,
## l'arme, le sceau, le trône). Logique pure : retrouver l'objet dans les `props` du lieu et poser
## la caméra devant lui, du côté de celui qui parle. Réglages : `plans.insert` de
## `data/recit/mise_en_scene.json`.


## Centre et hauteur de l'objet [param id] parmi [param props] (liste `props` d'un lieu) ;
## vide si l'objet n'existe pas : {"centre": Vector3, "hauteur": float}.
static func focus(props: Array, id: String) -> Dictionary:
	for prop: Variant in props:
		if prop is Dictionary and str((prop as Dictionary).get("id", "")) == id:
			var at: Array = (prop as Dictionary).get("position", [0.0, 0.0, 0.0])
			var height := float((prop as Dictionary).get("height", 1.0))
			return {"centre": Vector3(at[0], at[1], at[2]) + Vector3.UP * height * 0.5,
				"hauteur": height}
	return {}


## Centre réel après pose sur le relief. La boîte est mesurée dans le repère du corps,
## puis transformée : un lieu en altitude ne renvoie pas la caméra sous le terrain.
static func live_focus(object: Node3D) -> Dictionary:
	var size: Vector3 = object.get_meta("size", Vector3.ONE)
	return {"centre": object.to_global(Vector3.UP * size.y * 0.5),
		"hauteur": size.y * object.global_basis.y.length()}


## Cherche un côté libre avant de reculer : un insert près d'un mur ne doit pas
## filmer depuis la pièce voisine. Vide si aucun angle n'est sûr (retour au locuteur).
static func clear_pose(centre: Vector3, height: float, from: Vector3, spec: Dictionary,
		ray: Callable) -> Dictionary:
	var angle := float(spec.get("angle_deg", 80.0))
	for alternative in [angle, -angle, 0.0, 90.0, -90.0, 180.0, 180.0 + angle]:
		var candidate := spec.duplicate()
		candidate["angle_deg"] = alternative
		var shot := pose(centre, height, from, candidate)
		if (ray.call(centre, shot.oeil) as Dictionary).is_empty():
			return shot
	return {}


## Pose de la caméra : {"oeil", "vise", "fov"}. Elle se place du côté de [param from] (le visage
## de celui qui parle), écartée de « angle_deg » pour ne pas filmer de face, à une distance
## proportionnelle à la taille de l'objet.
static func pose(centre: Vector3, height: float, from: Vector3, spec: Dictionary) -> Dictionary:
	var axis := Vector3(from.x - centre.x, 0.0, from.z - centre.z)
	axis = Vector3(0.0, 0.0, 1.0) if axis.length() < 0.01 else axis.normalized()
	var dir := axis.rotated(Vector3.UP, deg_to_rad(float(spec.get("angle_deg", 24.0))))
	var dist := maxf(float(spec.get("distance_min", 1.4)), height * float(spec.get("facteur", 2.6)))
	var eye := centre + dir * dist + Vector3.UP * float(spec.get("hauteur", 0.25))
	var fov := float(spec.get("fov_deg", 34.0))
	return {"oeil": eye, "vise": DialogueFrame.aim_for(eye, centre, fov,
		float(spec.get("cadrage", 0.25))), "fov": fov}
