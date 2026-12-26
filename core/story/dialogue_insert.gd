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


## Plan fixe écrit dans la réplique ({"oeil": [x, y, z], "vise": [x, y, z], "fov_deg",
## "lumiere": plan serré dont on reprend la lumière latérale}), en mètres dans le lieu ; vide s'il manque l'œil ou la visée.
## « depuis_heros » : l'œil et la visée se comptent depuis les pieds du héros ([param origin]), qui
## n'entre pas toujours au même point d'un déclencheur à rayon.
static func fixed(framing: Variant, spec: Dictionary, origin: Vector3 = Vector3.ZERO) -> Dictionary:
	if not framing is Dictionary:
		return {}
	var eye: Array = (framing as Dictionary).get("oeil", [])
	var aim: Array = (framing as Dictionary).get("vise", [])
	if eye.size() != 3 or aim.size() != 3:
		return {}
	var from := origin if (framing as Dictionary).get("depuis_heros", false) else Vector3.ZERO
	return {"oeil": from + Vector3(eye[0], eye[1], eye[2]), "vise": from + Vector3(aim[0], aim[1], aim[2]),
		"fov": float((framing as Dictionary).get("fov_deg", spec.get("fov_deg", 34.0))),
		"lumiere": str((framing as Dictionary).get("lumiere", ""))}


## Pose de la caméra : {"oeil", "vise", "fov"}. Elle se place du côté de [param from] (le visage
## de celui qui parle), écartée de « angle_deg » pour ne pas filmer de face, à une distance
## proportionnelle à la taille de l'objet.
static func pose(centre: Vector3, height: float, from: Vector3, spec: Dictionary) -> Dictionary:
	var axis := Vector3(from.x - centre.x, 0.0, from.z - centre.z)
	axis = Vector3(0.0, 0.0, 1.0) if axis.length() < 0.01 else axis.normalized()
	var dir := axis.rotated(Vector3.UP, deg_to_rad(float(spec.get("angle_deg", 24.0))))
	var dist := maxf(float(spec.get("distance_min", 1.4)), height * float(spec.get("facteur", 1.7)))
	return {"oeil": centre + dir * dist + Vector3.UP * float(spec.get("hauteur", 0.25)),
		"vise": centre, "fov": float(spec.get("fov_deg", 34.0))}
