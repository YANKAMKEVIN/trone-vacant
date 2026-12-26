class_name SoftPath
extends RefCounted
## Chemin peint aux bords fondus (`trace.bords_fondus`, en mètres) : la bande de [method TrailBuilder.ribbon],
## plus une lisière de chaque côté et à ses bouts libres, où la voie s'efface dans le terrain au lieu de finir
## en dalle. Même place, même cadre de lumière cuite ; un pont garde sa bande nette.

const SHADER: Shader = preload("res://game/world/soft_path.gdshader")


static func material(surface: Dictionary) -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = SHADER
	paint.set_shader_parameter("image", load(str(surface.albedo)))
	paint.set_shader_parameter("teinte", Color(str(surface.get("tint", "ffffff"))) * float(surface.get("clarte", 1.0)))
	paint.set_shader_parameter("echelle", 1.0 / maxf(float(surface.get("tile_m", 2.0)), 0.01))
	paint.set_shader_parameter("rugosite", float(surface.get("roughness", 0.95)))
	# Avant les brumes et les halos : le chemin n'est jamais dessiné par-dessus une nappe.
	paint.render_priority = -10
	return paint


## Élargit la bande [param hard] de la voie [param v] : quatre points par pas au lieu de deux.
static func soften(hard: MeshInstance3D, v: Dictionary, paint: ShaderMaterial, fade: float,
		field: TrailField, lift: float) -> void:
	var arrays := (hard.mesh as ArrayMesh).surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var frames: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV2]
	var lengths: PackedFloat32Array = v.lengths
	var total := lengths[lengths.size() - 1]
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_normal(Vector3.UP)
	var steps := points.size() / 2
	for i in steps:
		var left := points[i * 2]
		var right := points[i * 2 + 1]
		var side := (left - right).normalized()
		var ends := smoothstep(0.0, fade * 2.0, minf(lengths[i], total - lengths[i]))
		for edge: Array in [[left + side * fade, 0.0, i * 2], [left - side * fade * 0.4, 1.0, i * 2],
				[right + side * fade * 0.4, 1.0, i * 2 + 1], [right - side * fade, 0.0, i * 2 + 1]]:
			var at: Vector3 = edge[0]
			at.y = field.sample(field.ground, Vector2(at.x, at.z)) + lift
			tool.set_color(Color(1, 1, 1, float(edge[1]) * ends))
			tool.set_uv2(frames[int(edge[2])])
			tool.add_vertex(at)
	for i in steps - 1:
		for lane in 3:
			var k := i * 4 + lane
			for n: int in [k, k + 1, k + 4, k + 1, k + 5, k + 4]:
				tool.add_index(n)
	var mesh := tool.commit()
	mesh.lightmap_size_hint = (hard.mesh as ArrayMesh).lightmap_size_hint
	hard.mesh = mesh
	hard.material_override = paint
