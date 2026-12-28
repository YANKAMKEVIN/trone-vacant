class_name RoomBuilder
extends RefCounted
## Construit la géométrie d'une salle ([RoomLayout]) avec ses collisions : architecture (sol,
## murs, marches, tapis) en volumes habillés de textures peintes ([SurfaceMaterial]), colonnes
## et objets peints posés depuis leurs modèles ([PropPlacer]), décor courant bâti sur place
## ([KitBuildings]), tentures aux murs
## ([WallHangings]), semis de décor ([SceneryScatter]), cascades ([Waterfalls]) et eau vive ([RunningWater]). Les lumières et l'ambiance sont dans [RoomLighting].

const WALL_THICKNESS: float = 0.5


## Ajoute sous [param parent] le sol, les murs, le plafond (sauf à ciel ouvert), les zones de
## sol, les colonnes, l'estrade, le trône, les objets et les tentures.
static func build(layout: RoomLayout, parent: Node3D) -> Node3D:
	var root := Node3D.new()
	root.name = "Salle"
	parent.add_child(root)
	var palette: Dictionary = layout.data.get("palette", {})
	var surfaces: Dictionary = layout.data.get("surfaces", {})
	var stone := SurfaceMaterial.build(surfaces.get("stone", {}), palette.get("stone", "3a3633"))
	var floor_material := SurfaceMaterial.build(surfaces.get("floor", {}),
		palette.get("floor", "2a2624"))
	var gold := _material(palette.get("gold", "d8a93b"), 0.35, 0.8)
	var w := layout.size.x
	var h := layout.size.y
	var d := layout.size.z
	# Lieu tracé : un terrain qui suit les voies (talus, ravins, montées) à la place du sol plat.
	if layout.region != null:
		RegionBuilder.build(layout.region, root, layout.data.get("blocs", []), str(layout.data.sol),
			layout.data.get("matieres", {}))
		RegionScatter.build(layout.data.get("semis_region", []), layout.region, root)
	elif layout.trail != null:
		TrailBuilder.build(layout, root, floor_material, surfaces)
	else:
		_box(root, "Sol", Vector3(w, 0.2, d), Vector3(0, -0.1, 0), floor_material, true)
	# Plein air (climat) : ni plafond ni murs visibles, seulement des bords qui retiennent le
	# joueur. Lieu à ciel ouvert (« ciel ») : pas de plafond, des murs d'enceinte peints.
	var open := bool(layout.data.get("plein_air", false))
	if not open and not layout.data.has("ciel"):
		_box(root, "Plafond", Vector3(w, 0.2, d), Vector3(0, h + 0.1, 0), stone, false)
		_solid_slab(root, Vector3(w, 0.2, d), Vector3(0, h + 0.1, 0))
	var hidden := open or bool(layout.data.get("murs", {}).get("invisibles", false))
	for wall in _walls(root, layout, stone):
		wall.get_child(0).visible = not hidden
	var column_model: String = layout.data.get("columns", {}).get("model", "")
	for i in layout.columns.size():
		var at := layout.columns[i]
		if column_model.is_empty():
			_column(root, "Colonne%d" % i, at, layout.column_radius, layout.column_height, stone, gold)
		else:
			_model_column(root, "Colonne%d" % i, at, layout, column_model)
	_dais(root, layout, floor_material, gold)
	_carpet(root, layout.data.get("carpet", {}), surfaces.get("carpet", {}))
	GroundPatches.build(layout.data.get("zones", []), surfaces, root)
	PropPlacer.build(layout.data.get("props", []), root, layout.id)
	var houses := KitBuildings.build(layout.data.get("batisses", []), surfaces, root, _has_bake(layout.data))
	if layout.region != null:
		KitWind.add_far(houses)
	FootingDetail.build(layout, houses, root, surfaces)
	var architecture := str(layout.data.get("architecture", ""))
	if not architecture.is_empty():
		var plan := DataFile.load_dict(architecture)
		if str(plan.get("genre", "")) == "cour_monts":
			MountainYard.build(plan, surfaces, root)
		elif str(plan.get("genre", "")) == "salle_monts":
			GreatHall.build(plan, surfaces, root)
		elif str(plan.get("genre", "")) == "palais":
			PalaceWork.build(plan, surfaces, root, float(layout.data.get("lanternes", 1.0)))
		else:
			EkondoCourtyard.build(plan, surfaces.merged(plan.get("surfaces", {}), true), root)
	WallHangings.build(layout.data.get("hangings", []), root)
	if layout.has_relief():
		TrailBuilder.settle(layout, root)
	if layout.trail != null:
		TrailDressing.build(layout, root, surfaces)
	SceneryScatter.build(layout, root)
	Waterfalls.build(layout.data.get("cascades", []), root)
	BasinFall.build(layout.data.get("chutes", []), surfaces, root)
	PlaceSmoke.build(layout.data.get("fumees", []), root)
	RunningWater.build(layout, root)
	PlaceOutside.build(layout, root, surfaces)
	return root


