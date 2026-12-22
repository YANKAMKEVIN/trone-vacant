class_name RegionBuilder
extends RefCounted
## Construit une région continue ([RegionMap]) : le terrain en morceaux, chacun en deux finesses (de
## près, au loin), une seule collision en carte de hauteurs, et les volumes gris du lieu (`blocs`).
## Seuls les morceaux devant la caméra sont dessinés.

## Côté d'un morceau (m), distance où il passe à la version simple, et pas de cette version [D].
const CHUNK: int = 50
const NEAR: float = 95.0
const FAR_STEP: int = 5
const TONES: Array = ["b5b07a", "f2d3a8", "a8988c", "e8d070", "d8b08c"]


static func build(map: RegionMap, root: Node3D, blocks: Array) -> void:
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
	var material := ground_material()
	for row in range(0, map.side - 1, CHUNK):
		for column in range(0, map.side - 1, CHUNK):
			var near := chunk(map, column, row, 1)
			near.visibility_range_end = NEAR
			var far := chunk(map, column, row, FAR_STEP)
			far.visibility_range_begin = NEAR
			for mesh: MeshInstance3D in [near, far]:
				mesh.material_override = material
				mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				body.add_child(mesh)
	_blocks(blocks, map, root)


## Un morceau de terrain : ses points sont en repère du morceau, pour que sa distance à la caméra soit
## celle de son centre. Une jupe de deux mètres cache la fente entre deux finesses.
static func chunk(map: RegionMap, column: int, row: int, pace: int) -> MeshInstance3D:
	var count := CHUNK / pace + 1
	var middle := Vector3(column + CHUNK / 2.0, 0.0, row + CHUNK / 2.0) * map.step \
		- Vector3(map.half(), 0.0, map.half())
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	var tones := TONES.map(func(t: String) -> Color: return Color(t).srgb_to_linear())
	# Une rangée de plus de chaque côté : la jupe, au même endroit que le bord mais plus bas.
	for j in range(-1, count + 1):
		for i in range(-1, count + 1):
			var c := column + clampi(i, 0, count - 1) * pace
			var r := row + clampi(j, 0, count - 1) * pace
			var skirt := i < 0 or j < 0 or i >= count or j >= count
			points.append(Vector3(c * map.step - map.half(), map.at(c, r) - (2.0 if skirt else 0.0),
				r * map.step - map.half()) - middle)
			normals.append(map.normal_at(c, r))
			colors.append(tones[map.matter(c, r)])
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
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var node := MeshInstance3D.new()
	node.name = "Terrain_%d_%d_%d" % [column, row, pace]
	node.mesh = mesh
	node.position = middle
	return node


static func ground_material() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.albedo_texture = load("res://assets/decor/chapitre1/textures/monts_terre.jpg")
	material.uv1_triplanar = true
	material.uv1_world_triplanar = true
	material.uv1_scale = Vector3.ONE * 0.18
	material.roughness = 0.97
	material.metallic_specular = 0.1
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
