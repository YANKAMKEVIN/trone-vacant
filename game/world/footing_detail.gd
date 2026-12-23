class_name FootingDetail
extends RefCounted
## Pied des bâtisses en plein air : une ombre de contact douce qui assombrit le sol autour des
## murs (les murs cessent de « flotter » sur l'herbe) et quelques cailloux éparpillés, tous
## semés par maison, abri, muret et rocher de [KitBuildings]. Deux appels de dessin pour tout un
## lieu (MultiMesh), sans collision ni ombre portée ; masqué au niveau bas avec le décor dense
## ([constant TrailDressing.DENSE_GROUP]). Réglages : `data/monde/pied_batisses.json`.

const PATH: String = "res://data/monde/pied_batisses.json"

static var _data: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


## Ajoute l'ombre de contact et les cailloux des bâtisses de [param batisses] sous [param root] ;
## rend le nœud « PiedBatisses » (vide s'il n'y a rien à semer).
static func build(layout: RoomLayout, batisses: Node3D, root: Node3D, surfaces: Dictionary) -> Node3D:
	var node := Node3D.new()
	node.name = "PiedBatisses"
	root.add_child(node)
	if not bool(layout.data.get("plein_air", false)) or batisses == null:
		return node
	var spec := data()
	var contacts: Array[Transform3D] = []
	var pebbles: Array[Transform3D] = []
	for body in batisses.get_children():
		if not body.has_meta("size"):
			continue
		var size: Vector3 = body.get_meta("size")
		var kind := str(body.get_meta("kind", ""))
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(body.name)
		contacts.append(_contact(body, size, spec))
		if kind != "rocher":
			_scatter_pebbles(body, size, spec, rng, pebbles)
	if layout.region != null:
		_seat(layout, contacts, float(spec.get("hauteur", 0.02)))
		_seat(layout, pebbles, 0.0)
	if not contacts.is_empty():
		node.add_child(_shadow_instance(contacts, spec))
	if not pebbles.is_empty():
		var materials := KitBuildings.materials_for(surfaces)
		node.add_child(_pebble_instance(pebbles, materials.roche, layout.region != null))
	node.add_to_group(TrailDressing.DENSE_GROUP)
	return node


## Sur le relief d'une région, ombres et cailloux se posent sur le sol, point par point.
static func _seat(layout: RoomLayout, list: Array[Transform3D], lift: float) -> void:
	for i in list.size():
		var at := list[i].origin
		list[i].origin.y = layout.ground_y(at.x, at.z) + lift


static func _contact(body: Node3D, size: Vector3, spec: Dictionary) -> Transform3D:
	var margin := float(spec.get("marge", 0.9))
	var basis := Basis(Vector3.UP, body.rotation.y).scaled(
		Vector3(size.x + margin * 2.0, 1.0, size.z + margin * 2.0))
	return Transform3D(basis, body.position + Vector3(0, float(spec.get("hauteur", 0.02)), 0))


static func _scatter_pebbles(body: Node3D, size: Vector3, spec: Dictionary,
		rng: RandomNumberGenerator, out: Array[Transform3D]) -> void:
	var count := clampi(int(size.x * size.z * float(spec.get("cailloux_par_m2", 0.5))),
		int(spec.get("cailloux_min", 3)), int(spec.get("cailloux_max", 12)))
	var small: float = spec.get("caillou_min", 0.07)
	var large: float = spec.get("caillou_max", 0.2)
	for i in count:
		# Un point sur le pourtour, un peu en dehors du mur.
		var side := rng.randf() * 2.0 - 1.0
		var out_by := rng.randf_range(0.1, 0.7)
		var local := Vector3.ZERO
		if rng.randf() < 0.5:
			local = Vector3(side * size.x / 2.0, 0, (size.z / 2.0 + out_by) * (1.0 if rng.randf() < 0.5 else -1.0))
		else:
			local = Vector3((size.x / 2.0 + out_by) * (1.0 if rng.randf() < 0.5 else -1.0), 0, side * size.z / 2.0)
		var s := rng.randf_range(small, large)
		var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * 0.7, s))
		var at := body.position + Basis(Vector3.UP, body.rotation.y) * local
		out.append(Transform3D(basis, at))


static func _shadow_instance(transforms: Array[Transform3D], spec: Dictionary) -> MultiMeshInstance3D:
	var quad := PlaneMesh.new()
	quad.size = Vector2.ONE
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var color := Color(str(spec.get("couleur", "#1a140e")))
	color.a = float(spec.get("opacite", 0.4))
	material.albedo_color = color
	material.albedo_texture = _soft_square()
	material.no_depth_test = false
	quad.material = material
	return _multimesh("OmbreContact", quad, transforms)


## Dans une région ([param plain]), les cailloux sont partout à la fois : une forme de 30 triangles.
static func _pebble_instance(transforms: Array[Transform3D], material: Material, plain: bool) -> MultiMeshInstance3D:
	var mesh: Mesh = KitShapes.rock(Vector3.ONE, 7)
	if plain:
		var ball := SphereMesh.new()
		ball.radial_segments = 5
		ball.rings = 2
		mesh = ball
	mesh.surface_set_material(0, material)
	return _multimesh("Cailloux", mesh, transforms)


static func _multimesh(name: String, mesh: Mesh, transforms: Array[Transform3D]) -> MultiMeshInstance3D:
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = transforms.size()
	for i in transforms.size():
		multi.set_instance_transform(i, transforms[i])
	var instance := MultiMeshInstance3D.new()
	instance.name = name
	instance.multimesh = multi
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return instance


## Carré doux : plein au centre, transparent sur le bord (aucune arête visible).
static func _soft_square() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1, 1, 1, 1))
	gradient.set_color(1, Color(1, 1, 1, 0))
	gradient.add_point(0.55, Color(1, 1, 1, 0.8))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_SQUARE
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	texture.width = 64
	texture.height = 64
	return texture
