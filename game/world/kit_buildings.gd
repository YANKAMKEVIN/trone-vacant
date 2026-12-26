class_name KitBuildings
extends RefCounted
## Décor courant d'un lieu bâti dans le moteur, sans modèle généré (section `batisses` de
## `data/lieux/<id>.json`) : maisons de terre au toit de chaume, abris ouverts, murets de pierre
## sèche et rochers. Règle de Kevin (10 décembre) : les crédits de génération 3D vont aux pièces
## uniques ; le décor courant est fait gratuitement, en volumes habillés des textures peintes du
## lieu ([SurfaceMaterial], projection triplanaire).
##
## Champs : `id`, `type` (maison, abri, muret, rocher), `position` [x, y, z] (pied), `yaw_deg`,
## `taille` [largeur, profondeur, hauteur] (pour une maison : hauteur des murs ; un rocher :
## diamètre et hauteur). [KitVillage] ajoute les cases rondes, les greniers et les objets de cour
## (types et champs décrits là-bas), [KitWind] les pièces de la science du vent. Matériaux : clés `terre`, `pierre_seche`, `chaume`, `bois`, `roche` des
## « surfaces » du lieu (une couleur unie si la clé manque).

const TYPES: PackedStringArray = ["maison", "abri", "muret", "rocher"]
## Débord du toit de chaume au-delà des murs, en mètres [D].
const ROOF_OVERHANG: float = 0.45
## Hauteur du soubassement de pierre sèche d'une maison [D].
const BASE_HEIGHT: float = 0.6
## Couleurs de secours si une texture manque [D].
const FALLBACK := {"terre": "b0803f", "pierre_seche": "6e7278", "chaume": "a8834a",
	"bois": "4a3626", "roche": "6e7278", "tissu": "2c3a6e"}


## Ajoute les bâtisses sous [param parent] (nœud « Batisses ») ; rend ce nœud.
static func build(specs: Array, surfaces: Dictionary, parent: Node3D,
		keep_bake_proxies: bool = true) -> Node3D:
	var root := Node3D.new()
	root.name = "Batisses"
	parent.add_child(root)
	var materials := materials_for(surfaces)
	for spec: Dictionary in specs:
		var node := place(spec, materials, keep_bake_proxies)
		if node != null:
			root.add_child(node)
	return root


## Matériaux des bâtisses, d'après les « surfaces » du lieu.
static func materials_for(surfaces: Dictionary) -> Dictionary:
	var materials := {}
	for key: String in FALLBACK:
		var material := SurfaceMaterial.build(surfaces.get(key, {}), FALLBACK[key])
		# La lumière cuite des formes ([KitShapes]) est dans leurs couleurs de sommet.
		material.vertex_color_use_as_albedo = true
		# La paille ne luit pas : à contre-jour, ses brins piquaient de points blancs.
		if key == "chaume":
			material.metallic_specular = 0.08
		materials[key] = material
	# Pierre des murets en `galets` : la teinte de chaque pierre est dans ses sommets.
	if surfaces.has("galet"):
		materials["galet"] = SurfaceMaterial.build(surfaces.galet, FALLBACK.pierre_seche)
		materials.galet.vertex_color_use_as_albedo = true
		materials.galet.vertex_color_is_srgb = true
		materials.galet.metallic_specular = 0.12
	return materials


## Une bâtisse ; null si son type est inconnu. [param keep_bake_proxies] : le lieu a une lumière
## cuite, dont la carte retrouve ses volumes par leur chemin (docs/tech/lumiere.md) : les volumes
## en boîtes restent à leur place, cachés, et les formes modelées s'ajoutent derrière eux. À la
## prochaine cuisson du lieu, les boîtes pourront partir ([KitModeled.dress]).
static func place(spec: Dictionary, materials: Dictionary,
		keep_bake_proxies: bool = true) -> StaticBody3D:
	var kind := str(spec.get("type", ""))
	var village := kind in KitVillage.TYPES
	var wind := KitWind.builds(kind)
	if not kind in TYPES and not village and not wind:
		push_error("Bâtisse de type inconnu : %s" % kind)
		return null
	var size_a: Array = spec.get("taille", [2.0, 2.0, 2.0])
	var size := Vector3(size_a[0], size_a[2], size_a[1])
	var body := StaticBody3D.new()
	body.name = str(spec.get("id", kind))
	var at: Array = spec.get("position", [0.0, 0.0, 0.0])
	body.position = Vector3(at[0], at[1], at[2])
	body.rotation.y = deg_to_rad(float(spec.get("yaw_deg", 0.0)))
	match kind:
		"maison":
			_house(body, size, materials)
		"abri":
			_shelter(body, size, materials)
		"muret":
			_wall(body, size, materials)
		"rocher":
			_rock(body, size, materials, hash(body.name))
	if wind:
		KitWind.build(body, kind, size, materials)
	elif village:
		KitVillage.build(body, kind, size, materials, spec)
		# Le linge n'a pas de collision : décor seul, masqué au niveau bas.
		if kind == "linge":
			body.add_to_group(TrailDressing.DENSE_GROUP)
	else:
		KitModeled.dress(body, kind, size, materials, keep_bake_proxies)
		# `galets` (teintes) : le muret est en pierres sèches jointives ([DryStone]), sans jour entre elles.
		if kind == "muret" and spec.has("galets"):
			var stones := body.get_child(-1) as MeshInstance3D
			stones.mesh = DryStone.wall(size, hash(body.name), spec.galets, 1.4)
			stones.material_override = materials.get("galet", materials.pierre_seche)
		if kind == "maison" and spec.has("motif"):
			KitVillage.house_frieze(body, size, spec)
	if not kind in KitVillage.LIGHT and not KitWind.is_light(kind):
		body.set_meta("size", size)
	body.set_meta("kind", kind)
	# `absolu` : un pont garde sa propre hauteur au lieu de descendre au fond du ravin.
	if bool(spec.get("absolu", false)):
		body.set_meta("absolu", true)
	return body


