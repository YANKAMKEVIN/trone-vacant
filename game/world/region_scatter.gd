class_name RegionScatter
extends RefCounted
## Semis d'une région (`semis_region` du lieu, écrits par tools/region/) : éboulis, termitières, buissons, bois
## mort. Un maillage de [KitWind] répété, un appel de dessin par case de [constant CELL] mètres.
##
## Champs : `piece`, `portee` (m), `points` [[x, z, tour (°), taille], …].

const CELL: float = 60.0


static func build(specs: Array, map: RegionMap, root: Node3D) -> Node3D:
	var holder := Node3D.new()
	holder.name = "Semis"
	root.add_child(holder)
	for spec: Dictionary in specs:
		var mesh := piece_mesh(str(spec.piece))
		var cells := {}
		for p: Array in spec.points:
			var key := Vector2i((Vector2(p[0], p[1]) / CELL).floor())
			if not cells.has(key):
				cells[key] = []
			(cells[key] as Array).append(p)
		for key: Vector2i in cells:
			holder.add_child(_cell(mesh, cells[key], (Vector2(key) + Vector2.ONE * 0.5) * CELL, map,
				float(spec.portee), "%s_%d_%d" % [spec.piece, key.x, key.y]))
	return holder


## Le maillage unique d'une pièce immobile, à la finesse du niveau.
static func piece_mesh(piece: String) -> Mesh:
	var scene := (load(KitWind.model_path(piece)) as PackedScene).instantiate()
	var found := scene.find_children("*", "MeshInstance3D", true, false)
	var mesh := (found[0] as MeshInstance3D).mesh
	scene.free()
	return mesh


static func _cell(mesh: Mesh, points: Array, middle: Vector2, map: RegionMap, reach: float,
		title: String) -> MultiMeshInstance3D:
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = points.size()
	for i in points.size():
		var p: Array = points[i]
		var at := Vector2(p[0], p[1])
		var basis := Basis(Vector3.UP, deg_to_rad(float(p[2]))).scaled(Vector3.ONE * float(p[3]))
		multi.set_instance_transform(i, Transform3D(basis, Vector3(at.x - middle.x, map.height_at(at), at.y - middle.y)))
	var node := MultiMeshInstance3D.new()
	node.name = title
	node.multimesh = multi
	node.position = Vector3(middle.x, 0, middle.y)
	node.material_override = KitWind.material()
	node.visibility_range_end = reach + CELL * 0.5
	return node
