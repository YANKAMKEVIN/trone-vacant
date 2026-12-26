class_name RegionScatter
extends RefCounted
## Semis d'une région (`semis_region` du lieu, écrits par tools/region/) : éboulis, termitières, buissons, bois
## mort. Un maillage de [KitWind] répété, un appel de dessin par case de [constant CELL] mètres.
##
## Champs : `piece`, `portee` (m), `points` [[x, z, tour (°), taille], …] ; `loin` : au-delà, la version lointaine jusqu'à cette
## distance ; `ombre` : la pièce projette une ombre de près ; `case` : côté des cases (m) ;
## `niveau` : hauteur imposée (ce qui flotte sur l'eau). Une pièce dont la forme a une `ramure` la déclare à [CameraCanopy].

const CELL: float = 60.0


static func build(specs: Array, map: RegionMap, root: Node3D) -> Node3D:
	var holder := Node3D.new()
	holder.name = "Semis"
	root.add_child(holder)
	for spec: Dictionary in specs:
		var mesh := piece_mesh(str(spec.piece))
		var far := far_mesh(str(spec.piece)) if spec.has("loin") else null
		var side := float(spec.get("case", CELL))
		_canopies(spec, map, holder)
		var cells := {}
		for p: Array in spec.points:
			var key := Vector2i((Vector2(p[0], p[1]) / side).floor())
			if not cells.has(key):
				cells[key] = []
			(cells[key] as Array).append(p)
		for key: Vector2i in cells:
			var middle := (Vector2(key) + Vector2.ONE * 0.5) * side
			var title := "%s_%d_%d" % [spec.piece, key.x, key.y]
			var share := 1.0 if far == null or Graphics.model_detail() == ModelVariants.HIGH else KitWind.FAR_SHARE_LIGHT
			var reach := float(spec.portee) * share + side * 0.5
			var near := _cell(mesh, cells[key], middle, map, title, spec.get("niveau"))
			near.visibility_range_end = reach
			if not bool(spec.get("ombre", true)):
				near.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			holder.add_child(near)
			if far != null:
				var away := _cell(far, cells[key], middle, map, title + "_loin", spec.get("niveau"))
				away.visibility_range_begin = reach
				away.visibility_range_end = float(spec.loin)
				away.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				holder.add_child(away)
	return holder


## Un arbre semé n'a pas de corps : sa ramure est déclarée à part, pour que la caméra ne s'y loge pas.
static func _canopies(spec: Dictionary, map: RegionMap, holder: Node3D) -> void:
	var canopy := CameraCanopy.of_piece(str(spec.piece))
	if canopy.is_empty():
		return
	for p: Array in spec.points:
		var foot := Node3D.new()
		var at := Vector2(p[0], p[1])
		foot.position = Vector3(at.x, map.height_at(at) if not spec.has("niveau") else float(spec.niveau), at.y)
		holder.add_child(foot)
		CameraCanopy.attach(foot, canopy, float(p[3]))


## Le maillage unique d'une pièce immobile, à la finesse du niveau.
static func piece_mesh(piece: String) -> Mesh:
	return _only_mesh(KitWind.model_path(piece))


static func far_mesh(piece: String) -> Mesh:
	return _only_mesh(KitWind.file(piece, "_loin"))


static func _only_mesh(path: String) -> Mesh:
	var scene := (load(path) as PackedScene).instantiate()
	var found := scene.find_children("*", "MeshInstance3D", true, false)
	var mesh := (found[0] as MeshInstance3D).mesh
	scene.free()
	return mesh


static func _cell(mesh: Mesh, points: Array, middle: Vector2, map: RegionMap,
		title: String, level: Variant = null) -> MultiMeshInstance3D:
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = points.size()
	for i in points.size():
		var p: Array = points[i]
		var at := Vector2(p[0], p[1])
		var basis := Basis(Vector3.UP, deg_to_rad(float(p[2]))).scaled(Vector3.ONE * float(p[3]))
		multi.set_instance_transform(i, Transform3D(basis, Vector3(at.x - middle.x, map.height_at(at) if level == null else float(level), at.y - middle.y)))
	var node := MultiMeshInstance3D.new()
	node.name = title
	node.multimesh = multi
	node.position = Vector3(middle.x, 0, middle.y)
	node.material_override = KitWind.material()
	return node
