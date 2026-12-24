class_name TrailDressing
extends RefCounted
## Habille un lieu tracé ([TrailLayout]) : hautes herbes (on s'y cache, le guet voit moins loin),
## touffes au bord des chemins, et bordure semée hors du praticable (modèles du lieu : pins,
## fougères, rochers) qui cadre la route. Le semis est fixé par sa graine : le même à chaque
## chargement. Les touffes et la bordure marquée `dense` sont du décor seul, masqué au niveau de
## graphismes bas (groupe [constant DENSE_GROUP]) ; les hautes herbes restent (elles comptent).
##
## Section `bordure` du tracé : [{modele (ou batisse : un type de [KitBuildings], « rocher »),
## ecart: [min, max] (distance au bord, m), pas (m), hauteur: [min, max], graine, collider,
## collider_scale, dense, teinte, ombre}].

const DENSE_GROUP: StringName = &"decor_dense"
## Hautes herbes : touffes par mètre carré et hauteur [D].
const GRASS_DENSITY: float = 2.2
const GRASS_HEIGHT: Vector2 = Vector2(0.85, 1.15)
## Touffes du bord des chemins : une tous les … mètres, de chaque côté [D].
const EDGE_TUFT_STEP: float = 0.7
const EDGE_TUFT_HEIGHT: Vector2 = Vector2(0.25, 0.5)
## Couleurs des brins, du pied à la pointe, si le lieu n'en donne pas (`palette.herbe_pied`,
## `palette.herbe_pointe`) [D].
const GRASS_ROOT: String = "2e3a24"
const GRASS_TIP: String = "8c8a52"


## Herbe qui ondule au vent (couche de [method grass_material]).
const GRASS_SHADER: String = "res://game/world/grass_sway.gdshader"


static func build(layout: RoomLayout, root: Node3D, surfaces: Dictionary) -> void:
	var holder := Node3D.new()
	holder.name = "Habillage"
	root.add_child(holder)
	var palette: Dictionary = layout.data.get("palette", {})
	var material := grass_material(Color(str(palette.get("herbe_pied", GRASS_ROOT))).srgb_to_linear(),
		Color(str(palette.get("herbe_pointe", GRASS_TIP))).srgb_to_linear())
	var tuft := tuft_mesh()
	holder.add_child(_tall_grass(layout, tuft, material))
	var meadow := Meadow.build(layout)
	if meadow != null:
		meadow.add_to_group(DENSE_GROUP)
		holder.add_child(meadow)
	else:
		var edges := _edge_tufts(layout, tuft, material)
		edges.add_to_group(DENSE_GROUP)
		holder.add_child(edges)
	var border := Node3D.new()
	border.name = "Bordure"
	holder.add_child(border)
	var specs: Array = layout.trail.data.get("bordure", [])
	for n in specs.size():
		_border(layout, specs[n], n, border, surfaces)


## Une touffe : neuf brins effilés et courbés, du sombre au pied au clair à la pointe (couleur
## des sommets), haute d'un mètre ; la mise à l'échelle donne chaque touffe.
static func tuft_mesh() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for blade in 9:
		var turn := TAU * blade / 9.0 + rng.randf_range(-0.3, 0.3)
		var lean := Vector3(sin(turn), 0.0, cos(turn)) * rng.randf_range(0.15, 0.35)
		var side := Vector3(cos(turn), 0.0, -sin(turn)) * 0.06
		var base := Vector3(sin(turn), 0.0, cos(turn)) * 0.08
		var tall := rng.randf_range(0.7, 1.0)
		var mid := base + lean * 0.4 + Vector3.UP * tall * 0.55
		var tip := base + lean + Vector3.UP * tall
		var low := Color(0, 0, 0, 0)
		var high := Color(1, 1, 1, 1)
		_quad(tool, base - side, base + side, mid + side * 0.6, mid - side * 0.6, low, Color(0.55, 0.55, 0.55, 0.55))
		tool.set_color(Color(0.55, 0.55, 0.55, 0.55))
		tool.add_vertex(mid - side * 0.6)
		tool.add_vertex(mid + side * 0.6)
		tool.set_color(high)
		tool.add_vertex(tip)
	tool.generate_normals()
	return tool.commit()


static func _quad(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, low: Color,
		high: Color) -> void:
	for pair in [[a, low], [b, low], [c, high], [a, low], [c, high], [d, high]]:
		tool.set_color(pair[1])
		tool.add_vertex(pair[0])


## Brins sans face cachée : la couleur va du pied à la pointe selon le rouge des sommets.
static func grass_material(root_color: Color, tip_color: Color) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = load(GRASS_SHADER)
	material.set_shader_parameter("specular_value", 0.06)
	# Le dégradé est dans les sommets ; la teinte du lieu s'y applique par un second matériau.
	material.set_meta("pied", root_color)
	material.set_meta("pointe", tip_color)
	return material


static func _tinted(mesh: ArrayMesh, material: ShaderMaterial) -> ArrayMesh:
	var low: Color = material.get_meta("pied")
	var high: Color = material.get_meta("pointe")
	var arrays := mesh.surface_get_arrays(0)
	var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	for i in colors.size():
		colors[i] = low.lerp(high, colors[i].r)
	arrays[Mesh.ARRAY_COLOR] = colors
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	out.surface_set_material(0, material)
	return out


