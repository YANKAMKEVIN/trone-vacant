extends Node3D
## Pile de sacs du Tribut, géométrie originale regroupée en deux maillages.
## Le pied est à zéro ; aucun traitement par image et aucun objet animé par sac.


func _init() -> void:
	var cloth := SurfaceTool.new()
	cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
	var paint := KitPaint.new()
	for k in 4:
		paint.box(Vector3((k - 1.5) * 0.53, 0.07, 0), Vector3(0.48, 0.14, 1.45), Color("55402b"))
	for level in 4:
		var count := 3 if level < 3 else 2
		for x in count:
			for z in 2:
				var at := Vector3((x - (count - 1) * 0.5) * 0.64,
					0.14 + level * 0.61, (z - 0.5) * 0.58)
				cloth.append_from(_sack(level * 11 + x * 3 + z), 0,
					Transform3D(Basis.IDENTITY, at))
				# Liens et sceau ocre rouge, toujours sur la toile plutôt qu'en suspension.
				paint.pole(at + Vector3(-0.09, 0.65, 0), at + Vector3(0.09, 0.65, 0),
					0.014, Color("80613a"), Color("80613a"))
				var seal := at + Vector3(0, 0.36, 0.226)
				paint.face([seal + Vector3(0, 0.09, 0), seal + Vector3(0.065, 0, 0),
					seal - Vector3(0, 0.09, 0), seal - Vector3(0.065, 0, 0)],
					Color("803b2b"), Vector3.BACK)
	var fabric := StandardMaterial3D.new()
	fabric.albedo_color = Color("c4ac7d")
	fabric.roughness = 0.95
	fabric.albedo_texture = load("res://assets/decor/chapitre1/textures/monts_terre.jpg")
	fabric.uv1_scale = Vector3(2, 2, 1)
	_add("Toile", cloth.commit(), fabric)
	var details := StandardMaterial3D.new()
	details.vertex_color_use_as_albedo = true
	details.roughness = 0.88
	_add("Palettes_liens_sceaux", paint.mesh(), details)


func _sack(seed_value: int) -> ArrayMesh:
	var buf := KitShapes.Buf.new()
	# [rayon relatif, hauteur] : ventre aplati, col pincé, bouche nouée.
	var profile := [Vector2(0.0, 0), Vector2(0.96, 0.1), Vector2(1, 0.36),
		Vector2(0.86, 0.55), Vector2(0.24, 0.65), Vector2(0.0, 0.72)]
	for row in profile.size():
		var p: Vector2 = profile[row]
		for i in 13:
			var angle := TAU * float(i % 12) / 12
			var ripple := 1.0 + 0.035 * sin(angle * 5 + seed_value + row)
			var out := Vector3(cos(angle), 0, sin(angle))
			buf.add(Vector3(out.x * 0.29 * p.x * ripple, p.y, out.z * 0.225 * p.x * ripple),
				out, 1.0, Vector2(float(i) / 12, float(row) / 5))
	KitRound._bands(buf, 0, profile.size() - 1, 13)
	return buf.mesh()


func _add(label: String, mesh: Mesh, material: Material) -> void:
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.material_override = material
	add_child(node)
