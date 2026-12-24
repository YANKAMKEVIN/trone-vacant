class_name LakeVisionKey
extends RefCounted
## Une moitié de clé originale en volume : anneau fendu, tige dentée, tranche et gravure.
## Son attache suit le cou réel du rig ; taille finale voisine de huit centimètres.


static func create(figure: CharacterModel) -> Node3D:
	var root := Node3D.new()
	root.name = "MoitieCle"
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color("d5b875")
	gold.metallic = 0.55
	gold.roughness = 0.27
	gold.cull_mode = BaseMaterial3D.CULL_DISABLED
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(gold)
	_bow(surface)
	_shaft(surface)
	var mesh := MeshInstance3D.new()
	mesh.mesh = surface.commit()
	root.add_child(mesh)
	# Une rainure longitudinale et une bague de jonction rompent les grands aplats.
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color("74582d")
	dark.metallic = 0.3
	dark.roughness = 0.5
	var groove := MeshInstance3D.new()
	var mark := BoxMesh.new()
	mark.size = Vector3(0.0015, 0.031, 0.0007)
	groove.mesh = mark
	groove.material_override = dark
	groove.position = Vector3(-0.008, -0.014, -0.0048)
	root.add_child(groove)
	var collar := MeshInstance3D.new()
	var ridge := BoxMesh.new()
	ridge.size = Vector3(0.016, 0.003, 0.011)
	collar.mesh = ridge
	collar.material_override = gold
	collar.position = Vector3(-0.006, 0.006, 0)
	root.add_child(collar)
	_cord(root)
	var neck := DialoguePose.bone_of(figure.skeleton, "Neck")
	var holder := BoneAttachment3D.new()
	holder.bone_idx = neck
	figure.skeleton.add_child(holder)
	holder.add_child(root)
	var frame := CharacterOutfit._relative(figure.skeleton, figure) * figure.skeleton.get_bone_global_rest(neck)
	var chest := frame.origin + Vector3(0, -0.07, -0.23)
	root.transform = frame.affine_inverse() * Transform3D(Basis().scaled(Vector3.ONE * 0.8), chest)
	return root


static func _bow(surface: SurfaceTool) -> void:
	# Un demi-tore ouvert du côté brisé ; vrai volume, même sous la lumière rasante.
	for i in 20:
		for j in 8:
			for uv: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1),
					Vector2i(0, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var angle := PI * 0.5 + PI * float(i + uv.x) / 20.0
				var tube := TAU * float(j + uv.y) / 8.0
				var normal := Vector3(cos(angle) * cos(tube), sin(angle) * cos(tube), sin(tube))
				surface.set_normal(normal)
				surface.add_vertex(Vector3(cos(angle) * 0.022, 0.026 + sin(angle) * 0.022, 0) + normal * 0.004)


static func _shaft(surface: SurfaceTool) -> void:
	var points := PackedVector2Array([Vector2(-0.012, 0.010), Vector2(0.001, 0.010),
		Vector2(-0.003, -0.004), Vector2(0.002, -0.015), Vector2(-0.003, -0.026),
		Vector2(0.001, -0.047), Vector2(-0.013, -0.047), Vector2(-0.013, -0.033),
		Vector2(-0.024, -0.033), Vector2(-0.024, -0.024), Vector2(-0.013, -0.024)])
	var indices := Geometry2D.triangulate_polygon(points)
	for depth: float in [-0.0045, 0.0045]:
		for i in indices:
			surface.set_normal(Vector3(0, 0, signf(depth)))
			surface.add_vertex(Vector3(points[i].x, points[i].y, depth))
	for i in points.size():
		var a := Vector3(points[i].x, points[i].y, -0.0045)
		var b := Vector3(points[(i + 1) % points.size()].x, points[(i + 1) % points.size()].y, -0.0045)
		var thick := Vector3(0, 0, 0.009)
		for vertex: Vector3 in [a, b, b + thick, a, b + thick, a + thick]:
			surface.set_normal((b - a).cross(thick).normalized())
			surface.add_vertex(vertex)


static func _cord(root: Node3D) -> void:
	var cord := StandardMaterial3D.new()
	cord.albedo_color = Color("503e28")
	cord.roughness = 0.9
	for side: float in [-1.0, 1.0]:
		var from := Vector3(side * 0.055, 0.09, 0.02)
		var to := Vector3(-0.006, 0.048, 0)
		var thread := CylinderMesh.new()
		thread.top_radius = 0.0015
		thread.bottom_radius = 0.0015
		thread.height = from.distance_to(to)
		thread.radial_segments = 5
		var strand := MeshInstance3D.new()
		strand.mesh = thread
		strand.material_override = cord
		strand.position = (from + to) * 0.5
		strand.quaternion = Quaternion(Vector3.UP, (to - from).normalized())
		root.add_child(strand)