static func _house(body: StaticBody3D, size: Vector3, m: Dictionary) -> void:
	var base := minf(BASE_HEIGHT, size.y * 0.3)
	_box(body, Vector3(size.x + 0.1, base, size.z + 0.1), Vector3(0, base / 2, 0), m.pierre_seche)
	_box(body, Vector3(size.x, size.y - base, size.z),
		Vector3(0, base + (size.y - base) / 2, 0), m.terre)
	var front := size.z / 2
	_box(body, Vector3(1.0, 1.9, 0.12), Vector3(0, base + 0.95 - 0.3, front + 0.04), m.bois)
	_box(body, Vector3(0.6, 1.4, 0.04), Vector3(0.9, base + 1.0, front + 0.03), m.tissu)
	_box(body, Vector3(0.5, 0.5, 0.1), Vector3(-size.x / 4 - 0.3, size.y - 0.9, front + 0.03), m.bois)
	_roof(body, size, size.y, m.chaume)
	_collider(body, Vector3(size.x, size.y, size.z), size.y / 2)


static func _shelter(body: StaticBody3D, size: Vector3, m: Dictionary) -> void:
	_box(body, Vector3(size.x, 0.25, size.z), Vector3(0, 0.125, 0), m.pierre_seche)
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			var at := Vector3(sx * (size.x / 2 - 0.25), size.y / 2, sz * (size.z / 2 - 0.25))
			_cylinder(body, 0.14, size.y, at, m.bois)
			var shape := CylinderShape3D.new()
			shape.radius = 0.18
			shape.height = size.y
			var collider := CollisionShape3D.new()
			collider.shape = shape
			collider.position = at
			body.add_child(collider)
	_roof(body, size, size.y, m.chaume)
	_box(body, Vector3(0.7, 1.2, 0.03), Vector3(size.x / 2 - 0.6, size.y - 0.7, size.z / 2 - 0.25),
		m.tissu)


static func _wall(body: StaticBody3D, size: Vector3, m: Dictionary) -> void:
	_box(body, Vector3(size.x, size.y - 0.12, size.z), Vector3(0, (size.y - 0.12) / 2, 0),
		m.pierre_seche)
	_box(body, Vector3(size.x + 0.08, 0.12, size.z + 0.1), Vector3(0, size.y - 0.06, 0), m.roche)
	_collider(body, size, size.y / 2)


## Rocher : une sphère bosselée par un bruit tiré de son nom (le même rocher à chaque visite).
static func _rock(body: StaticBody3D, size: Vector3, m: Dictionary, seed_value: int) -> void:
	var sphere := SphereMesh.new()
	sphere.radial_segments = 14
	sphere.rings = 8
	var noise := FastNoiseLite.new()
	noise.seed = seed_value
	noise.frequency = 1.6
	var tool := SurfaceTool.new()
	tool.create_from(sphere, 0)
	var data := MeshDataTool.new()
	var mesh := tool.commit()
	data.create_from_surface(mesh, 0)
	for i in data.get_vertex_count():
		var v := data.get_vertex(i)
		var bump := 1.0 + 0.22 * noise.get_noise_3dv(v * 2.0)
		# Base aplatie : le rocher est posé, pas une boule.
		data.set_vertex(i, Vector3(v.x * bump, maxf(v.y * bump, -0.25), v.z * bump))
	var shaped := ArrayMesh.new()
	data.commit_to_surface(shaped)
	tool.clear()
	tool.create_from(shaped, 0)
	tool.generate_normals()
	var instance := MeshInstance3D.new()
	instance.mesh = tool.commit()
	instance.material_override = m.roche
	instance.scale = Vector3(size.x, size.y / 0.75, size.z)
	instance.position.y = size.y / 0.75 * 0.25
	body.add_child(instance)
	var shape := CylinderShape3D.new()
	shape.radius = minf(size.x, size.z) * 0.4
	shape.height = size.y
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = size.y / 2
	body.add_child(collider)


## Toit en pyramide (cône à quatre pans) posé sur [param top], débordant des murs.
static func _roof(body: Node3D, size: Vector3, top: float, material: Material) -> void:
	var cone := CylinderMesh.new()
	cone.radial_segments = 4
	cone.rings = 1
	cone.top_radius = 0.0
	cone.bottom_radius = sqrt(0.5)
	cone.height = 1.0
	var height := maxf(size.x, size.z) * 0.45
	var instance := MeshInstance3D.new()
	instance.mesh = cone
	instance.material_override = material
	var holder := Node3D.new()
	holder.scale = Vector3(size.x + 2 * ROOF_OVERHANG, height, size.z + 2 * ROOF_OVERHANG)
	holder.position.y = top + height / 2 - 0.05
	instance.rotation.y = PI / 4
	holder.add_child(instance)
	body.add_child(holder)


static func _box(body: Node3D, size: Vector3, at: Vector3, material: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	body.add_child(instance)


static func _cylinder(body: Node3D, radius: float, height: float, at: Vector3,
		material: Material) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius * 1.1
	mesh.height = height
	mesh.radial_segments = 8
	mesh.rings = 1
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	body.add_child(instance)


static func _collider(body: StaticBody3D, size: Vector3, y: float) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = y
	body.add_child(collider)
