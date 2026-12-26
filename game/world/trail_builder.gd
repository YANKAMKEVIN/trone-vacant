class_name TrailBuilder
extends RefCounted
## Construit un lieu tracé ([TrailLayout], [TrailField]) : le terrain peint (talus, ravins,
## montées) avec sa collision, le chemin de chaque voie peint par-dessus, et les bords invisibles
## qui suivent le praticable. Méthode : `docs/tech/traces.md`.

## Le chemin peint flotte au-dessus du terrain, sans scintiller [D].
const RIBBON_LIFT: float = 0.08
## Une branche se pose un peu plus haut que la voie qu'elle croise [D].
const BRANCH_LIFT: float = 0.02
## Hauteur des bords invisibles au-dessus du sol [D].
const BORDER_HEIGHT: float = 6.0
## Le bord du chemin ondule de ±12 % de sa largeur [D] : il ne paraît pas tiré à la règle.
const EDGE_WOBBLE: float = 0.12
const TERRAIN_SHADER: Shader = preload("res://game/world/trail_terrain.gdshader")
## Terrain où le passage a usé l'herbe (`trace.usure`) : la terre battue se fond dans la prairie.
const WORN_SHADER: Shader = preload("res://game/world/trail_worn.gdshader")
## Un texel de lumière cuite pour 0,2 m, comme les volumes construits (réglage du projet).
const LIGHTMAP_TEXEL: float = 0.2


## Ajoute sous [param root] « Sol » (terrain et collision), « Voies » et « Bornes ».
static func build(layout: RoomLayout, root: Node3D, floor_material: Material,
		surfaces: Dictionary) -> void:
	var field := layout.field()
	var worn: Dictionary = layout.trail.data.get("usure", {})
	var ground := worn_material(worn, surfaces) if not worn.is_empty() \
		else terrain_material(surfaces, floor_material)
	if layout.trail.data.has("arete"):
		ground = RidgeGround.material(layout.trail.data.arete, surfaces)
	root.add_child(terrain(field, ground, worn, int((layout.trail.data.get("arete", {}) as Dictionary).get("finesse", 1))))
	var paths := Node3D.new()
	paths.name = "Voies"
	root.add_child(paths)
	var palette: Dictionary = layout.data.get("palette", {})
	var lift := RIBBON_LIFT
	# Sol usé : les chemins sont peints dans le terrain, sans ruban posé dessus.
	for v in layout.trail.voies if worn.is_empty() else ([] as Array[Dictionary]):
		var material := SurfaceMaterial.build(surfaces.get(v.surface, {}),
			str(palette.get("floor", "5a5048")))
		var band := ribbon(v, material, lift, field)
		if layout.trail.data.has("bords_fondus") and not bool(v.suspendu):
			SoftPath.soften(band, v, SoftPath.material(surfaces.get(v.surface, {})),
				float(layout.trail.data.bords_fondus), field, lift)
		paths.add_child(band)
		lift += BRANCH_LIFT
	if layout.trail.bornes:
		root.add_child(borders(field))


## Herbe sur le plat, roche (`surfaces.roche`) sur les pentes ; le sol du lieu seul sans roche.
static func terrain_material(surfaces: Dictionary, floor_material: Material) -> Material:
	var flat := floor_material as StandardMaterial3D
	var rock: Dictionary = surfaces.get("roche", {})
	var rock_path := str(rock.get("albedo", ""))
	if flat == null or flat.albedo_texture == null or not ResourceLoader.exists(rock_path):
		return floor_material
	var material := ShaderMaterial.new()
	material.shader = TERRAIN_SHADER
	material.set_shader_parameter("flat_texture", flat.albedo_texture)
	material.set_shader_parameter("steep_texture", load(rock_path))
	material.set_shader_parameter("flat_tint", flat.albedo_color)
	material.set_shader_parameter("steep_tint", Color(str(rock.get("tint", "ffffff"))))
	material.set_shader_parameter("flat_scale", flat.uv1_scale.x)
	material.set_shader_parameter("steep_scale", 1.0 / maxf(float(rock.get("tile_m", 3.0)), 0.01))
	return material


