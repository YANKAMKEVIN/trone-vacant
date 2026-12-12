class_name FaunaMeshes
extends RefCounted
## Volumes provisoires des petites bêtes (lot F1, en attendant les modèles du lot F2) : oiseau,
## papillon, libellule, luciole, poisson. Tous à l'échelle 1 (envergure ou longueur d'un mètre),
## regard vers −z ; la taille vient de la base de chaque instance du MultiMesh.

const WINGS_SHADER: Shader = preload("res://game/world/fauna/fauna_wings.gdshader")
const FISH_SHADER: Shader = preload("res://game/world/fauna/fauna_fish.gdshader")
const GLOW_SHADER: Shader = preload("res://game/world/fauna/fauna_glow.gdshader")

static var _cache: Dictionary = {}


## Maillage de la forme [param shape] (oiseau, papillon, libellule, luciole, poisson).
static func mesh(shape: String) -> ArrayMesh:
	if _cache.has(shape):
		return _cache[shape]
	var tris: PackedVector3Array
	match shape:
		"papillon":
			tris = _butterfly()
		"libellule":
			tris = _dragonfly()
		"luciole":
			return _cached(shape, _quad())
		"poisson":
			tris = _fish()
		_:
			tris = _bird()
	return _cached(shape, _build(tris))


## Matériau de la forme [param shape] (battement plus vif pour les insectes).
static func material(shape: String) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	match shape:
		"luciole":
			mat.shader = GLOW_SHADER
		"poisson":
			mat.shader = FISH_SHADER
			# Après les autres transparences (nappes de brume au ras de l'eau).
			mat.render_priority = 1
		"papillon":
			mat.shader = WINGS_SHADER
			mat.set_shader_parameter("flap_rate", 11.0)
			mat.set_shader_parameter("flap_amount", 1.4)
		"libellule":
			mat.shader = WINGS_SHADER
			mat.set_shader_parameter("flap_rate", 38.0)
			mat.set_shader_parameter("flap_amount", 0.35)
		_:
			mat.shader = WINGS_SHADER
	return mat


## MultiMesh de [param count] instances de [param shape], avec couleur et données propres.
static func multimesh(shape: String, count: int) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = mesh(shape)
	mm.instance_count = count
	return mm


## Nœud prêt à poser : le MultiMesh, son matériau, sans ombre (sauf [param shadows]).
static func instance(shape: String, count: int, shadows: bool = false) -> MultiMeshInstance3D:
	var node := MultiMeshInstance3D.new()
	node.multimesh = multimesh(shape, count)
	node.material_override = material(shape)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows \
		else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Les petits corps bougent dans tout le lieu : une boîte large évite qu'ils disparaissent.
	node.custom_aabb = AABB(Vector3(-80, -10, -80), Vector3(160, 60, 160))
	return node


static func _cached(shape: String, m: ArrayMesh) -> ArrayMesh:
	_cache[shape] = m
	return m


static func _build(tris: PackedVector3Array) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v in tris:
		st.add_vertex(v)
	st.generate_normals()
	return st.commit()


## Oiseau : corps en losange, deux ailes, une queue en éventail (envergure 1).
static func _bird() -> PackedVector3Array:
	var nose := Vector3(0, 0, -0.22)
	var tail := Vector3(0, 0, 0.2)
	var back := Vector3(0, 0.05, 0)
	var belly := Vector3(0, -0.05, 0)
	var l := Vector3(-0.05, 0, 0)
	var r := Vector3(0.05, 0, 0)
	return PackedVector3Array([
		nose, l, back, nose, back, r, nose, belly, l, nose, r, belly,
		tail, back, l, tail, r, back, tail, l, belly, tail, belly, r,
		Vector3(-0.04, 0, -0.06), Vector3(-0.5, 0, 0.02), Vector3(-0.04, 0, 0.06),
		Vector3(0.04, 0, -0.06), Vector3(0.04, 0, 0.06), Vector3(0.5, 0, 0.02),
		tail, Vector3(-0.08, 0, 0.36), Vector3(0.08, 0, 0.36),
	])


## Papillon : quatre ailes arrondies en deux triangles chacune (envergure 1).
static func _butterfly() -> PackedVector3Array:
	var out := PackedVector3Array()
	for s in [-1.0, 1.0]:
		out.append_array([Vector3(0, 0, -0.05), Vector3(0.45 * s, 0, -0.32), Vector3(0.5 * s, 0, 0.0),
			Vector3(0, 0, 0.02), Vector3(0.38 * s, 0, 0.06), Vector3(0.22 * s, 0, 0.3)])
	out.append_array([Vector3(0, 0.02, -0.12), Vector3(-0.02, 0, 0.14), Vector3(0.02, 0, 0.14)])
	return out


## Libellule : corps long et quatre ailes fines (envergure 1).
static func _dragonfly() -> PackedVector3Array:
	var out := PackedVector3Array([Vector3(0, 0.02, -0.3), Vector3(-0.02, 0, 0.45), Vector3(0.02, 0, 0.45)])
	for s in [-1.0, 1.0]:
		for z in [-0.12, 0.0]:
			out.append_array([Vector3(0.02 * s, 0, z - 0.03), Vector3(0.5 * s, 0, z + 0.01),
				Vector3(0.02 * s, 0, z + 0.04)])
	return out


## Poisson : corps fuselé et queue fourchue, à plat (longueur 1, tête vers −z).
static func _fish() -> PackedVector3Array:
	var head := Vector3(0, 0, -0.5)
	var neck := Vector3(0, 0, 0.25)
	return PackedVector3Array([
		head, Vector3(-0.12, 0, -0.1), neck, head, neck, Vector3(0.12, 0, -0.1),
		neck, Vector3(-0.18, 0, 0.5), Vector3(0, 0, 0.36), neck, Vector3(0, 0, 0.36), Vector3(0.18, 0, 0.5),
	])


## Luciole : un carré face à la caméra (le shader dessine le point lumineux).
static func _quad() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var corners := [Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(0.5, 0.5), Vector2(-0.5, 0.5)]
	for i in [0, 1, 2, 0, 2, 3]:
		var c: Vector2 = corners[i]
		st.set_uv(c + Vector2(0.5, 0.5))
		st.add_vertex(Vector3(c.x, c.y, 0.0))
	return st.commit()
