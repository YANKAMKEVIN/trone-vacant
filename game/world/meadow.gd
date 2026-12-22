class_name Meadow
extends RefCounted
## Prairie d'un lieu tracé (`trace.prairie`) : des touffes en bouquets sur tout le terrain hors du
## praticable, dessinées en un seul appel et couchées par le vent. Décor seul : elles ne cachent
## pas Kamé (les `herbes` du tracé le font) et partent au niveau de graphismes bas.
##
## Champs : `densite` (touffes par m² au cœur d'un bouquet), `ecart` [min, max] (distance au
## praticable, m), `hauteur` [min, max], `vides` (0 à 1 : part laissée nue), `graine`.

## Brins d'une touffe et demi-largeur d'un brin au pied, en mètres [D].
const BLADES: int = 13
const BLADE_WIDTH: float = 0.022


static func build(layout: RoomLayout) -> MultiMeshInstance3D:
	var spec: Dictionary = layout.trail.data.get("prairie", {})
	if spec.is_empty():
		return null
	var palette: Dictionary = layout.data.get("palette", {})
	# Le shader lit les sommets en linéaire : sans conversion, la paille sortait presque blanche.
	var material := TrailDressing.grass_material(
		Color(str(palette.get("herbe_pied", TrailDressing.GRASS_ROOT))).srgb_to_linear(),
		Color(str(palette.get("herbe_pointe", TrailDressing.GRASS_TIP))).srgb_to_linear())
	var transforms: Array[Transform3D] = []
	for p in points(layout.field(), spec):
		transforms.append(TrailDressing._tuft_at(layout, Vector2(p.x, p.y), p.z, p.w))
	return TrailDressing._multimesh("Prairie", TrailDressing._tinted(tuft_mesh(), material),
		transforms)


## Touffes (x, z, angle, hauteur), les mêmes à chaque chargement ; plus hautes loin du passage.
static func points(field: TrailField, spec: Dictionary) -> Array[Vector4]:
	var out: Array[Vector4] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = int(spec.get("graine", 1))
	var clumps := FastNoiseLite.new()
	clumps.seed = rng.seed + 5
	clumps.frequency = 0.11
	var gap: Array = spec.get("ecart", [0.5, 30.0])
	var tall: Array = spec.get("hauteur", [0.4, 0.9])
	var bare := float(spec.get("vides", 0.4))
	var step := 1.0 / sqrt(maxf(float(spec.get("densite", 1.0)), 0.01))
	var span := Vector2(field.columns - 1, field.rows - 1) * TrailField.CELL
	for j in int(span.y / step):
		for i in int(span.x / step):
			var at := field.origin + Vector2(i + rng.randf(), j + rng.randf()) * step
			var turn := rng.randf() * TAU
			var luck := rng.randf()
			var d := field.sample(field.f, at)
			if d < float(gap[0]) or d > float(gap[1]):
				continue
			var thick := clumps.get_noise_2dv(at) * 0.5 + 0.5
			if thick + (luck - 0.5) * 0.3 < bare:
				continue
			var grown := smoothstep(float(gap[0]), float(gap[0]) + 3.0, d)
			out.append(Vector4(at.x, at.y, turn,
				lerpf(float(tall[0]), float(tall[1]), grown * (0.55 + 0.45 * luck))))
	return out


## Touffe de savane haute d'un mètre : brins fins et serrés, deux pans par brin, courbés vers le
## dehors. Le rouge des sommets va du pied (0) à la pointe (1), comme [method TrailDressing.tuft_mesh].
static func tuft_mesh() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 47
	for blade in BLADES:
		var turn := TAU * float(blade) / BLADES + rng.randf_range(-0.4, 0.4)
		var out := Vector3(sin(turn), 0.0, cos(turn))
		var side := Vector3(out.z, 0.0, -out.x) * BLADE_WIDTH
		var base := out * rng.randf_range(0.02, 0.2)
		var tall := rng.randf_range(0.55, 1.0)
		var lean := rng.randf_range(0.12, 0.42)
		var mid := base + out * lean * 0.3 + Vector3.UP * tall * 0.55
		var tip := base + out * lean + Vector3.UP * tall
		for corner: Array in [[base - side, 0.0], [base + side, 0.0], [mid + side * 0.8, 0.5],
				[base - side, 0.0], [mid + side * 0.8, 0.5], [mid - side * 0.8, 0.5],
				[mid - side * 0.8, 0.5], [mid + side * 0.8, 0.5], [tip, 1.0]]:
			var tone: float = corner[1]
			tool.set_color(Color(tone, tone, tone, tone))
			# Normale vers le ciel : la touffe prend la lumière du sol, sans brins noirs à contre-jour.
			tool.set_normal((Vector3.UP * 1.5 + out * 0.5).normalized())
			tool.add_vertex(corner[0])
	return tool.commit()
