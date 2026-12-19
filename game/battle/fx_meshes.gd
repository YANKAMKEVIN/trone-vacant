class_name FxMeshes
extends RefCounted
## Formes des effets de combat, construites une fois dans le code : arcs de lame, traits,
## anneaux, colonne, dôme, sceau, éclair. Chacune porte son nom (`forme`) et ses coordonnées de
## texture pour recevoir l'effet peint ([FxPainted]) s'il existe. Les sommets sont blancs ; leur
## transparence dessine le dégradé, la couleur vient du matériau ([BattleFx]).

static var _cache: Dictionary = {}


## Arc de lame dans le plan XY : rayon [param radius], épaisseur [param width], de
## [param start] sur [param sweep] degrés ; la tête est opaque, la queue s'efface.
static func arc(radius: float = 0.75, width: float = 0.16, start: float = -70.0,
		sweep: float = 150.0, segments: int = 18) -> ArrayMesh:
	var key := "arc_%s_%s_%s_%s_%s" % [radius, width, start, sweep, segments]
	if _cache.has(key):
		return _cache[key]
	var verts := PackedVector3Array()
	var colors := PackedColorArray()
	for i in segments + 1:
		var k := float(i) / segments
		var a := deg_to_rad(start + sweep * k)
		var dir := Vector3(cos(a), sin(a), 0)
		var w := width * sin(PI * clampf(k * 1.15, 0.0, 1.0)) + 0.01
		verts.append(dir * (radius - w * 0.5))
		verts.append(dir * (radius + w * 0.5))
		var alpha := pow(k, 1.6)
		colors.append(Color(1, 1, 1, alpha * 0.5))
		colors.append(Color(1, 1, 1, alpha))
	_cache[key] = _tagged(_strip(verts, colors), "arc")
	return _cache[key]


## Trait d'estoc le long de X, en losange (pointe en +X).
static func thrust(length: float = 1.6, width: float = 0.14) -> ArrayMesh:
	var key := "thrust_%s_%s" % [length, width]
	if _cache.has(key):
		return _cache[key]
	var verts := PackedVector3Array()
	var colors := PackedColorArray()
	var steps := 10
	for i in steps + 1:
		var k := float(i) / steps
		var x := -length * 0.7 + length * k
		var w := width * sin(PI * pow(k, 0.7))
		verts.append(Vector3(x, -w * 0.5, 0))
		verts.append(Vector3(x, w * 0.5, 0))
		var alpha := pow(k, 1.3)
		colors.append(Color(1, 1, 1, alpha))
		colors.append(Color(1, 1, 1, alpha))
	_cache[key] = _tagged(_strip(verts, colors), "trait")
	return _cache[key]


## Anneau plat dans le plan XZ (ou XY si [param upright]) : transparent au bord intérieur et
## extérieur, opaque au rayon moyen [param mid].
static func ring(inner: float = 0.7, mid: float = 0.9, outer: float = 1.0,
		upright: bool = false, segments: int = 40) -> ArrayMesh:
	var key := "ring_%s_%s_%s_%s_%s" % [inner, mid, outer, upright, segments]
	if _cache.has(key):
		return _cache[key]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var radii := [inner, mid, outer]
	var alphas := [0.0, 1.0, 0.0]
	for i in segments:
		var a0 := TAU * i / segments
		var a1 := TAU * (i + 1) / segments
		for band in 2:
			var quad := [[radii[band], a0, alphas[band]], [radii[band + 1], a0, alphas[band + 1]],
				[radii[band + 1], a1, alphas[band + 1]], [radii[band], a1, alphas[band]]]
			for idx in [0, 1, 2, 0, 2, 3]:
				var q: Array = quad[idx]
				st.set_color(Color(1, 1, 1, q[2]))
				st.set_uv(Vector2(q[1] / TAU * 4.0, (q[0] - inner) / maxf(outer - inner, 0.001)))
				var p := Vector3(cos(q[1]) * q[0], 0, sin(q[1]) * q[0])
				st.add_vertex(Vector3(p.x, p.z, 0) if upright else p)
	_cache[key] = _tagged(st.commit(), "anneau")
	return _cache[key]


## Colonne de lumière ouverte : opaque au pied, transparente en haut.
static func column(radius: float = 0.45, height: float = 3.2, segments: int = 24) -> ArrayMesh:
	var key := "column_%s_%s" % [radius, height]
	if _cache.has(key):
		return _cache[key]
	var verts := PackedVector3Array()
	var colors := PackedColorArray()
	for i in segments + 1:
		var a := TAU * i / segments
		var d := Vector3(cos(a), 0, sin(a)) * radius
		verts.append(d)
		verts.append(d * 0.6 + Vector3.UP * height)
		colors.append(Color(1, 1, 1, 0.9))
		colors.append(Color(1, 1, 1, 0.0))
	_cache[key] = _tagged(_strip(verts, colors), "colonne")
	return _cache[key]


## Demi-sphère du Bouclier : plus dense au sol qu'au sommet.
static func dome(radius: float = 0.95, rings: int = 8, segments: int = 28) -> ArrayMesh:
	var key := "dome_%s" % radius
	if _cache.has(key):
		return _cache[key]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for r in rings:
		for i in segments:
			var corners := [[r, i], [r + 1, i], [r + 1, i + 1], [r, i + 1]]
			for idx in [0, 1, 2, 0, 2, 3]:
				var c: Array = corners[idx]
				var lat := PI * 0.5 * float(c[0]) / rings
				var lon := TAU * float(c[1]) / segments
				st.set_color(Color(1, 1, 1, lerpf(0.55, 0.12, sin(lat))))
				st.set_uv(Vector2(float(c[1]) / segments * 3.0, float(c[0]) / rings))
				st.add_vertex(Vector3(cos(lat) * cos(lon), sin(lat), cos(lat) * sin(lon)) * radius)
	_cache[key] = _tagged(st.commit(), "dome")
	return _cache[key]


