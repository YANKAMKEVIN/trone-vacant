class_name GroundPatches
extends RefCounted
## Zones de sol d'un lieu (section `zones` de `data/lieux/<id>.json`) : tapis, parterres
## d'herbe, sentier, bassin. Chacune est une dalle peinte posée sur le sol, habillée d'une
## texture de « surfaces » ([SurfaceMaterial]).
##
## Champs : `id`, `surface` (clé de « surfaces »), `centre` [x, z], `taille` [largeur,
## profondeur], `hauteur` (épaisseur, 2 cm par défaut), `y` (hauteur du dessus si la dalle est
## posée sur une autre), `solide` (collision : un bassin qu'on ne traverse pas), `couleur`
## (teinte si la texture manque), `metal` (reflet métallique, pour l'eau).

## Épaisseur d'une zone sans « hauteur » [D] : juste au-dessus du sol, sans z-fighting.
const DEFAULT_HEIGHT: float = 0.02


## Ajoute les zones sous [param parent] (nœud « Zones ») ; rend ce nœud.
static func build(zones: Array, surfaces: Dictionary, parent: Node3D) -> Node3D:
	var root := Node3D.new()
	root.name = "Zones"
	parent.add_child(root)
	for zone: Dictionary in zones:
		root.add_child(place(zone, surfaces))
	return root


## Une zone : une dalle de la taille voulue, son dessus à `y` (son épaisseur sinon).
static func place(zone: Dictionary, surfaces: Dictionary) -> Node3D:
	var size: Array = zone.get("taille", [1.0, 1.0])
	var at: Array = zone.get("centre", [0.0, 0.0])
	var height := float(zone.get("hauteur", DEFAULT_HEIGHT))
	var top := float(zone.get("y", height))
	var box := Vector3(size[0], height, size[1])
	var spec: Dictionary = surfaces.get(str(zone.get("surface", "")), {})
	var material := SurfaceMaterial.build(spec, str(zone.get("couleur", "3a3633")),
		float(zone.get("metal", 0.0)))
	var mesh := BoxMesh.new()
	mesh.size = box
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var position := Vector3(at[0], top - height / 2.0, at[1])
	if not bool(zone.get("solide", false)):
		instance.name = str(zone.get("id", "zone"))
		instance.position = position
		return instance
	var body := StaticBody3D.new()
	body.name = str(zone.get("id", "zone"))
	body.position = position
	body.add_child(instance)
	var shape := BoxShape3D.new()
	# Un bassin bas se franchirait d'un pas : la collision monte à hauteur de hanche.
	shape.size = Vector3(box.x, maxf(box.y, 1.0), box.z)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = shape.size.y / 2.0 - height / 2.0
	body.add_child(collider)
	return body