## Murs d'enceinte. « murs.hauteur » abaisse les murs (jardin, forêt), « murs.nord » donne au
## mur du fond sa propre hauteur (la falaise des Veilleuses) ; la hauteur du lieu sinon.
## « murs.invisibles » : les murs retiennent sans se voir (la forêt continue derrière).
## « murs.ouverture_nord » (`centre` x, `largeur`) : baie de toute la hauteur du mur du fond, que l'on
## voit ouverte mais que l'on ne franchit pas : sa collision reste entière.
static func _walls(root: Node3D, layout: RoomLayout, stone: Material) -> Array[Node3D]:
	var walls: Dictionary = layout.data.get("murs", {})
	var w := layout.size.x
	var d := layout.size.z
	var h := float(walls.get("hauteur", layout.size.y))
	var north := float(walls.get("nord", h))
	var t := WALL_THICKNESS
	var back := _box(root, "MurNord", Vector3(w + 2 * t, north, t),
		Vector3(0, north / 2, -d / 2 - t / 2), stone, true)
	if walls.has("ouverture_nord"):
		(back.get_child(0) as MeshInstance3D).mesh = _open_wall(Vector3(w + 2 * t, north, t),
			walls.ouverture_nord)
	return [
		back,
		_box(root, "MurSud", Vector3(w + 2 * t, h, t), Vector3(0, h / 2, d / 2 + t / 2), stone, true),
		_box(root, "MurOuest", Vector3(t, h, d), Vector3(-w / 2 - t / 2, h / 2, 0), stone, true),
		_box(root, "MurEst", Vector3(t, h, d), Vector3(w / 2 + t / 2, h / 2, 0), stone, true)]


## Mur percé d'une baie sur toute sa hauteur : les deux pans en un seul maillage.
static func _open_wall(size: Vector3, gap: Dictionary) -> ArrayMesh:
	var centre := float(gap.get("centre", 0.0))
	var half := float(gap.get("largeur", 2.0)) / 2.0
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for span: Vector2 in [Vector2(-size.x / 2.0, centre - half), Vector2(centre + half, size.x / 2.0)]:
		var box := BoxMesh.new()
		box.size = Vector3(span.y - span.x, size.y, size.z)
		tool.append_from(box, 0, Transform3D(Basis(), Vector3((span.x + span.y) / 2.0, 0, 0)))
	return tool.commit()


## Colonne peinte : le modèle à la hauteur voulue, et un cylindre de collision du rayon du plan.
static func _model_column(root: Node3D, name: String, at: Vector2, layout: RoomLayout,
		model: String) -> void:
	var body := PropPlacer.place({"id": name, "model": model, "position": [at.x, 0.0, at.y],
		"height": layout.column_height, "collider": "none"})
	if body == null:
		return
	var shape := CylinderShape3D.new()
	shape.radius = layout.column_radius
	shape.height = layout.column_height
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = layout.column_height / 2.0
	body.add_child(collider)
	root.add_child(body)


