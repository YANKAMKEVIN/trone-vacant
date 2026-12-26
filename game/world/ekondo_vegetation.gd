class_name EkondoVegetation
extends RefCounted
## Arbres de la cour : troncs effilés courbes, houppiers irréguliers et petites feuilles
## géométriques opaques. Un lot de feuilles par arbre, sans grandes cartes triangulaires.
const LEAVES := preload("res://game/world/ekondo_leaves.gdshader")


static func build(spec: Dictionary, root: Node3D, bark: Material, ground: Material) -> Node3D:
	var garden := Node3D.new()
	garden.name = "VegetationModelee"
	root.add_child(garden)
	_ground(garden, ground, float(spec.sol_exterieur))
	bark = SurfaceMaterial.build(spec.ecorce, "ffffff")
	(bark as StandardMaterial3D).vertex_color_use_as_albedo = true
	(bark as StandardMaterial3D).vertex_color_is_srgb = true
	var material := leaf_material(spec)
	for tree: Dictionary in spec.arbres:
		_tree(tree, spec, garden, bark, material)
	_shrubs(spec.massifs, garden, material, bark)
	EkondoWoodland.build(spec.boisement, garden, material, bark)
	return garden


## Arbres seuls (`arbres` de [param spec], mêmes champs que la cour), sans terre ni sous-bois : un
## autre lieu plante les siens (`reglages` d'un arbre : ses propres valeurs, un houppier plus fourni). `teinte` : couleur du lieu, multipliée aux feuilles et à l'écorce.
static func plant(spec: Dictionary, root: Node3D) -> Node3D:
	var garden := Node3D.new()
	garden.name = "ArbresModeles"
	root.add_child(garden)
	var tint := Color(str(spec.get("teinte", "ffffff")))
	var bark := SurfaceMaterial.build(spec.ecorce, "ffffff")
	bark.albedo_color = bark.albedo_color * tint
	bark.vertex_color_use_as_albedo = true
	bark.vertex_color_is_srgb = true
	var leaves := leaf_material(spec)
	leaves.set_shader_parameter("teinte_lieu", tint)
	for tree: Dictionary in spec.arbres:
		_tree(tree, spec.merged(tree.get("reglages", {}), true), garden, bark, leaves)
	return garden


static func _tree(tree: Dictionary, spec: Dictionary, root: Node3D,
		bark: Material, leaf_material: Material) -> void:
	var node := Node3D.new()
	node.name = str(tree.id)
	var p: Array = tree.position
	node.position = Vector3(p[0], p[1], p[2])
	root.add_child(node)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(tree.graine)
	var height := float(tree.hauteur)
	var spread := float(tree.rayon)
	var kit := EkondoMesh.new(node, {"ecorce": bark})
	var lean := Vector3(tree.inclinaison[0], 0, tree.inclinaison[1])
	node.rotation.y = deg_to_rad(float(tree.orientation))
	var trunk := PackedVector3Array([Vector3.ZERO, Vector3(0.12, height * 0.18, 0),
		Vector3(-0.15, height * 0.4, 0.08), Vector3(0.1, height * 0.62, -0.07)])
	for i in trunk.size():
		trunk[i] += lean * pow(float(i) / 3.0, 1.5)
	var trunk_curve := EkondoForms.smooth_path(trunk)
	kit.put(EkondoForms.tube(trunk_curve, height * 0.05, height * 0.018, 12, true), "ecorce", Vector3.ZERO)
	var crowns: Array[Vector3] = []
	for i in int(spec.houppiers):
		var point: Array = spec.formes[tree.forme][i]
		var end := Vector3(float(point[0]) * spread, float(point[1]) * height,
			float(point[2]) * spread) + lean
		var horizontal := Vector3(end.x, 0, end.z).normalized()
		var attachment := (0.35 + i * 0.07) * (trunk_curve.size() - 1)
		var index := mini(floori(attachment), trunk_curve.size() - 2)
		var start := trunk_curve[index].lerp(trunk_curve[index + 1], attachment - index)
		var branch := PackedVector3Array([start, start.lerp(end, 0.35) + Vector3.UP * 0.22,
			start.lerp(end, 0.7) + Vector3.UP * 0.18, end])
		kit.put(EkondoForms.tube(EkondoForms.smooth_path(branch), height * 0.024, 0.025, 7, true), "ecorce", Vector3.ZERO)
		crowns.append(end)
		for direction in [-1, 1]:
			var twig_end := end + horizontal.rotated(Vector3.UP, direction * 0.8) * 0.65 + Vector3.UP * 0.25
			kit.put(EkondoForms.tube(PackedVector3Array([branch[2], end, twig_end]),
				0.055, 0.012, 5, true), "ecorce", Vector3.ZERO)
	for i in int(spec.racines):
		var direction := Vector3(cos(TAU * i / int(spec.racines)), 0, sin(TAU * i / int(spec.racines)))
		var root_curve := PackedVector3Array([Vector3(0, 0.3, 0), direction * 0.6 + Vector3.UP * 0.09,
			direction * 1.15 + Vector3.UP * 0.015])
		kit.put(EkondoForms.tube(root_curve, 0.16, 0.02, 5, true), "ecorce", Vector3.ZERO)
	kit.finish()
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = leaf_mesh()
	var transforms := leaf_transforms(crowns, spread, spec, int(tree.graine))
	node.set_meta("houppiers", crowns)
	multi.instance_count = transforms.size()
	for index in transforms.size():
		multi.set_instance_transform(index, transforms[index])
		var color := Color(str(spec.couleur)) * rng.randf_range(0.8, 1.25)
		color.a = 1.0
		multi.set_instance_color(index, color)
	var leaves := MultiMeshInstance3D.new()
	leaves.name = "PetitesFeuilles"
	leaves.multimesh = multi
	leaves.material_override = leaf_material
	node.add_child(leaves)
	if not bool(tree.get("ombre", true)):
		for visual: GeometryInstance3D in node.get_children():
			visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Placement conservé côté CPU : le pilote Dummy ne restitue pas les matrices du MultiMesh.
