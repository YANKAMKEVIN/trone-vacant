class_name RidgeGround
extends RefCounted
## Sol d'une arête au-dessus des nuages (section `trace.arete` d'un lieu tracé) : herbe projetée selon
## la pente (jamais étirée), roche fracturée à deux échelles, et brume qui monte des nuages le long
## des parois. Sans cette section, le terrain garde [method TrailBuilder.terrain_material].
##
## `arete` : {pente [début, fin] (1 − normale.y où la roche prend le dessus), relief (0 à 1),
## brume [bas, haut] (m, hauteurs du lieu où la paroi est noyée puis dégagée), incline (vrai : l'herbe
## est lue aussi sur deux plans à 45°, un talus moyen ne l'allonge plus)}.

const SHADER: Shader = preload("res://game/world/ridge_ground.gdshader")


static func material(spec: Dictionary, surfaces: Dictionary) -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = SHADER
	for pair: Array in [["herbe", "floor"], ["roche", "roche"]]:
		var surface: Dictionary = surfaces.get(pair[1], {})
		var path := str(surface.get("albedo", ""))
		if ResourceLoader.exists(path):
			paint.set_shader_parameter(pair[0] + "_image", load(path))
		paint.set_shader_parameter(pair[0] + "_teinte", Color(str(surface.get("tint", "ffffff"))))
		paint.set_shader_parameter(pair[0] + "_echelle", 1.0 / maxf(float(surface.get("tile_m", 3.0)), 0.01))
	var normal := str((surfaces.get("roche", {}) as Dictionary).get("albedo", "")).get_basename() + SurfaceMaterial.RELIEF_NORMAL
	if ResourceLoader.exists(normal):
		paint.set_shader_parameter("roche_relief", load(normal))
	paint.set_shader_parameter("relief", float(spec.get("relief", 0.8)))
	paint.set_shader_parameter("incline", bool(spec.get("incline", false)))
	var steep: Array = spec.get("pente", [0.22, 0.4])
	paint.set_shader_parameter("pente", Vector2(steep[0], steep[1]))
	var mist: Array = spec.get("brume", [-100.0, -99.0])
	paint.set_shader_parameter("brume_y", Vector2(mist[0], mist[1]))
	return paint


## Donne au sol du lieu bâti sous [param place] la brume du moment ([param haze]) ; rend sa matière,
## que le bord naturel partage ([FarEdge]) ; null si le lieu n'a pas de section `arete`.
static func join_haze(layout: RoomLayout, place: Node, haze: Color) -> ShaderMaterial:
	if layout.trail == null or not layout.trail.data.has("arete"):
		return null
	var ground := place.get_node_or_null("Salle/Sol/Terrain") as MeshInstance3D
	var paint: ShaderMaterial = ground.material_override if ground != null \
		else material(layout.trail.data.arete, layout.data.get("surfaces", {}))
	paint.set_shader_parameter("brume", haze)
	return paint


## Terrain visible à [param fine] points par mètre : courbe entre les points de la grille hors du praticable
## (une silhouette sans dents), exactement la grille sur la voie, où l'on marche.
static func fine_mesh(field: TrailField, fine: int) -> ArrayMesh:
	var columns := (field.columns - 1) * fine + 1
	var rows := (field.rows - 1) * fine + 1
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in rows:
		for column in columns:
			var at := field.origin + Vector2(column, row) * TrailField.CELL / fine
			var flat := field.sample(field.ground, at)
			var curved := _curved(field, column, row, fine)
			tool.set_uv2(Vector2(float(column) / (columns - 1), float(row) / (rows - 1)))
			tool.add_vertex(Vector3(at.x, lerpf(flat, curved, smoothstep(0.0, 1.0, field.sample(field.f, at))), at.y))
	for row in rows - 1:
		for column in columns - 1:
			var a := row * columns + column
			for k: int in [a, a + 1, a + columns, a + 1, a + columns + 1, a + columns]:
				tool.add_index(k)
	tool.generate_normals()
	return tool.commit()


## Hauteur cubique (Catmull-Rom) au point fin ([param column], [param row]).
static func _curved(field: TrailField, column: int, row: int, fine: int) -> float:
	var c := column / fine
	var r := row / fine
	var lines := PackedFloat32Array()
	for j in range(-1, 3):
		var y := clampi(r + j, 0, field.rows - 1)
		var line := PackedFloat32Array()
		for i in range(-1, 3):
			line.append(field.ground[field.index(clampi(c + i, 0, field.columns - 1), y)])
		lines.append(cubic_interpolate(line[1], line[2], line[0], line[3], float(column % fine) / fine))
	return cubic_interpolate(lines[1], lines[2], lines[0], lines[3], float(row % fine) / fine)