## Tapis royal de l'entrée au pied de l'estrade : une bande et sa bordure dorée, sans collision.
static func _carpet(root: Node3D, carpet: Dictionary, surface: Dictionary) -> void:
	if carpet.is_empty():
		return
	var length: float = carpet.z_from - carpet.z_to
	var center: float = (carpet.z_from + carpet.z_to) / 2.0
	var width: float = carpet.width
	_box(root, "TapisBordure", Vector3(width + 0.24, 0.02, length), Vector3(0, 0.01, center),
		_material(carpet.get("border", "d8a93b"), 0.3, 0.7), false)
	_box(root, "Tapis", Vector3(width, 0.03, length - 0.12), Vector3(0, 0.015, center),
		SurfaceMaterial.build(surface, carpet.get("color", "3b2a78"), 0.0, 1.0), false)


static func _dais(root: Node3D, layout: RoomLayout, stone: Material, gold: Material) -> void:
	var dais: Dictionary = layout.data.get("dais", {})
	if dais.is_empty():
		return
	var z_front: float = dais.z_front
	var back := -layout.size.z / 2
	var step_h: float = dais.step_height
	var step_d: float = dais.step_depth
	for i in int(dais.steps):
		var front := z_front - i * step_d
		var height := (i + 1) * step_h
		var depth := front - back
		_box(root, "Marche%d" % i, Vector3(dais.width - i * 0.6, height, depth),
			Vector3(0, height / 2, front - depth / 2), stone, true)
		# Liseré doré au nez de chaque marche.
		_box(root, "Lisere%d" % i, Vector3(dais.width - i * 0.6, 0.04, 0.06),
			Vector3(0, height - 0.02, front - 0.03), gold, false)
	var throne: Dictionary = layout.data.get("throne", {})
	if throne.is_empty():
		return
	var top := int(dais.steps) * step_h
	var size: Array = throne.size
	var at: Array = throne.position
	_box(root, "TroneAssise", Vector3(size[0], size[1] * 0.3, size[2]),
		Vector3(at[0], top + size[1] * 0.15, at[1]), gold, true)
	_box(root, "TroneDossier", Vector3(size[0], size[1], size[2] * 0.25),
		Vector3(at[0], top + size[1] * 0.5, at[1] - size[2] * 0.4), gold, true)


static func _column(root: Node3D, name: String, at: Vector2, radius: float, height: float,
		stone: Material, gold: Material) -> void:
	var body := StaticBody3D.new()
	body.name = name
	body.position = Vector3(at.x, height / 2, at.y)
	root.add_child(body)
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 16
	mesh.rings = 1
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = stone
	body.add_child(instance)
	var ring := MeshInstance3D.new()
	var ring_mesh := CylinderMesh.new()
	ring_mesh.top_radius = radius * 1.15
	ring_mesh.bottom_radius = radius * 1.15
	ring_mesh.height = 0.25
	ring_mesh.radial_segments = 16
	ring_mesh.rings = 1
	ring.mesh = ring_mesh
	ring.material_override = gold
	ring.position.y = height / 2 - 0.6
	body.add_child(ring)
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	var collider := CollisionShape3D.new()
	collider.shape = shape
	body.add_child(collider)


static func _box(root: Node3D, name: String, size: Vector3, at: Vector3, material: Material,
		solid: bool) -> Node3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	if not solid:
		instance.name = name
		instance.position = at
		root.add_child(instance)
		return instance
	var body := StaticBody3D.new()
	body.name = name
	body.position = at
	root.add_child(body)
	body.add_child(instance)
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	body.add_child(collider)
	return body


## Arrête la caméra sous le plafond : sans lui, elle montait dans le noir au-dessus de la salle.
static func _solid_slab(root: Node3D, size: Vector3, at: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = "PlafondSolide"
	body.position = at
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	body.add_child(collider)
	root.add_child(body)


static func _material(hex: String, metallic: float = 0.0, roughness: float = 0.9) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(hex)
	material.metallic = metallic
	material.roughness = roughness
	return material


## Vrai si le lieu a une lumière cuite (la sienne ou celle d'un de ses éclairages) : ses volumes
## doivent garder leur chemin dans l'arbre ([KitModeled]).
static func _has_bake(data: Dictionary) -> bool:
	if data.has("lumiere_cuite"):
		return true
	for lighting: Dictionary in data.get("eclairages", {}).values():
		if lighting.has("lumiere_cuite"):
			return true
	return false
