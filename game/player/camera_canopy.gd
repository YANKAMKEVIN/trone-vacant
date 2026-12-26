class_name CameraCanopy
extends RefCounted
## Ramures où la caméra d'exploration ne doit pas s'arrêter. La collision d'un arbre est son tronc :
## le bras de [FollowCamera] passait donc entre les branches, qui barraient l'image. Chaque arbre à
## branches basses déclare un cylindre debout (champ `ramure` de sa forme : rayon, bas, hauteur, en
## mètres du modèle) ; la caméra s'avance devant lui, comme devant un mur. Ce volume n'est pas un corps
## physique : ni le héros, ni les rayons du jeu ne le rencontrent.

const GROUP: String = "ramure_camera"
## Pas d'échantillonnage du bras et marge gardée devant la ramure (m) [D].
const STEP: float = 0.15
const MARGIN: float = 0.35
## Recul minimal laissé à la caméra, même sous l'arbre (m) [D].
const MIN_ROOM: float = 1.2
## Vitesse à laquelle le recul se rouvre une fois la ramure passée (m/s) [D].
const RELEASE: float = 5.0


## Ramures des pièces qui ne se posent qu'en semis (sans forme de collision) [D].
const LOOSE := {"jeune_arbre": [1.7, 1.9, 2.2, 0.9, 1.2, 0.7]}


## Ramure [rayon, bas, hauteur] d'une pièce de semis, vide si elle n'en a pas.
static func of_piece(piece: String) -> Array:
	if LOOSE.has(piece):
		return LOOSE[piece]
	if not KitWind.SHAPES.has(piece) and not RegionKits.builds(piece):
		return []
	return KitWind.shape_of(piece).get("ramure", [])


## Déclare la ramure d'une pièce posée : [param spec] = [rayon, bas, hauteur] à l'échelle 1, répété
## pour chaque étage (la couronne, puis la fourche plus étroite sous elle).
static func attach(body: Node3D, spec: Array, ratio: float) -> Marker3D:
	var first: Marker3D = null
	for i in range(0, spec.size() - 2, 3):
		var mark := Marker3D.new()
		mark.name = "Ramure" if i == 0 else "Ramure%d" % (i / 3)
		mark.position = Vector3(0.0, float(spec[i + 1]) * ratio, 0.0)
		mark.set_meta("rayon", float(spec[i]) * ratio)
		mark.set_meta("hauteur", float(spec[i + 2]) * ratio)
		mark.add_to_group(GROUP)
		body.add_child(mark)
		first = mark if first == null else first
	return first


## Recul libre depuis [param from] le long de [param direction] (unitaire), au plus [param length] :
## la distance du premier point pris dans une ramure, moins la marge ; [param length] si rien ne gêne.
static func room(tree: SceneTree, from: Vector3, direction: Vector3, length: float) -> float:
	if tree == null or length <= MIN_ROOM:
		return length
	var near: Array[Marker3D] = []
	for node: Node in tree.get_nodes_in_group(GROUP):
		var mark := node as Marker3D
		if mark == null or not mark.is_inside_tree():
			continue
		var reach := length + float(mark.get_meta("rayon"))
		var flat := mark.global_position - from
		if Vector2(flat.x, flat.z).length() <= reach:
			near.append(mark)
	if near.is_empty():
		return length
	var along := MIN_ROOM
	while along <= length:
		var point := from + direction * along
		for mark in near:
			if _holds(mark, point):
				return maxf(along - MARGIN, MIN_ROOM)
		along += STEP
	return length


static func _holds(mark: Marker3D, point: Vector3) -> bool:
	var base := mark.global_position
	if point.y < base.y or point.y > base.y + float(mark.get_meta("hauteur")):
		return false
	return Vector2(point.x - base.x, point.z - base.z).length() <= float(mark.get_meta("rayon"))
