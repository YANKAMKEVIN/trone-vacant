class_name KitModeled
extends RefCounted
## Habille une bâtisse de [KitBuildings] de ses formes modelées ([KitShapes]) : les volumes en
## boîtes qui portaient la façade, le toit, le muret ou le rocher cèdent la place à des blocs aux
## arêtes arrondies, un chaume qui retombe, des pierres appareillées, des rochers à facettes. Les
## portes, tissus, poteaux et colliders ne bougent pas.
##
## Une lumière cuite retrouve ses volumes par leur chemin dans l'arbre : tant qu'un lieu n'a pas
## été recuit, ses boîtes restent à leur rang, cachées (`keep_proxies`), et les formes modelées
## s'ajoutent après elles. Sans lumière cuite, les boîtes sont retirées.

## Rang, dans le corps d'une bâtisse, des volumes remplacés (ordre de construction de
## [KitBuildings]) : maison : soubassement, murs, toit ; abri : dalle, toit (après ses quatre poteaux) ; muret et rocher :
## tous les volumes visibles.
const REPLACED := {
	"maison": [0, 1, 5],
	"abri": [0, 9],
	"muret": [0, 1],
	"rocher": [0],
}


static func dress(body: StaticBody3D, kind: String, size: Vector3, m: Dictionary,
		keep_proxies: bool) -> void:
	var seed_value := hash(body.name)
	var replaced: Array[Node] = []
	for rank: int in REPLACED.get(kind, []):
		if rank < body.get_child_count():
			replaced.append(body.get_child(rank))
	match kind:
		"maison":
			_house(body, size, m, seed_value)
		"abri":
			_shelter(body, size, m, seed_value)
		"muret":
			_add(body, KitShapes.stone_wall(size, seed_value), Vector3.ZERO, m.pierre_seche)
		"rocher":
			var rock := _add(body, KitShapes.rock(size, seed_value), Vector3(0, size.y / 0.75 * 0.25, 0),
				m.roche)
			rock.scale = Vector3(size.x, size.y / 0.75, size.z)
	for node in replaced:
		if keep_proxies:
			_hide(node)
		else:
			body.remove_child(node)
			node.free()


static func _house(body: Node3D, size: Vector3, m: Dictionary, seed_value: int) -> void:
	var base := minf(KitBuildings.BASE_HEIGHT, size.y * 0.3)
	var foot := KitShapes.block(Vector3(size.x + 0.1, base + 0.1, size.z + 0.1), 0.06, 0.02, 0.035,
		seed_value, -(base + 0.1) / 2.0)
	_add(body, foot, Vector3(0, base / 2.0 + 0.05, 0), m.pierre_seche)
	var wall_h := size.y - base
	var walls := KitShapes.block(Vector3(size.x, wall_h, size.z), 0.16, 0.05, 0.03, seed_value + 1,
		-wall_h / 2.0 - base, 5)
	_add(body, walls, Vector3(0, base + wall_h / 2.0, 0), m.terre)
	_roof(body, size, m.chaume, seed_value)


static func _shelter(body: Node3D, size: Vector3, m: Dictionary, seed_value: int) -> void:
	var slab := KitShapes.block(Vector3(size.x, 0.3, size.z), 0.08, 0.02, 0.03, seed_value, -0.1)
	_add(body, slab, Vector3(0, 0.1, 0), m.pierre_seche)
	_roof(body, size, m.chaume, seed_value)


static func _roof(body: Node3D, size: Vector3, material: Material, seed_value: int) -> void:
	var height := maxf(size.x, size.z) * 0.45
	var mesh := KitShapes.thatch_roof(Vector3(size.x, height, size.z), KitBuildings.ROOF_OVERHANG,
		0.12, 0.04, seed_value)
	_add(body, mesh, Vector3(0, size.y - 0.05, 0), material)


static func _add(body: Node3D, mesh: Mesh, at: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	body.add_child(instance)
	return instance


## Cache le volume [param node] (et ses mailles s'il groupe un toit) sans le retirer de l'arbre.
static func _hide(node: Node) -> void:
	if node is Node3D:
		(node as Node3D).visible = false