## Matériau d'un sol usé : prairie, terre battue et roche (clés de « surfaces ») mêlées par pixel.
static func worn_material(worn: Dictionary, surfaces: Dictionary) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = WORN_SHADER
	for pair: Array in [["prairie", "herbe"], ["battue", "terre"], ["pente", "roche"]]:
		var spec: Dictionary = surfaces.get(str(worn.get(pair[1], pair[1])), {})
		var path := str(spec.get("albedo", ""))
		if ResourceLoader.exists(path):
			material.set_shader_parameter(pair[0] + "_texture", load(path))
		material.set_shader_parameter(pair[0] + "_tint", Color(str(spec.get("tint", "ffffff"))))
		material.set_shader_parameter(pair[0] + "_scale", 1.0 / maxf(float(spec.get("tile_m", 3.0)), 0.01))
	# `sourde` : de nuit, l'herbe peinte perd sa couleur vive (0 : telle que peinte).
	material.set_shader_parameter("prairie_sourde", float(worn.get("sourde", 0.0)))
	return material


## Part de terre battue (0 à 1) à la distance [param d] du praticable : pleine dedans, elle
## s'efface sur `debord` mètres, d'un bord irrégulier ; `retrait` : l'herbe mange le bord du passage.
static func wear_at(d: float, at: Vector2, worn: Dictionary, noise: FastNoiseLite) -> float:
	var reach := maxf(float(worn.get("debord", 1.6)), 0.1)
	var ragged := d + float(worn.get("retrait", 0.0)) + noise.get_noise_2dv(at) * float(worn.get("bruit", 1.4))
	return 1.0 - smoothstep(-reach * 0.5, reach, ragged)


## Distance de [param at] au passage prolongé hors du lieu (`usure.au_dela` : `de`, `a` [x, z],
## `demi_largeur`) : la terre continue sous les yeux, pas sous les pieds ; infinie sans ce champ.
static func beyond(at: Vector2, worn: Dictionary) -> float:
	if not worn.has("au_dela"):
		return INF
	var from := Vector2(worn.au_dela.de[0], worn.au_dela.de[1])
	var to := Vector2(worn.au_dela.a[0], worn.au_dela.a[1])
	return at.distance_to(Geometry2D.get_closest_point_to_segment(at, from, to)) \
		- float(worn.au_dela.demi_largeur)


## Terrain : un maillage de la grille, et sa collision en carte de hauteurs. [param worn] : la
## part de terre battue va dans le rouge des sommets. [param fine] : points visibles par mètre (`arete.finesse`), pour
## une lèvre de falaise courbe ; la collision garde la grille.
static func terrain(field: TrailField, material: Material, worn: Dictionary = {}, fine: int = 1) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = "Sol"
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var noise := FastNoiseLite.new()
	noise.seed = 23
	noise.frequency = 0.16
	for row in field.rows:
		for column in field.columns:
			var at := field.point(column, row)
			if not worn.is_empty():
				var d := minf(field.f[field.index(column, row)], beyond(at, worn))
				tool.set_color(Color(wear_at(d, at, worn, noise), 0, 0))
			# UV2 : le terrain vu du ciel, pour la lumière cuite ([BakedLight]).
			tool.set_uv2(Vector2(float(column) / float(field.columns - 1),
				float(row) / float(field.rows - 1)))
			tool.add_vertex(Vector3(at.x, field.ground[field.index(column, row)], at.y))
	for row in field.rows - 1:
		for column in field.columns - 1:
			var a := field.index(column, row)
			var b := field.index(column + 1, row)
			var c := field.index(column + 1, row + 1)
			var d := field.index(column, row + 1)
			for k in [a, b, d, b, c, d]:
				tool.add_index(k)
	tool.generate_normals()
	var mesh := MeshInstance3D.new()
	mesh.name = "Terrain"
	mesh.mesh = tool.commit() if fine < 2 else RidgeGround.fine_mesh(field, fine)
	var corner := field.point(field.columns - 1, field.rows - 1) - field.point(0, 0)
	(mesh.mesh as ArrayMesh).lightmap_size_hint = lightmap_size(corner)
	mesh.material_override = material
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(mesh)
	var shape := HeightMapShape3D.new()
	shape.map_width = field.columns
	shape.map_depth = field.rows
	shape.map_data = field.height
	var collider := CollisionShape3D.new()
	collider.name = "Collision"
	collider.shape = shape
	body.add_child(collider)
	return body


