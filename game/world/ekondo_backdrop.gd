class_name EkondoBackdrop
extends RefCounted
## Trois reliefs boisés en vrais volumes, teintés par la distance et la brume du lieu.
## Partagés en un lot opaque sans ombre ; aucun décor devant la caméra du duel.
const SECTIONS := 48
const ROWS := 4


static func build(layers: Array, surface: Dictionary, root: Node3D) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for spec: Dictionary in layers:
		var color := Color(str(spec.couleur))
		for i in SECTIONS:
			for row in ROWS:
				for cell: Vector2i in [Vector2i(i, row), Vector2i(i + 1, row + 1),
						Vector2i(i + 1, row), Vector2i(i, row), Vector2i(i, row + 1),
						Vector2i(i + 1, row + 1)]:
					var p := point(spec, cell.x, cell.y)
					st.set_normal(normal(spec, cell.x, cell.y))
					var variation := _noise(float(cell.x) * 0.37 + cell.y, float(spec.phase)) * 0.12
					st.set_color(color.lightened(variation) if p.y > float(spec.base) else color.darkened(0.16))
					st.add_vertex(p)
	var material := SurfaceMaterial.build(surface, "ffffff")
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 1.0
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var node := MeshInstance3D.new()
	node.name = "ReliefsBoises"
	node.mesh = st.commit()
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(node)
	return node


## Plusieurs pentes arrondies en profondeur, crête sinueuse et bruit non périodique.
static func point(spec: Dictionary, index: int, row: int) -> Vector3:
	var t := float(index) / SECTIONS
	var s := float(row) / ROWS
	var phase := float(spec.phase)
	var relief := _noise(t * 6.7, phase) * 0.65 + _noise(t * 15.3 + 4, phase) * 0.25
	relief += _noise(t * 34 + 9, phase) * 0.1
	var height := float(spec.hauteur) + relief * float(spec.amplitude)
	var edge := smoothstep(0.0, 0.12, t) * (1.0 - smoothstep(0.88, 1.0, t))
	var centre := 0.5 + _noise(t * 4.3, phase + 1) * 0.08
	var away := (s - centre) / (centre if s < centre else 1.0 - centre)
	var dome := pow(maxf(0.0, cos(away * PI * 0.5)), 1.6)
	var y := lerpf(float(spec.base), height, edge * dome)
	var x := (t - 0.5) * float(spec.largeur)
	var z := -float(spec.distance) + (0.5 - s) * float(spec.profondeur)
	z += _noise(t * 7.1, phase) * 2.0 * dome
	return Vector3(x, y, z)


static func normal(spec: Dictionary, index: int, row: int) -> Vector3:
	var across := point(spec, mini(index + 1, SECTIONS), row) - point(spec, maxi(index - 1, 0), row)
	var along := point(spec, index, mini(row + 1, ROWS)) - point(spec, index, maxi(row - 1, 0))
	return across.cross(along).normalized()


static func _noise(x: float, seed_value: float) -> float:
	var base := floorf(x)
	var a := fposmod(sin(base * 127.1 + seed_value * 311.7) * 43758.5453, 1.0)
	var b := fposmod(sin((base + 1) * 127.1 + seed_value * 311.7) * 43758.5453, 1.0)
	return lerpf(a, b, smoothstep(0.0, 1.0, x - base)) * 2.0 - 1.0


## Petits bosquets posés sur la crête : troncs et trois lobes de canopée par arbre.
static func details(spec: Dictionary, kit: EkondoMesh) -> void:
	for tree: Dictionary in spec.bosquets:
		var layer: Dictionary = spec.reliefs[int(tree.plan)]
		var at := point(layer, int(tree.colonne), ROWS / 2)
		var height := float(tree.hauteur)
		kit.put(EkondoForms.tube(PackedVector3Array([at,
			at + Vector3(0.15, height, 0.12)]), 0.1, 0.025, 4), "Branches", Vector3.ZERO)
		for side: int in [-1, 0, 1]:
			var centre := at + Vector3(side * 0.8, height + (0.6 if side == 0 else 0), side * 0.3)
			kit.put(_crown(float(tree.rayon), spec,
				Color("3c5a35").lightened(float(int(tree.colonne) % 4) * 0.035),
				int(tree.colonne) * 19 + side * 71 + int(tree.plan) * 223), "Canopes", centre)


static func _crown(radius: float, spec: Dictionary, color: Color, seed_value: int) -> ArrayMesh:
	var arrays := EkondoVegetation.leaf_mesh().surface_get_arrays(0)
	var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	colors.fill(color)
	arrays[Mesh.ARRAY_COLOR] = colors
	var leaf := ArrayMesh.new()
	leaf.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var crowns: Array[Vector3] = [Vector3.ZERO]
	var layout := {"feuilles_par_houppier": spec.feuilles_bosquet,
		"taille_feuille": spec.taille_feuille_bosquet}
	var transforms := EkondoVegetation.leaf_transforms(crowns, radius * 3, layout, seed_value)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for transform: Transform3D in transforms:
		st.append_from(leaf, 0, transform)
	return st.commit()