static func leaf_transforms(crowns: Array[Vector3], spread: float, spec: Dictionary,
		seed_value: int) -> Array[Transform3D]:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value + 12891
	var result: Array[Transform3D] = []
	for crown: Vector3 in crowns:
		for i in int(spec.feuilles_par_houppier):
			var azimuth := rng.randf() * TAU
			var rise := rng.randf_range(-1, 1)
			var radial := sqrt(1.0 - rise * rise)
			var offset := Vector3(cos(azimuth) * radial, rise * 0.65, sin(azimuth) * radial)
			offset *= pow(rng.randf(), 1.0 / 3.0) * spread * 0.25
			var scale := rng.randf_range(0.75, 1.35) * float(spec.taille_feuille)
			var basis := Basis.from_euler(Vector3(rng.randf_range(-0.9, 0.9),
				rng.randf() * TAU, rng.randf_range(-0.8, 0.8))).scaled(Vector3.ONE * scale)
			result.append(Transform3D(basis, crown + offset))
	return result


## Rameau alpha sur deux pans légèrement pliés ; quatre triangles par carte.
static func leaf_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var columns := [-0.32, 0.0, 0.32]
	for i in 2:
		var a := Vector3(columns[i], 0.08 if i == 1 else 0, 0)
		var b := Vector3(columns[i + 1], 0.08 if i == 0 else 0, 0)
		var c := b + Vector3.FORWARD * -1
		var d := a + Vector3.FORWARD * -1
		var normal := (c - a).cross(b - a).normalized()
		for p: Vector3 in [a, b, c, a, c, d]:
			st.set_normal(normal)
			st.set_color(Color.WHITE)
			st.set_uv(Vector2(p.x / 0.64 + 0.5, 1.0 - p.z))
			st.add_vertex(p)
	return st.commit()


static func leaf_material(spec: Dictionary) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = LEAVES
	material.set_shader_parameter("feuillage", load(str(spec.texture_feuilles)))
	var color := Color(str(spec.couleur))
	material.set_shader_parameter("teinte_base", Vector3(color.r, color.g, color.b))
	material.set_shader_parameter("vent", not Settings.values.switch("mouvements_reduits"))
	return material


static func _ground(root: Node3D, material: Material, outer: float) -> void:
	var inner := 10.0
	var kit := EkondoMesh.new(root, {"TerreExterieure": material})
	var strip := (outer - inner) / 2.0
	for side: int in [-1, 1]:
		kit.block(Vector3(outer * 2, 0.04, strip * 2),
			Vector3(0, -0.05, side * (outer + inner) / 2), "TerreExterieure")
		kit.block(Vector3(strip * 2, 0.04, inner * 2),
			Vector3(side * (outer + inner) / 2, -0.05, 0), "TerreExterieure")
	kit.finish()


## Sous-bois derrière l'enceinte, regroupé en un seul appel de dessin.
static func _shrubs(spec: Dictionary, root: Node3D, material: Material, bark: Material) -> void:
	var crowns: Array[Vector3] = []
	var kit := EkondoMesh.new(root, {"TigesSousBois": bark})
	for p: Array in spec.positions:
		var crown := Vector3(p[0], p[1], p[2])
		crowns.append(crown)
		var foot := Vector3(crown.x, 0, crown.z)
		var fork := foot.lerp(crown, 0.6) + Vector3(0.08, 0, 0.03)
		kit.put(EkondoForms.tube(PackedVector3Array([foot, fork, crown]),
			0.055, 0.016, 6), "TigesSousBois", Vector3.ZERO)
		for side: int in [-1, 1]:
			kit.put(EkondoForms.tube(PackedVector3Array([fork,
				crown + Vector3(side * 0.3, -0.07, side * 0.15)]),
				0.025, 0.008, 5), "TigesSousBois", Vector3.ZERO)
	kit.finish()
	var layout := {"feuilles_par_houppier": spec.feuilles, "taille_feuille": spec.taille_feuille}
	var transforms := leaf_transforms(crowns, float(spec.rayon), layout, int(spec.graine))
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = leaf_mesh()
	multi.instance_count = transforms.size()
	for index in transforms.size():
		multi.set_instance_transform(index, transforms[index])
		multi.set_instance_color(index, Color(str(spec.couleur_ombre)).lerp(Color(str(spec.couleur_lumiere)),
			float(index % 17) / 17.0))
	var leaves := MultiMeshInstance3D.new()
	leaves.name = "SousBois"
	leaves.multimesh = multi
	leaves.material_override = material
	root.add_child(leaves)
