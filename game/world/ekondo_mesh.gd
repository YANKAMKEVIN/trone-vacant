class_name EkondoMesh
extends RefCounted
## Atelier de maçonnerie : volumes arrondis regroupés par matière, un appel par lot.
## Les détails ne deviennent pas des centaines de nœuds ni de corps physiques.
var root: Node3D
var materials: Dictionary
var batches: Dictionary = {}
var serial := 0
var bevel := 0.045
## Donne une couleur blanche aux volumes qui n'en ont pas : un cylindre fondu dans le même lot qu'un
## bloc arrondi (occlusion dans les sommets) sortait sinon tout noir. Éteint pour les anciens décors.
var painted := false


func _init(parent: Node3D, palette: Dictionary) -> void:
	root = parent
	materials = palette


func put(mesh: Mesh, key: String, at: Vector3, angles := Vector3.ZERO) -> void:
	if not batches.has(key):
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		batches[key] = tool
	(batches[key] as SurfaceTool).append_from(_painted(mesh), 0,
		Transform3D(Basis.from_euler(angles), at))


## Le maillage, avec des sommets blancs s'il n'a pas de couleur et que le lot en porte ([member painted]).
func _painted(mesh: Mesh) -> Mesh:
	if not painted:
		return mesh
	var arrays := mesh.surface_get_arrays(0)
	if arrays[Mesh.ARRAY_COLOR] != null:
		return mesh
	var white := PackedColorArray()
	white.resize((arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())
	white.fill(Color.WHITE)
	arrays[Mesh.ARRAY_COLOR] = white
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return out


func block(size: Vector3, at: Vector3, key: String, angles := Vector3.ZERO,
		rounded: bool = false) -> void:
	serial += 1
	var mesh: Mesh
	if rounded:
		mesh = KitShapes.block(size, minf(bevel,
			minf(size.x, minf(size.y, size.z)) * 0.15), 0.008, 0.003,
			serial, -size.y / 2.0, 3)
	else:
		var box := BoxMesh.new()
		box.size = size
		mesh = box
	put(mesh, key, at, angles)


func beam(a: Vector3, b: Vector3, width: float, key: String) -> void:
	var box := BoxMesh.new()
	box.size = Vector3(width, width, a.distance_to(b))
	var direction := (b - a).normalized()
	var up := Vector3.RIGHT if absf(direction.dot(Vector3.UP)) > 0.98 else Vector3.UP
	var xf := Transform3D(Basis(), (a + b) / 2.0).looking_at(b, up)
	if not batches.has(key):
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		batches[key] = tool
	(batches[key] as SurfaceTool).append_from(_painted(box), 0, xf)


func cylinder(radius: float, height: float, at: Vector3, key: String,
		angles := Vector3.ZERO) -> void:
	frustum(radius, radius, height, at, key, angles)


func frustum(top: float, bottom: float, height: float, at: Vector3, key: String,
		angles := Vector3.ZERO) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = 24
	mesh.rings = 1
	put(mesh, key, at, angles)


func ring(radius: float, width: float, at: Vector3, key: String,
		angles := Vector3.ZERO) -> void:
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius - width
	mesh.outer_radius = radius
	mesh.rings = 48
	mesh.ring_segments = 8
	put(mesh, key, at, angles)


func solid(size: Vector3, at: Vector3, label: String) -> void:
	var body := StaticBody3D.new()
	body.name = label
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	body.add_child(collider)
	body.position = at
	root.add_child(body)


func finish() -> void:
	for key: String in batches:
		var mesh := MeshInstance3D.new()
		mesh.name = key
		mesh.mesh = (batches[key] as SurfaceTool).commit()
		mesh.material_override = materials[key]
		root.add_child(mesh)
