class_name RegionBuilder
extends RefCounted
## Construit une région continue ([RegionMap]) : le terrain en morceaux, chacun en deux finesses (de
## près, au loin), une seule collision en carte de hauteurs, et les volumes gris du lieu (`blocs`).
## Seuls les morceaux devant la caméra sont dessinés.

## Côté d'un morceau (m), distance où il passe à la version simple, et pas de cette version [D].
const CHUNK: int = 50
const NEAR: float = 95.0
const FAR_STEP: int = 5
const TEXTURES: String = "res://assets/decor/savanes/textures/%s.jpg"
## Teintes : la latérite tire vers l'ocre rose, sinon le soleil du soir la rend rouge vif [D].
const TINTS := {"herbe_teinte": "fff0d8", "terre_teinte": "ccd2c2", "roche_teinte": "efe2dc"}
const GROUND := {"herbe": "herbe_seche", "laterite": "laterite", "sable": "lit_sable", "strates": "strates"}


## [param matter] : matières et teintes propres au lieu (`matieres`), sinon celles des Savanes.
static func build(map: RegionMap, root: Node3D, blocks: Array, soil: String, matter: Dictionary = {}) -> void:
	var body := StaticBody3D.new()
	body.name = "Sol"
	root.add_child(body)
	var shape := HeightMapShape3D.new()
	shape.map_width = map.side
	shape.map_depth = map.side
	shape.map_data = map.heights
	var collider := CollisionShape3D.new()
	collider.name = "Collision"
	collider.shape = shape
	body.add_child(collider)
	var material := ground_material(soil, matter)
	var meshes: Dictionary = BuiltMeshes.keep("terrain", hash([map.side, map.step, hash(map.heights)]), _terrain.bind(map))
	for row in range(0, map.side - 1, CHUNK):
		for column in range(0, map.side - 1, CHUNK):
			var near := chunk(map, column, row, 1, meshes)
			near.visibility_range_end = NEAR
			var far := chunk(map, column, row, FAR_STEP, meshes)
			far.visibility_range_begin = NEAR
			for mesh: MeshInstance3D in [near, far]:
				mesh.material_override = material
				mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				body.add_child(mesh)
	_blocks(blocks, map, root)


## Tous les maillages du terrain, rangés par [colonne, ligne, pas].
static func _terrain(map: RegionMap) -> Dictionary:
	var out := {}
	for row in range(0, map.side - 1, CHUNK):
		for column in range(0, map.side - 1, CHUNK):
			for pace: int in [1, FAR_STEP]:
				out[Vector3i(column, row, pace)] = _chunk_mesh(map, column, row, pace)
	return out


## Un morceau de terrain, posé à sa place ; [param meshes] : maillages déjà calculés ([method _terrain]).
static func chunk(map: RegionMap, column: int, row: int, pace: int, meshes: Dictionary = {}) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = "Terrain_%d_%d_%d" % [column, row, pace]
	var key := Vector3i(column, row, pace)
	node.mesh = meshes[key] if meshes.has(key) else _chunk_mesh(map, column, row, pace)
	node.position = _middle(map, column, row)
	return node


static func _middle(map: RegionMap, column: int, row: int) -> Vector3:
	return Vector3(column + CHUNK / 2.0, 0.0, row + CHUNK / 2.0) * map.step - Vector3(map.half(), 0.0, map.half())


## Ses points sont en repère du morceau, pour que sa distance à la caméra soit celle de son centre. Une
## jupe de deux mètres cache la fente entre deux finesses.
static func _chunk_mesh(map: RegionMap, column: int, row: int, pace: int) -> ArrayMesh:
	var count := CHUNK / pace + 1
	var middle := _middle(map, column, row)
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()
	# Une rangée de plus de chaque côté : la jupe, au même endroit que le bord mais plus bas.
	for j in range(-1, count + 1):
		for i in range(-1, count + 1):
			var c := column + clampi(i, 0, count - 1) * pace
			var r := row + clampi(j, 0, count - 1) * pace
			var skirt := i < 0 or j < 0 or i >= count or j >= count
			points.append(Vector3(c * map.step - map.half(), map.at(c, r) - (2.0 if skirt else 0.0),
				r * map.step - map.half()) - middle)
			normals.append(map.normal_at(c, r))
	var width := count + 2
	for j in width - 1:
		for i in width - 1:
			var a := j * width + i
			for k: int in [a, a + 1, a + width, a + 1, a + width + 1, a + width]:
				indices.append(k)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## Sol peint ([code]region_ground.gdshader[/code]) : la carte `sol` du lieu dit où l'on passe.
static func ground_material(soil: String, matter: Dictionary = {}) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = preload("res://game/world/region_ground.gdshader")
	for key: String in GROUND:
		material.set_shader_parameter(key, load(str(matter.get(key, TEXTURES % GROUND[key]))))
	material.set_shader_parameter("sol", load(soil))
	for key: String in TINTS:
		material.set_shader_parameter(key, Color(str(matter.get(key, TINTS[key]))))
	material.set_shader_parameter("fin", Graphics.model_detail() == ModelVariants.HIGH)
	return material


## Volumes gris, posés sur le relief : une collision par boîte pleine (`solide`), et un seul maillage
## par couleur, donc un appel de dessin.
static func _blocks(blocks: Array, map: RegionMap, root: Node3D) -> void:
	var holder := Node3D.new()
	holder.name = "Blocs"
	root.add_child(holder)
	var tools := {}
	for spec: Dictionary in blocks:
		var size := Vector3(spec.taille[0], spec.taille[2], spec.taille[1])
		# `absolu` : un pont garde sa propre hauteur au lieu de descendre au fond du ravin.
		var at := Vector3(spec.position[0], spec.position[1], spec.position[2])
		if not bool(spec.get("absolu", false)):
			at.y += map.height_at(Vector2(at.x, at.z))
		at.y += size.y / 2.0
		var turn := Basis(Vector3.UP, deg_to_rad(float(spec.get("yaw_deg", 0.0))))
		# `cache` : une collision seule, sous une pièce modelée qui n'en porte pas ([KitWind]).
		if not bool(spec.get("cache", false)):
			var color := str(spec.get("couleur", "9a948c"))
			if not tools.has(color):
				tools[color] = SurfaceTool.new()
				(tools[color] as SurfaceTool).begin(Mesh.PRIMITIVE_TRIANGLES)
			var box := BoxMesh.new()
			box.size = size
			(tools[color] as SurfaceTool).append_from(box, 0, Transform3D(turn, at))
		if not bool(spec.get("solide", true)):
			continue
		var body := StaticBody3D.new()
		body.name = str(spec.id)
		body.transform = Transform3D(turn, at)
		holder.add_child(body)
		var shape := BoxShape3D.new()
		shape.size = size
		var collider := CollisionShape3D.new()
		collider.shape = shape
		body.add_child(collider)
	for color: String in tools:
		var paint := StandardMaterial3D.new()
		paint.albedo_color = Color(color)
		paint.roughness = 0.95
		var mesh := MeshInstance3D.new()
		mesh.name = "Couleur_" + color
		mesh.mesh = (tools[color] as SurfaceTool).commit()
		mesh.material_override = paint
		holder.add_child(mesh)
