class_name EkondoMesh
extends RefCounted
## Atelier de maçonnerie : volumes arrondis regroupés par matière, un appel par lot.
## Les détails ne deviennent pas des centaines de nœuds ni de corps physiques.
var root: Node3D
var materials: Dictionary
var batches: Dictionary = {}
var serial := 0


func _init(parent: Node3D, palette: Dictionary) -> void:
	root = parent
	materials = palette


func put(mesh: Mesh, key: String, at: Vector3, angles := Vector3.ZERO) -> void:
	if not batches.has(key):
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		batches[key] = tool
	(batches[key] as SurfaceTool).append_from(mesh, 0,
		Transform3D(Basis.from_euler(angles), at))


func block(size: Vector3, at: Vector3, key: String, angles := Vector3.ZERO,
		rounded: bool = false) -> void:
	serial += 1
	var mesh: Mesh
	if rounded:
		mesh = KitShapes.block(size, minf(0.045,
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
	var xf := Transform3D(Basis(), (a + b) / 2.0).looking_at(b, Vector3.UP)
	# Les montants verticaux utilisent block ; ici les diagonales du treillis.
	if not batches.has(key):
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		batches[key] = tool
	(batches[key] as SurfaceTool).append_from(box, 0, xf)


func cylinder(radius: float, height: float, at: Vector3, key: String,
		angles := Vector3.ZERO) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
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
