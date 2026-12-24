class_name FarPlain
extends RefCounted
## La plaine qui entoure un lieu de savane, à la place de la mer de nuages ([FarScenery]) : un vrai
## relief en grille polaire tiré de [FarLayout] (buttes, tables rocheuses), serré près du lieu et
## large au loin, et des acacias parasols semés dessus. Section `plaine` de
## `data/lointain/<region>.json`. Ni collision ni ombre portée ; trois appels de dessin au plus.

const SHADER: Shader = preload("res://game/world/far_plain.gdshader")
const RINGS: int = 38
const SECTORS: int = 112
## Le resserrement des anneaux près du lieu (1 : réguliers) [D].
const TIGHTEN: float = 2.3
## Pente (1 - normale.y) où la falaise commence et où elle est nue [D].
const CLIFF: Vector2 = Vector2(0.05, 0.25)


## Plaine sous [param scenery] ; null si la région n'en a pas.
static func build(scenery: FarScenery) -> Node3D:
	var spec: Dictionary = scenery.far.region.get("plaine", {})
	if spec.is_empty():
		return null
	var root := Node3D.new()
	root.name = "Plaine"
	scenery.add_child(root)
	# L'heure ne change que les matières : les formes restent ([BuiltMeshes]).
	var shapes: Dictionary = BuiltMeshes.keep("plaine", hash([scenery.far, Graphics.tier]), _shapes.bind(scenery.far, spec))
	for id: String in shapes:
		_add(root, id, shapes[id], _material(scenery, spec, id == "Terres"))
	return root


## Les maillages de la plaine : terres, tables rocheuses, acacias.
static func _shapes(far: Dictionary, spec: Dictionary) -> Dictionary:
	var out := {"Terres": _ground(far, spec)}
	var tables := FarMesa.build(far, spec)
	if tables != null:
		out["Tables"] = tables
	var trees: Dictionary = (spec.get("arbres", {}) as Dictionary).duplicate(true)
	trees["lobes"] = int(trees.get("lobes_par_niveau", {}).get(Graphics.tier, 9))
	if not trees.is_empty():
		out["Acacias"] = FarTrees.mesh(tree_spots(far, trees), trees)
	return out


## Hauteur de la plaine au point [param local], relative au sol du lieu.
static func height(far: Dictionary, local: Vector2) -> float:
	return FarLayout.relief(far.region, FarLayout.to_region(far, local)) - float(far.altitude)


## Pieds (xyz) et tailles (w) des arbres : serrés en bosquets, jamais sur une falaise.
static func tree_spots(far: Dictionary, spec: Dictionary) -> PackedVector4Array:
	var out := PackedVector4Array()
	var rng := RandomNumberGenerator.new()
	rng.seed = int(spec.get("graine", 3))
	var reach: Array = spec.get("rayon", [50.0, 500.0])
	var tall: Array = spec.get("taille", [4.0, 8.0])
	var wanted := int(spec.get("nombre", 100))
	for i in wanted * 6:
		if out.size() >= wanted:
			break
		var away := lerpf(float(reach[0]), float(reach[1]), pow(rng.randf(), 1.6))
		var at := Vector2.UP.rotated(rng.randf() * TAU) * away
		if away < float(far.get("rayon_lieu", 0.0)):
			continue  # dans le lieu lui-même (région continue)
		var size := rng.randf_range(float(tall[0]), float(tall[1]))
		if FarLayout._value_noise(FarLayout.to_region(far, at) / 60.0, 91) < rng.randf_range(-0.6, 0.5):
			continue
		var y := height(far, at)
		if absf(height(far, at + Vector2(6, 0)) - y) + absf(height(far, at + Vector2(0, 6)) - y) > 3.0:
			continue
		out.append(Vector4(at.x, y, at.y, size))
	return out


static func _ground(far: Dictionary, spec: Dictionary) -> ArrayMesh:
	var grid: Array = spec.get("maillage_par_niveau", {}).get(Graphics.tier, [RINGS, SECTORS])
	var rings := maxi(4, int(grid[0]))
	var sectors := maxi(12, int(grid[1]))
	var grass := Color(str(spec.get("herbe", "#b08a4a")))
	var earth := Color(str(spec.get("terre", "#9a5a38")))
	var green := Color(str(spec.get("verdure", "#6b7a3a")))
	var rock := Color(str(spec.get("roche", "#8a4a30")))
	var inner := float(far.rayon_lieu) * 0.8
	var outer := float(spec.get("rayon", 1500.0))
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for r in rings:
		var t := float(r) / float(rings - 1)
		var away := lerpf(inner, outer, pow(t, TIGHTEN))
		for s in sectors:
			var at := Vector2.UP.rotated(TAU * float(s) / float(sectors)) * away
			var y := height(far, at)
			# Normale tirée du relief lui-même : juste même là où la grille est large.
			var h := maxf(away * 0.02, 2.0)
			var normal := Vector3(height(far, at - Vector2(h, 0)) - height(far, at + Vector2(h, 0)), 2.0 * h,
				height(far, at - Vector2(0, h)) - height(far, at + Vector2(0, h))).normalized()
			var where := FarLayout.to_region(far, at)
			var tone := grass.lerp(earth, smoothstep(0.05, 0.55, FarLayout._fbm(where / 38.0, 17)))
			tone = tone.lerp(green, 0.7 * smoothstep(0.1, 0.6, FarLayout._fbm(where / 85.0, 29)))
			var cliff := smoothstep(CLIFF.x, CLIFF.y, 1.0 - normal.y)
			tone = tone.lerp(rock, cliff).srgb_to_linear()
			tool.set_color(Color(tone.r, tone.g, tone.b, cliff))
			tool.set_normal(normal)
			tool.add_vertex(Vector3(at.x, y, at.y))
	for r in rings - 1:
		for s in sectors:
			var a := r * sectors + s
			var b := r * sectors + (s + 1) % sectors
			for k in [a, a + sectors, b + sectors, a, b + sectors, b]:
				tool.add_index(k)
	return tool.commit()


static func _material(scenery: FarScenery, spec: Dictionary, ground: bool) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("haze", scenery.haze)
	var veil: Dictionary = scenery.far.region.get("voile", {})
	var deep: Dictionary = veil.get("fond", {})
	material.set_shader_parameter("haze_far", Color(str(deep[scenery.moment])) if deep.has(scenery.moment)
		else scenery.haze)
	var tones: Dictionary = spec.get("teintes", {})
	material.set_shader_parameter("tone", Color(str(tones.get(scenery.moment, "ffffff"))))
	material.set_shader_parameter("haze_density", maxf(scenery.haze_density, 0.0005))
	material.set_shader_parameter("haze_max", float(veil.get("max", 0.7)))
	var path := str(spec.get("texture", ""))
	if ground and ResourceLoader.exists(path):
		material.set_shader_parameter("detail_texture", load(path))
		material.set_shader_parameter("detail", 1.0)
	material.set_shader_parameter("strata", 1.0 if ground else 0.0)
	return material


static func _add(root: Node3D, id: String, mesh: Mesh, material: Material) -> void:
	var node := MeshInstance3D.new()
	node.name = id
	node.mesh = mesh
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(node)
