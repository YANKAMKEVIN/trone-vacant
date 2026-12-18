class_name EkondoGrounding
extends RefCounted
## Terre de contact, pierres irrégulières et jeunes pousses au pied de l'enceinte.
## Décor sans collision, hors du duel et de l'axe de la porte.


static func build(spec: Dictionary, walls: Dictionary, vegetation: Dictionary,
		surfaces: Dictionary, root: Node3D) -> Node3D:
	var node := Node3D.new()
	node.name = "PiedsMurets"
	root.add_child(node)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(spec.graine)
	var segments := _segments(float(walls.demi_largeur), float(walls.demi_porte))
	var soil := SurfaceMaterial.build(surfaces.floor, "ffffff")
	soil.vertex_color_use_as_albedo = true
	soil.vertex_color_is_srgb = true
	soil.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for segment: Dictionary in segments:
		var a: Vector3 = segment.a
		var b: Vector3 = segment.b
		var count := ceili(a.distance_to(b) / float(spec.pas))
		var points: Array[Vector3] = []
		for i in count + 1:
			var p := a.lerp(b, float(i) / count)
			points.append(p + Vector3.UP * 0.055)
			points.append(p + (segment.n as Vector3) * float(spec.largeur) * rng.randf_range(0.75, 1.2)
				+ Vector3.UP * 0.018)
		for i in count:
			var quad := [points[i * 2], points[i * 2 + 1], points[i * 2 + 3], points[i * 2 + 2]]
			for face: Array in [[0, 1, 2], [0, 2, 3]]:
				var p: Vector3 = quad[face[0]]
				if (quad[face[1]] - p).cross(quad[face[2]] - p).y > 0:
					face.reverse()
				for index: int in face:
					var color := Color(str(spec.couleur_terre))
					color.a = 0.0 if index in [1, 2] else 0.65
					st.set_normal(Vector3.UP)
					st.set_color(color)
					st.set_uv(Vector2(quad[index].x, quad[index].z))
					st.add_vertex(quad[index])
	_mesh(node, "TerreContact", st.commit(), soil)
	var stone := SurfaceMaterial.build(surfaces.pierre_seche, str(spec.couleur_pierre))
	stone.albedo_color = Color(str(spec.couleur_pierre))
	var kit := EkondoMesh.new(node, {"EclatsPierre": stone})
	for i in int(spec.pierres):
		var at := _sample(segments, rng, 0.08, float(spec.largeur) * 0.65)
		kit.put(_stone(rng.randf_range(0.07, 0.2), rng.randf_range(0.035, 0.1)),
			"EclatsPierre", at, Vector3(0, rng.randf() * TAU, 0))
	kit.finish()
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = EkondoVegetation.leaf_mesh()
	multi.instance_count = int(spec.touffes) * 5
	var feet: Array[Vector3] = []
	for i in int(spec.touffes):
		var foot := _sample(segments, rng, 0.08, 0.35)
		feet.append(foot)
		for j in 5:
			var basis := Basis.from_euler(Vector3(-PI / 2 + rng.randf_range(-0.2, 0.2),
				rng.randf() * TAU, rng.randf_range(-0.25, 0.25))).scaled(Vector3.ONE * rng.randf_range(0.24, 0.38))
			multi.set_instance_transform(i * 5 + j, Transform3D(basis,
				foot + Vector3(rng.randf_range(-0.1, 0.1), 0.025, rng.randf_range(-0.1, 0.1))))
			multi.set_instance_color(i * 5 + j, Color(str(vegetation.couleur)))
	var weeds := MultiMeshInstance3D.new()
	weeds.name = "Pousses"
	weeds.multimesh = multi
	weeds.material_override = EkondoVegetation.leaf_material(vegetation)
	weeds.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	weeds.set_meta("pieds", feet)
	node.add_child(weeds)
	for mesh: GeometryInstance3D in node.get_children():
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node


static func _segments(reach: float, door: float) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for side: int in [-1, 1]:
		result.append({"a": Vector3(side * door, 0, -reach + 0.22),
			"b": Vector3(side * reach, 0, -reach + 0.22), "n": Vector3.BACK})
		result.append({"a": Vector3(side * (reach - 0.22), 0, -reach),
			"b": Vector3(side * (reach - 0.22), 0, reach), "n": Vector3(-side, 0, 0)})
	return result


static func _sample(segments: Array[Dictionary], rng: RandomNumberGenerator,
		inner: float, outer: float) -> Vector3:
	var segment: Dictionary = segments[rng.randi_range(0, segments.size() - 1)]
	return (segment.a as Vector3).lerp(segment.b, rng.randf()) + (segment.n as Vector3) * rng.randf_range(inner, outer)


static func _mesh(root: Node3D, label: String, mesh: Mesh, material: Material) -> void:
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.material_override = material
	root.add_child(node)


static func _stone(radius: float, height: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ring := [Vector3(-radius, 0, 0), Vector3(0, 0, -radius * 0.7),
		Vector3(radius * 1.2, 0, 0), Vector3(0, 0, radius)]
	for i in 4:
		for side: int in [-1, 1]:
			var a: Vector3 = ring[i]
			var b: Vector3 = ring[(i + 1) % 4]
			var c := Vector3(radius * 0.1, height if side == 1 else -0.02, 0)
			var normal := (b - a).cross(c - a).normalized()
			if normal.dot((a + b + c) / 3) < 0:
				normal = -normal
			var face: Array = [a, c, b] if (b - a).cross(c - a).dot(normal) > 0 else [a, b, c]
			for p: Vector3 in face:
				st.set_normal(normal)
				st.set_uv(Vector2(p.x, p.z))
				st.add_vertex(p)
	return st.commit()