static func _multimesh(name: String, mesh: Mesh, transforms: Array[Transform3D]) -> MultiMeshInstance3D:
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = transforms.size()
	for i in transforms.size():
		multi.set_instance_transform(i, transforms[i])
	var instance := MultiMeshInstance3D.new()
	instance.name = name
	instance.multimesh = multi
	# Source CPU : le serveur sans rendu ne restitue pas les transformations MultiMesh.
	instance.set_meta("positions_herbes", transforms.duplicate())
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return instance


static func _tuft_at(layout: RoomLayout, at: Vector2, turn: float, tall: float) -> Transform3D:
	# Les petites touffes s'étalent plus qu'elles ne montent.
	var spread := tall * (0.9 if tall > 0.7 else 1.8)
	var basis := Basis(Vector3.UP, turn).scaled(Vector3(spread, tall, spread))
	return Transform3D(basis, Vector3(at.x, layout.ground_y(at.x, at.y), at.y))


static func _tall_grass(layout: RoomLayout, tuft: ArrayMesh, material: ShaderMaterial) -> Node3D:
	var transforms: Array[Transform3D] = []
	for patch in layout.trail.herbes:
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(patch.id)
		var radius: float = patch.rayon
		var count := int(PI * radius * radius * GRASS_DENSITY)
		for i in count:
			var at: Vector2 = patch.centre + Vector2.RIGHT.rotated(rng.randf() * TAU) * radius * sqrt(rng.randf())
			transforms.append(_tuft_at(layout, at, rng.randf() * TAU,
				rng.randf_range(GRASS_HEIGHT.x, GRASS_HEIGHT.y)))
	return _multimesh("HautesHerbes", _tinted(tuft, material), transforms)


static func _edge_tufts(layout: RoomLayout, tuft: ArrayMesh, material: ShaderMaterial) -> Node3D:
	var transforms: Array[Transform3D] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for v in layout.trail.voies:
		if v.suspendu:
			continue
		var samples: PackedVector3Array = v.samples
		var lengths: PackedFloat32Array = v.lengths
		var next := 0.0
		for i in range(1, samples.size()):
			if lengths[i] < next:
				continue
			next = lengths[i] + EDGE_TUFT_STEP * rng.randf_range(0.6, 1.4)
			var ahead := samples[i] - samples[i - 1]
			var side := Vector2(-ahead.z, ahead.x).normalized()
			var centre := Vector2(samples[i].x, samples[i].z)
			for sign in [-1.0, 1.0]:
				var offset: float = float(v.largeur) / 2.0 + rng.randf_range(-0.05, 0.45)
				var at: Vector2 = centre + side * sign * offset
				transforms.append(_tuft_at(layout, at, rng.randf() * TAU,
					rng.randf_range(EDGE_TUFT_HEIGHT.x, EDGE_TUFT_HEIGHT.y)))
	return _multimesh("TouffesDesBords", _tinted(tuft, material), transforms)


static func _border(layout: RoomLayout, spec: Dictionary, n: int, parent: Node3D,
		surfaces: Dictionary) -> void:
	var gap: Array = spec.get("ecart", [0.6, 3.0])
	var tall: Array = spec.get("hauteur", [1.0, 1.0])
	var seed := int(spec.get("graine", n + 1))
	var points := layout.field().scatter(Vector2(float(gap[0]), float(gap[1])),
		float(spec.get("pas", 3.0)), seed)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed * 31
	var kit := KitBuildings.materials_for(surfaces) if spec.has("batisse") else {}
	for i in points.size():
		var p := points[i]
		var tall_i := rng.randf_range(float(tall[0]), float(tall[1]))
		if spec.has("batisse"):
			var built := KitBuildings.place({"id": "bordure%d_%d" % [n, i], "type": str(spec.batisse),
				"position": [p.x, layout.ground_y(p.x, p.z) - 0.1, p.z], "yaw_deg": rad_to_deg(p.y),
				"taille": [tall_i * 1.4, tall_i * 1.1, tall_i]}, kit)
			if built != null:
				_finish(built, spec, parent)
			continue
		var prop := {"id": "bordure%d_%d" % [n, i], "model": str(spec.get("modele", "")),
			"position": [p.x, layout.ground_y(p.x, p.z) - 0.05, p.z], "yaw_deg": rad_to_deg(p.y),
			"height": tall_i,
			"collider": str(spec.get("collider", "none")),
			"collider_scale": float(spec.get("collider_scale", 1.0)),
			"cast_shadow": bool(spec.get("ombre", false))}
		if spec.has("teinte"):
			prop["tint"] = str(spec.teinte)
		var node := PropPlacer.place(prop)
		if node != null:
			_finish(node, spec, parent)


static func _finish(node: Node3D, spec: Dictionary, parent: Node3D) -> void:
	if bool(spec.get("dense", false)):
		node.add_to_group(DENSE_GROUP)
	if not bool(spec.get("ombre", false)):
		for mesh: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