## Sceau d'incantation au sol (l'anneau du « Sceau solaire » de la bible) : deux cercles et
## douze traits rayonnants.
static func seal(radius: float = 0.85) -> ArrayMesh:
	var key := "seal_%s" % radius
	if _cache.has(key):
		return _cache[key]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_ring_into(st, radius * 0.94, radius, 48)
	_ring_into(st, radius * 0.62, radius * 0.66, 40)
	for i in 12:
		var a := TAU * i / 12.0
		var d := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-d.z, 0, d.x) * (0.022 if i % 3 else 0.04)
		var p0 := d * radius * 0.68
		var p1 := d * radius * (0.9 if i % 3 else 1.08)
		for v: Vector3 in [p0 - side, p1 - side, p1 + side, p0 - side, p1 + side, p0 + side]:
			st.set_color(Color(1, 1, 1, 0.9))
			st.add_vertex(v)
	_cache[key] = st.commit()
	return _cache[key]


## Points d'un éclair de [param from] à [param to] : [param segments] tronçons déviés au plus
## de [param jitter] mètres (moins aux deux bouts).
static func bolt_points(from: Vector3, to: Vector3, segments: int, jitter: float,
		rng: RandomNumberGenerator) -> PackedVector3Array:
	var pts := PackedVector3Array()
	var dir := (to - from)
	var side := dir.cross(Vector3.FORWARD if absf(dir.normalized().dot(Vector3.FORWARD)) < 0.9 else Vector3.RIGHT).normalized()
	var up := dir.cross(side).normalized()
	for i in segments + 1:
		var k := float(i) / segments
		var off := Vector3.ZERO
		if i > 0 and i < segments:
			var amp := jitter * sin(PI * k)
			off = side * rng.randf_range(-amp, amp) + up * rng.randf_range(-amp, amp) * 0.5
		pts.append(from + dir * k + off)
	return pts


## Ruban tourné vers [param eye] le long de [param points] (éclair, chaîne, regard).
static func ribbon(points: PackedVector3Array, width: float, eye: Vector3,
		fade_ends: bool = true, taper: bool = false) -> ArrayMesh:
	var verts := PackedVector3Array()
	var colors := PackedColorArray()
	var n := points.size()
	for i in n:
		var p := points[i]
		var along := (points[mini(i + 1, n - 1)] - points[maxi(i - 1, 0)]).normalized()
		var side := along.cross((eye - p).normalized()).normalized() * width * 0.5
		if taper: side *= sin(PI * float(i) / maxf(n - 1, 1))
		verts.append(p - side)
		verts.append(p + side)
		var k := float(i) / maxf(n - 1, 1)
		var alpha := sin(PI * k) * 0.6 + 0.4 if fade_ends else 1.0
		colors.append(Color(1, 1, 1, alpha))
		colors.append(Color(1, 1, 1, alpha))
	return _tagged(_strip(verts, colors), "ruban")


## Disque plat (XZ) d'une image peinte entière : le sceau peint remplace les traits calculés.
static func disc(radius: float = 0.85) -> ArrayMesh:
	var key := "disc_%s" % radius
	if not _cache.has(key):
		var plane := PlaneMesh.new()
		plane.size = Vector2.ONE * radius * 2.0
		var mesh := ArrayMesh.new()
		var arrays := plane.get_mesh_arrays()
		var colors := PackedColorArray()
		colors.resize((arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())
		colors.fill(Color.WHITE)
		arrays[Mesh.ARRAY_COLOR] = colors
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		_cache[key] = _tagged(mesh, "sceau")
	return _cache[key]


## Nom de forme posé sur le maillage : [BattleFx] y cherche sa texture peinte ([FxPainted]).
static func form_of(mesh: Mesh) -> String:
	return String(mesh.get_meta("forme", "")) if mesh != null else ""


static func _tagged(mesh: ArrayMesh, form: String) -> ArrayMesh:
	mesh.set_meta("forme", form)
	return mesh


static func _ring_into(st: SurfaceTool, inner: float, outer: float, segments: int) -> void:
	for i in segments:
		var a0 := TAU * i / segments
		var a1 := TAU * (i + 1) / segments
		var q := [Vector3(cos(a0), 0, sin(a0)) * inner, Vector3(cos(a0), 0, sin(a0)) * outer,
			Vector3(cos(a1), 0, sin(a1)) * outer, Vector3(cos(a1), 0, sin(a1)) * inner]
		for idx in [0, 1, 2, 0, 2, 3]:
			st.set_color(Color(1, 1, 1, 0.9))
			st.add_vertex(q[idx])


static func _strip(verts: PackedVector3Array, colors: PackedColorArray) -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_COLOR] = colors
	# Coordonnées de texture : u le long du ruban, v en travers (trait peint couché).
	var uvs := PackedVector2Array()
	var pairs := maxi(verts.size() / 2 - 1, 1)
	for i in verts.size():
		uvs.append(Vector2(float(i / 2) / pairs, float(i % 2)))
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLE_STRIP, arrays)
	return mesh
