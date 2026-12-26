class_name StoneWork
extends RefCounted
## Pierres posées à la main autour d'un lieu (`dehors.pierres`, `dehors.dallages`, `dehors.enclos`), dans la
## matière `galet` de ses « surfaces » : chaque ligne est un seul maillage ([DryStone]), sans ombre portée.
##
## - `pierres` : [{id, points [[x, z, taille], …], graine, enfonce (part cachée sous le sol)}], chacune sur le terrain ;
## - `dallages` : [{id, centre [x, z], anneaux [[rayon, nombre, largeur], …], epaisseur, graine}], cercles de dalles
##   presque au ras du sol : on marche dessus ; `points` [[x, z, largeur], …] (autour du centre) : dalles éparses ;
## - `enclos` : [{id, taille [l, p], coin (rayon), hauteur, epaisseur, vides [[cap (°), demi-angle], …], graine}],
##   muret bas de pierre sèche qui suit un rectangle aux coins ronds ; seuls ses coins arrêtent le héros, les bords
##   droits étant déjà tenus par ceux du lieu.
##
## Champs communs : `teintes` (couleurs des pierres), `dense` (masqué au niveau bas).

const TONES: Array[String] = ["b8b0a4", "a59c90", "c4b8a6", "958d84", "aea89f", "b5a590"]


static func build(layout: RoomLayout, outside: Dictionary, surfaces: Dictionary, root: Node3D) -> void:
	if not (outside.has("pierres") or outside.has("dallages") or outside.has("enclos")):
		return
	var paint := KitBuildings.materials_for(surfaces).get("galet") as Material
	for spec: Dictionary in outside.get("pierres", []):
		_add(root, spec, _scattered(layout, spec), paint)
	for spec: Dictionary in outside.get("dallages", []):
		var floor_stones := _add(root, spec, _paving(spec), paint)
		var deep := float(spec.get("epaisseur", 0.1))
		floor_stones.position = Vector3(spec.centre[0], layout.ground_y(spec.centre[0], spec.centre[1]) + 0.035 - deep * 0.5, spec.centre[1])
	for spec: Dictionary in outside.get("enclos", []):
		_add(root, spec, enclosure(spec), paint)
		_corners(spec, root)


static func _add(root: Node3D, spec: Dictionary, mesh: ArrayMesh, paint: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = str(spec.id)
	node.mesh = mesh
	node.material_override = paint
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if bool(spec.get("dense", false)):
		node.add_to_group(TrailDressing.DENSE_GROUP)
	root.add_child(node)
	return node


static func _scattered(layout: RoomLayout, spec: Dictionary) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(spec.get("graine", 1))
	var buf := ShapeBuffer.new()
	for p: Array in spec.points:
		var size := float(p[2])
		var box := Vector3(size, size * rng.randf_range(0.5, 0.8), size * rng.randf_range(0.7, 1.0))
		var part := _rock(box, rng.randi())
		var turn := Basis.from_euler(Vector3(rng.randf_range(-0.12, 0.12), rng.randf() * TAU, rng.randf_range(-0.12, 0.12)))
		buf.stone(part, Transform3D(turn, Vector3(p[0], layout.ground_y(p[0], p[1])
			+ box.y * (0.33 - float(spec.get("enfonce", 0.2))), p[1])), DryStone._tone(spec.get("teintes", TONES), rng))
	return buf.mesh()


## Rocher à facettes ([method KitShapes.rock]) à sa taille, prêt à entrer dans un maillage commun.
static func _rock(size: Vector3, seed_value: int) -> KitShapes.Buf:
	var arrays := KitShapes.rock(size, seed_value).surface_get_arrays(0)
	var part := KitShapes.Buf.new()
	var grow := Vector3(size.x, size.y / 0.75, size.z)
	for v: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
		part.verts.append(v * grow)
	for n: Vector3 in arrays[Mesh.ARRAY_NORMAL]:
		part.normals.append((n / grow).normalized())
	part.colors = arrays[Mesh.ARRAY_COLOR]
	part.uvs = arrays[Mesh.ARRAY_TEX_UV]
	part.indices = arrays[Mesh.ARRAY_INDEX]
	return part


static func _paving(spec: Dictionary) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(spec.get("graine", 1))
	var deep := float(spec.get("epaisseur", 0.1))
	var buf := ShapeBuffer.new()
	for p: Array in spec.get("points", []):
		var wide := float(p[2])
		var slab := KitShapes._block(Vector3(wide, deep, wide * rng.randf_range(0.6, 0.85)), minf(0.04, deep * 0.45), 0.02, 0.05, rng.randi(), -INF, 2)
		buf.stone(slab, Transform3D(Basis(Vector3.UP, rng.randf_range(-0.5, 0.5)), Vector3(p[0], rng.randf_range(-0.012, 0.012), p[1])),
			DryStone._tone(spec.get("teintes", TONES), rng))
	for ring: Array in spec.get("anneaux", []):
		var count := int(ring[1])
		for i in count:
			var angle := TAU * (i + rng.randf_range(-0.1, 0.1)) / count
			var box := Vector3(TAU * float(ring[0]) / count * rng.randf_range(0.84, 0.97), deep, float(ring[2]) * rng.randf_range(0.82, 1.0))
			var part := KitShapes._block(box, minf(0.04, deep * 0.45), 0.004, 0.012, rng.randi(), -INF, 2)
			var turn := Basis(Vector3.UP, -angle + PI / 2.0 + rng.randf_range(-0.05, 0.05))
			buf.stone(part, Transform3D(turn, Vector3(cos(angle) * float(ring[0]), rng.randf_range(-0.008, 0.008),
				sin(angle) * float(ring[0]))), DryStone._tone(spec.get("teintes", TONES), rng))
	return buf.mesh()


## Tracé du muret, un point tous les [param pitch] mètres : [position, direction] ; fermé, sans ses vides.
static func outline(spec: Dictionary, pitch: float) -> Array[Array]:
	var round_corner := float(spec.coin)
	var core := Vector2(spec.taille[0], spec.taille[1]) / 2.0 - Vector2.ONE * round_corner
	var curve := Curve2D.new()
	for k in 4:
		var corner: Vector2 = core * [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)][k]
		for step in 9:
			curve.add_point(corner + Vector2.from_angle(PI / 2.0 * (k + step / 8.0)) * round_corner)
	curve.add_point(curve.get_point_position(0))
	var out: Array[Array] = []
	var count := maxi(8, roundi(curve.get_baked_length() / pitch))
	for i in count:
		var here := curve.sample_baked(curve.get_baked_length() * i / count)
		var next := curve.sample_baked(curve.get_baked_length() * (i + 0.5) / count)
		var heading := rad_to_deg(atan2(here.x, -here.y))
		if not (spec.get("vides", []) as Array).any(func(gap: Array) -> bool:
				return absf(wrapf(heading - float(gap[0]), -180.0, 180.0)) < float(gap[1])):
			out.append([here, (next - here).normalized()])
	return out