## Taille de carte de lumière d'un maillage tracé vu du ciel ([param extent] en mètres) : la
## densité des volumes construits (un texel pour 0,2 m, multiplié par `densite` à la cuisson).
static func lightmap_size(extent: Vector2) -> Vector2i:
	return Vector2i(clampi(ceili(absf(extent.x) / LIGHTMAP_TEXEL), 8, 1024),
		clampi(ceili(absf(extent.y) / LIGHTMAP_TEXEL), 8, 1024))


## Chemin peint d'une voie : une bande qui suit sa courbe, posée sur le terrain (là où une
## clairière impose son palier, le chemin la suit) ; un pont garde sa propre hauteur.
static func ribbon(v: Dictionary, material: Material, lift: float, field: TrailField) -> MeshInstance3D:
	var samples: PackedVector3Array = v.samples
	var lengths: PackedFloat32Array = v.lengths
	var half: float = float(v.largeur) / 2.0
	var noise := FastNoiseLite.new()
	noise.seed = hash(v.id)
	noise.frequency = 0.35
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_normal(Vector3.UP)
	var points: Array[Vector3] = []
	for i in samples.size():
		var ahead := samples[mini(i + 1, samples.size() - 1)] - samples[maxi(i - 1, 0)]
		var side := Vector3(-ahead.z, 0.0, ahead.x).normalized()
		var s := lengths[i]
		var left := half * (1.0 + EDGE_WOBBLE * noise.get_noise_1d(s))
		var right := half * (1.0 + EDGE_WOBBLE * noise.get_noise_1d(s + 100.0))
		for edge in [samples[i] + side * left, samples[i] - side * right]:
			var at := edge as Vector3
			if not bool(v.suspendu):
				at.y = field.sample(field.ground, Vector2(at.x, at.z))
			points.append(at + Vector3(0.0, lift, 0.0))
	# UV2 : la voie vue du ciel dans son cadre, pour la lumière cuite ([BakedLight]).
	var frame := AABB(points[0], Vector3.ZERO)
	for at in points:
		frame = frame.expand(at)
	var extent := Vector2(maxf(frame.size.x, 0.01), maxf(frame.size.z, 0.01))
	for at in points:
		tool.set_uv2(Vector2((at.x - frame.position.x) / extent.x, (at.z - frame.position.z) / extent.y))
		tool.add_vertex(at)
	for i in samples.size() - 1:
		var k := i * 2
		for n in [k, k + 1, k + 2, k + 1, k + 3, k + 2]:
			tool.add_index(n)
	var mesh := MeshInstance3D.new()
	mesh.name = "Voie_" + str(v.id)
	mesh.mesh = tool.commit()
	(mesh.mesh as ArrayMesh).lightmap_size_hint = lightmap_size(extent)
	mesh.material_override = material
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mesh


## Bords invisibles : un mur vertical sur chaque segment du contour du praticable.
static func borders(field: TrailField) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = "Bornes"
	var segments := field.contour()
	var faces := PackedVector3Array()
	for i in range(0, segments.size(), 2):
		var a := segments[i]
		var b := segments[i + 1]
		var low := minf(field.sample(field.height, a), field.sample(field.height, b)) - 1.0
		var high := low + 1.0 + BORDER_HEIGHT
		var a0 := Vector3(a.x, low, a.y)
		var b0 := Vector3(b.x, low, b.y)
		var a1 := Vector3(a.x, high, a.y)
		var b1 := Vector3(b.x, high, b.y)
		faces.append_array([a0, b0, a1, b0, b1, a1])
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(faces)
	var collider := CollisionShape3D.new()
	collider.name = "Collision"
	collider.shape = shape
	body.add_child(collider)
	return body


## Pose au sol tout ce qui a été bâti à plat sous [param root] (objets, bâtisses, zones peintes) :
## leur hauteur dans les données devient une hauteur au-dessus du terrain.
static func settle(layout: RoomLayout, root: Node3D) -> void:
	for group in ["Objets", "Batisses", "Zones"]:
		var holder := root.get_node_or_null(group)
		if holder == null:
			continue
		for child in holder.get_children():
			var node := child as Node3D
			if node != null and not node.has_meta("absolu"):
				node.position.y += layout.ground_y(node.position.x, node.position.z)
