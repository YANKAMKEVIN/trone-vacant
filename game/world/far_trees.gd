class_name FarTrees
extends RefCounted
## Acacias parasols du lointain ([FarPlain]) : un tronc qui se divise en trois branches et des
## plateaux de feuillage étagés, au bord dentelé, clairs dessus et sombres dessous. Faits pour être
## vus à plus de quarante mètres ; un seul maillage pour tous.

const BRANCHES: int = 3
const LOBES: int = 9


## Maillage des arbres [param spots] (pied xyz, taille w).
static func mesh(spots: PackedVector4Array, spec: Dictionary) -> ArrayMesh:
	var leaf := Color(str(spec.get("feuillage", "#6b7a3a"))).srgb_to_linear()
	var bark := Color(str(spec.get("tronc", "#4a3426"))).srgb_to_linear()
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 19
	for spot in spots:
		_tree(tool, Vector3(spot.x, spot.y - 0.3, spot.z), spot.w, leaf.lerp(
			Color(leaf.r * 1.5, leaf.g * 1.2, leaf.b), rng.randf() * 0.6), bark, rng, int(spec.get("lobes", LOBES)))
	return tool.commit()


static func _tree(tool: SurfaceTool, foot: Vector3, tall: float, leaf: Color, bark: Color,
		rng: RandomNumberGenerator, lobes: int) -> void:
	var lean := Vector3(rng.randf_range(-0.12, 0.12), 0.0, rng.randf_range(-0.12, 0.12)) * tall
	var fork := foot + lean + Vector3.UP * tall * rng.randf_range(0.32, 0.45)
	_limb(tool, foot, fork, tall * 0.035, bark)
	var turn := rng.randf() * TAU
	for i in BRANCHES:
		var side := Vector3.RIGHT.rotated(Vector3.UP, turn + TAU * (float(i) + rng.randf_range(-0.2, 0.2)) / BRANCHES)
		var tip := fork + side * tall * rng.randf_range(0.22, 0.42) \
			+ Vector3.UP * tall * rng.randf_range(0.32, 0.5)
		_limb(tool, fork, tip, tall * 0.02, bark)
		_crown(tool, tip, tall * rng.randf_range(0.34, 0.5), leaf, rng, lobes)


## Branche : deux lames croisées, effilées vers le bout.
static func _limb(tool: SurfaceTool, from: Vector3, to: Vector3, width: float, color: Color) -> void:
	for side: Vector3 in [Vector3.RIGHT, Vector3.BACK]:
		var normal := side.cross(Vector3.UP)
		for p: Vector3 in [from - side * width, from + side * width, to + side * width * 0.55,
				from - side * width, to + side * width * 0.55, to - side * width * 0.55]:
			tool.set_color(color)
			tool.set_normal(normal)
			tool.add_vertex(p)


## Plateau de feuillage : dessus bombé clair, dessous presque plat et sombre, bord dentelé.
static func _crown(tool: SurfaceTool, at: Vector3, radius: float, leaf: Color,
		rng: RandomNumberGenerator, lobes: int) -> void:
	var rim: Array[Vector3] = []
	var mid: Array[Vector3] = []
	for i in lobes:
		var out := Vector3.RIGHT.rotated(Vector3.UP, TAU * float(i) / lobes)
		var r := radius * rng.randf_range(0.72, 1.12)
		rim.append(at + out * r + Vector3.UP * radius * rng.randf_range(-0.06, 0.05))
		mid.append(at + out * r * 0.62 + Vector3.UP * radius * rng.randf_range(0.14, 0.26))
	var top := at + Vector3.UP * radius * 0.27
	var dark := Color(leaf.r * 0.35, leaf.g * 0.38, leaf.b * 0.4)
	for i in lobes:
		var j := (i + 1) % lobes
		var tone := leaf * rng.randf_range(0.8, 1.15)
		var out := (rim[i] - at).normalized()
		_face(tool, [top, mid[j], mid[i]], tone, (Vector3.UP * 2.0 + out).normalized())
		_face(tool, [mid[i], mid[j], rim[j], mid[i], rim[j], rim[i]], tone * 0.85,
			(Vector3.UP + out * 1.2).normalized())
		_face(tool, [at - Vector3.UP * radius * 0.04, rim[i], rim[j]], dark, Vector3.DOWN)


static func _face(tool: SurfaceTool, points: Array, color: Color, normal: Vector3) -> void:
	for p: Vector3 in points:
		tool.set_color(color)
		tool.set_normal(normal)
		tool.add_vertex(p)