static func enclosure(spec: Dictionary) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(spec.get("graine", 1))
	var buf := ShapeBuffer.new()
	var courses := maxi(1, roundi(float(spec.hauteur) / 0.25))
	var tall := float(spec.hauteur) / courses
	for c in courses:
		# Un rang sur deux est décalé ; le dernier perd quelques pierres : un vieux muret.
		var pitch := 0.5 + 0.07 * c
		for spot: Array in outline(spec, pitch):
			if c == courses - 1 and rng.randf() < 0.07:
				continue
			var at: Vector2 = spot[0] + (spot[1] as Vector2) * (pitch * 0.5 * (c % 2) + rng.randf_range(-0.05, 0.05))
			var box := Vector3(pitch * rng.randf_range(0.98, 1.12), tall * rng.randf_range(1.0, 1.25), float(spec.epaisseur) * rng.randf_range(0.82, 1.05))
			var part := KitShapes._block(box, tall * 0.3, 0.012, 0.06, rng.randi(), -tall * (c + 0.5), 2)
			var turn := Basis(Vector3.UP, -(spot[1] as Vector2).angle() + rng.randf_range(-0.07, 0.07)) \
				* Basis(Vector3.BACK, rng.randf_range(-0.06, 0.06))
			buf.stone(part, Transform3D(turn, Vector3(at.x, tall * (c + 0.45), at.y)), DryStone._tone(spec.get("teintes", TONES), rng))
	return buf.mesh()


## Collision des coins : une boîte pleine par tronçon de coin rond.
static func _corners(spec: Dictionary, root: Node3D) -> void:
	var body := StaticBody3D.new()
	body.name = str(spec.id) + "_coins"
	root.add_child(body)
	var straight := Vector2(spec.taille[0], spec.taille[1]) / 2.0 - Vector2.ONE * float(spec.coin)
	for spot: Array in outline(spec, 1.0):
		var at: Vector2 = spot[0]
		if absf(at.x) <= straight.x or absf(at.y) <= straight.y:
			continue
		var collider := CollisionShape3D.new()
		collider.shape = BoxShape3D.new()
		(collider.shape as BoxShape3D).size = Vector3(1.1, 1.0, float(spec.epaisseur))
		collider.position = Vector3(at.x, 0.5, at.y)
		collider.rotation.y = -(spot[1] as Vector2).angle()
		body.add_child(collider)
