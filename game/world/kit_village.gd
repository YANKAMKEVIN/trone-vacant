class_name KitVillage
extends RefCounted
## Bâtisses et objets de village bâtis dans le moteur, sans modèle généré ([KitBuildings] les pose
## avec les autres `batisses`). `taille` = [largeur, profondeur, hauteur].
##
## - `case_ronde` : case de terre ronde, toit conique, porte à encadrement, frise peinte ;
## - `grenier` : grenier à mil ventru sur ses pierres, échelle taillée dans un tronc ;
## - `enclos` : cercle de piquets ouvert sur sa façade (largeur = diamètre) ;
## - `cloture` : piquets inégaux liés de deux perches ; `tas_bois` : bûches empilées ;
## - `mortier` : mortier et son pilon ; `linge` : corde entre deux poteaux, étoffes au vent.
##
## Champs en plus : `motif` (triangles, losanges, chevrons ; aucune frise sans lui, vaut aussi pour
## une `maison`), `couleurs` (frise : fond puis encres), `teinte` (enduit de la bâtisse), `tissus`.

const TYPES: PackedStringArray = ["case_ronde", "grenier", "cloture", "tas_bois", "mortier", "linge", "enclos"]
## Objets légers : ni ombre de contact ni cailloux au pied ([FootingDetail]).
const LIGHT: PackedStringArray = ["cloture", "mortier", "linge", "tas_bois", "enclos"]
const PIGMENTS: Array = ["b99a6e", "7a2f1e", "2e2119"]
const CLOTHS: Array = ["2f3d74", "b27f30", "8a3524", "c4ae88"]
const CLOTH_SHADER: Shader = preload("res://game/world/cloth_sway.gdshader")
## Débord du toit rond, et hauteur du toit pour un mètre de rayon [D].
const EAVE: float = 0.55
const PITCH: float = 0.92
const DOOR := Vector2(0.92, 1.7)
const GRAIN_NORMAL: String = "res://assets/decor/chapitre1/textures/monts_terre_normal.jpg"

static var _paint_material: StandardMaterial3D


static func build(body: StaticBody3D, kind: String, size: Vector3, m: Dictionary, spec: Dictionary) -> void:
	match kind:
		"case_ronde":
			_hut(body, size, m, spec)
		"grenier":
			_granary(body, size, m, spec)
		"cloture":
			_fence(body, size, spec)
		"enclos":
			_pen(body, size)
		"tas_bois":
			_woodpile(body, size)
		"mortier":
			_mortar(body, size, bool(spec.get("sans_pilon", false)))
		"linge":
			_washing(body, size, spec)


static func _hut(body: StaticBody3D, size: Vector3, m: Dictionary, spec: Dictionary) -> void:
	var seed_value := hash(body.name)
	var radius := size.x / 2.0
	KitModeled._add(body, KitRound.wall(radius + 0.09, -0.35, 0.42, 0.02, seed_value + 1, 3),
		Vector3.ZERO, m.pierre_seche)
	KitModeled._add(body, KitRound.wall(radius, 0.3, size.y + 0.1, 0.05, seed_value), Vector3.ZERO,
		tinted(m.terre, spec))
	KitModeled._add(body, KitRound.thatch_cone(radius + EAVE, (radius + EAVE) * PITCH, seed_value),
		Vector3(0, size.y - 0.22, 0), m.chaume)
	var paint := KitPaint.new()
	_doorway(paint, radius)
	if spec.has("motif"):
		var gap := 0.62 / radius
		var top := size.y - 0.38
		_round_frieze(paint, radius, top - 0.42, top, gap, size.y, spec)
	_painted(body, paint)
	_curtain(body, radius, spec)
	_cylinder_collider(body, radius, size.y)


## Porte cintrée : encadrement de terre claire en relief, fond sombre, pierre de seuil.
static func _doorway(paint: KitPaint, radius: float) -> void:
	var front := radius + 0.06
	var half := DOOR.x / 2.0
	var spring := DOOR.y - half
	var inner := door_arch()
	var fill := inner.map(func(p: Vector3) -> Vector3: return p + Vector3.BACK * front)
	paint.face(fill, Color("1b120c"), Vector3.BACK)
	var clay := Color("ab845a")
	for k in inner.size() - 1:
		var a: Vector3 = inner[k]
		var b: Vector3 = inner[k + 1]
		var oa := _widen(a, spring, half)
		var ob := _widen(b, spring, half)
		var near := Vector3.BACK * (front + 0.12)
		var back := Vector3.BACK * (front - 0.3)
		var out := ((oa - a) + (ob - b)).normalized()
		paint.face([a + near, b + near, ob + near, oa + near], clay, Vector3.BACK)
		paint.face([oa + near, ob + near, ob + back, oa + back], clay.darkened(0.15), out)
		paint.face([a + near, b + near, b + back, a + back], clay.darkened(0.45), -out)
	paint.box(Vector3(0, -0.16, front + 0.3), Vector3(1.25, 0.56, 0.6), Color("7a6452"))


## Contour de l'ouverture, du pied gauche au pied droit (z = 0 : le nu du mur).
static func door_arch() -> Array:
	var half := DOOR.x / 2.0
	var spring := DOOR.y - half
	var arch: Array = [Vector3(-half, -0.3, 0)]
	for k in 9:
		var a := PI - PI * k / 8.0
		arch.append(Vector3(cos(a) * half, spring + sin(a) * half, 0))
	arch.append(Vector3(half, -0.3, 0))
	return arch


static func _widen(p: Vector3, spring: float, half: float) -> Vector3:
	if p.y <= spring:
		return p + Vector3(signf(p.x) * 0.16, 0, 0)
	return Vector3(0, spring, 0) + (p - Vector3(0, spring, 0)) * (half + 0.16) / half


## Rideau d'étoffe qui couvre la moitié de la porte.
static func _curtain(body: Node3D, radius: float, spec: Dictionary) -> void:
	var cloths: Array = spec.get("tissus", CLOTHS)
	var color := Color(str(cloths[absi(hash(body.name)) % cloths.size()]))
	var paint := KitPaint.new()
	_hang(paint, Vector3(-0.42, 1.42, radius + 0.13), Vector3(0.52, 0, 0), 1.15, color)
	_cloth(body, paint)


static func _round_frieze(paint: KitPaint, radius: float, from: float, to: float, gap: float,
		tall: float, spec: Dictionary) -> void:
	var t := ((from + to) / 2.0 - 0.3) / maxf(tall - 0.2, 0.1)
	var r := KitRound.radius_at(radius, 0.05, t) + 0.045
	var path := func(u: float) -> Array:
		var out := KitRound.direction(lerpf(gap, TAU - gap, u))
		return [out * r, out]
	paint.frieze(path, maxi(12, roundi(TAU * radius / 0.42)), from, to, str(spec.motif), pigments(spec))


## Frise des quatre murs d'une `maison`, sous le toit ([param size] : largeur, hauteur, profondeur).
static func house_frieze(body: Node3D, size: Vector3, spec: Dictionary) -> void:
	var paint := KitPaint.new()
	var top := size.y - 0.16
	for side in 4:
		var out := KitRound.direction(side * PI / 2.0)
		var along := Vector3.UP.cross(out)
		var deep := (size.z if side % 2 == 0 else size.x) / 2.0
		var wide := (size.x if side % 2 == 0 else size.z) / 2.0 - 0.14
		var path := func(u: float) -> Array:
			var s := u * 2.0 - 1.0
			return [out * (deep + 0.03 + 0.03 * (1.0 - s * s)) + along * s * wide, out]
		paint.frieze(path, maxi(4, roundi(wide * 2.0 / 0.42)), top - 0.44, top, str(spec.motif), pigments(spec))
	_painted(body, paint)


static func _granary(body: StaticBody3D, size: Vector3, m: Dictionary, spec: Dictionary) -> void:
	var seed_value := hash(body.name)
	var radius := size.x / 2.0
	var lift := 0.5
	# Les cinq pierres d'appui en un seul maillage : un appel de dessin.
	var stones := SurfaceTool.new()
	for i in 5:
		var at := KitRound.direction(TAU * i / 5.0) * radius * 0.62 + Vector3.UP * 0.2
		stones.append_from(KitShapes.block(Vector3(0.36, 0.62, 0.36), 0.12, 0.03, 0.05, seed_value + i,
			-0.2, 2), 0, Transform3D(Basis(Vector3.UP, i * 1.3), at))
	KitModeled._add(body, stones.commit(), Vector3.ZERO, m.roche)
	KitModeled._add(body, KitRound.wall(radius * 0.8, lift, size.y, -0.22, seed_value), Vector3.ZERO,
		tinted(m.terre, spec))
	KitModeled._add(body, KitRound.thatch_cone(radius + 0.38, (radius + 0.38) * 1.15, seed_value),
		Vector3(0, size.y - 0.16, 0), m.chaume)
	var paint := KitPaint.new()
	var wood := Color("5a4130")
	for i in 8:
		var x := (float(i) / 7.0 - 0.5) * radius * 1.7
		var z := sqrt(maxf(radius * radius * 0.86 - x * x, 0.04))
		paint.pole(Vector3(x, lift - 0.03, -z), Vector3(x, lift - 0.03, z), 0.055, wood, wood.lightened(0.25))
	# Trappe sous le toit, et le tronc à encoches qui y mène.
	paint.box(Vector3(0, size.y - 0.62, radius * 0.97), Vector3(0.5, 0.5, 0.12), wood)
	paint.box(Vector3(0, size.y - 0.62, radius * 0.97 + 0.06), Vector3(0.36, 0.36, 0.06), wood.darkened(0.5))
	var foot := Vector3(0.12, 0.0, radius + 0.75)
	var head := Vector3(0.0, size.y - 0.75, radius * 0.99 + 0.08)
	paint.pole(foot, head, 0.075, wood.lightened(0.1), wood.lightened(0.3), 0.8)
	for k in 5:
		paint.box(foot.lerp(head, 0.15 + 0.17 * k) + Vector3(0, 0.03, 0.05), Vector3(0.3, 0.05, 0.1), wood)
	if spec.has("motif"):
		var path := func(u: float) -> Array:
			var out := KitRound.direction(lerpf(0.42, TAU - 0.42, u))
			return [out * (radius * 0.96 + 0.05), out]
		var middle := lerpf(lift, size.y, 0.62)
		paint.frieze(path, maxi(10, roundi(TAU * radius / 0.36)), middle - 0.2, middle + 0.2,
			str(spec.motif), pigments(spec))
	_painted(body, paint)
	_cylinder_collider(body, radius, size.y)


static func _fence(body: StaticBody3D, size: Vector3, _spec: Dictionary) -> void:
	var paint := KitPaint.new()
	_stakes(paint, _rng(body), Transform3D.IDENTITY, size)
	_painted(body, paint)
	KitBuildings._collider(body, Vector3(size.x, size.y, 0.25), size.y / 2.0)


## Un pan de piquets de [param size] posé par [param at].
static func _stakes(paint: KitPaint, rng: RandomNumberGenerator, at: Transform3D, size: Vector3) -> void:
	var wood := Color("7a5a3e")
	var count := maxi(2, roundi(size.x / 0.24))
	for i in count + 1:
		var x := (float(i) / count - 0.5) * size.x
		var top := Vector3(x + rng.randf_range(-0.06, 0.06), size.y * rng.randf_range(0.78, 1.12),
			rng.randf_range(-0.05, 0.05))
		paint.pole(at * Vector3(x, -0.25, 0), at * top, rng.randf_range(0.03, 0.05),
			wood.darkened(rng.randf() * 0.3), wood.lightened(0.35), 0.7)
	for h: float in [0.35, 0.75]:
		paint.pole(at * Vector3(-size.x / 2.0, size.y * h, 0.055),
			at * Vector3(size.x / 2.0, size.y * (h + 0.04), 0.055), 0.03, wood.darkened(0.2), wood)


## Enclos à bêtes : huit pans, celui de la façade reste ouvert ; un seul maillage.
static func _pen(body: StaticBody3D, size: Vector3) -> void:
	var paint := KitPaint.new()
	var rng := _rng(body)
	var radius := size.x / 2.0
	var side := 2.0 * radius * tan(PI / 8.0)
	for k in range(1, 8):
		var turn := Basis(Vector3.UP, TAU * k / 8.0)
		var at := Transform3D(turn, turn * Vector3(0, 0, radius))
		_stakes(paint, rng, at, Vector3(side, size.y, 0.1))
		KitBuildings._collider(body, Vector3(side, size.y, 0.25), size.y / 2.0)
		var collider := body.get_child(-1) as CollisionShape3D
		collider.position += at.origin
		collider.rotation.y = TAU * k / 8.0
	_painted(body, paint)


static func _woodpile(body: StaticBody3D, size: Vector3) -> void:
	var rng := _rng(body)
	var paint := KitPaint.new()
	var r := 0.085
	var rows := maxi(1, int(size.y / (r * 1.75)))
	var wide := maxi(2, int(size.x / (r * 2.05)))
	for row in rows:
		for i in wide - row:
			var x := (float(i) - float(wide - row - 1) / 2.0) * r * 2.05
			var y := r + row * r * 1.75
			var shift := rng.randf_range(-0.07, 0.07)
			var bark := Color("6b4c36").darkened(rng.randf() * 0.35)
			var drift := rng.randf_range(-0.035, 0.035)
			paint.log_end_to_end(Vector3(x, y, shift - size.z / 2.0),
				Vector3(x + drift, y, shift + size.z / 2.0), r * rng.randf_range(0.82, 1.1), bark,
				Color("a67a4c").darkened(rng.randf() * 0.3), rng.randf() * TAU)
	_painted(body, paint)
	KitBuildings._collider(body, Vector3(size.x, size.y, size.z), size.y / 2.0)


static func _mortar(body: StaticBody3D, size: Vector3, bare: bool = false) -> void:
	var paint := KitPaint.new()
	var wood := Color("6a4730")
	var r := size.x / 2.0
	var profile: Array = [[0.0, r * 0.85], [0.18, r * 0.62], [0.4, r * 0.72], [1.0, r]]
	for k in profile.size() - 1:
		for i in 10:
			var a := KitRound.direction(TAU * i / 10.0)
			var b := KitRound.direction(TAU * (i + 1) / 10.0)
			var low := Vector3.UP * float(profile[k][0]) * size.y
			var high := Vector3.UP * float(profile[k + 1][0]) * size.y
			paint.face([a * profile[k][1] + low, b * profile[k][1] + low, b * profile[k + 1][1] + high,
				a * profile[k + 1][1] + high], wood.darkened(0.1 * (i % 2)), a + b)
	var rim: Array = []
	for i in 10:
		rim.append(KitRound.direction(TAU * i / 10.0) * r * 0.8 + Vector3.UP * size.y * 0.97)
	paint.face(rim, Color("b8965c"), Vector3.UP)
	if not bare:  # sinon, ce sont les pileuses qui tiennent leurs pilons ([HeldPestle])
		paint.pole(Vector3(0.03, size.y * 0.8, 0), Vector3(r * 1.1, size.y + 0.85, 0.1), 0.045,
			wood.lightened(0.15), wood.lightened(0.35), 1.25)
	_painted(body, paint)
	_cylinder_collider(body, r, size.y)


static func _washing(body: StaticBody3D, size: Vector3, spec: Dictionary) -> void:
	var rng := _rng(body)
	var wood := Color("5f4633")
	var frame := KitPaint.new()
	var half := size.x / 2.0
	for side: float in [-1.0, 1.0]:
		frame.pole(Vector3(side * half, -0.3, 0), Vector3(side * (half + 0.08), size.y, 0), 0.05, wood,
			wood.lightened(0.3), 0.8)
	var rope := func(u: float) -> Vector3:
		return Vector3((u * 2.0 - 1.0) * half, size.y - 0.08 - 0.22 * sin(PI * u), 0)
	for k in 6:
		frame.pole(rope.call(k / 6.0), rope.call((k + 1) / 6.0), 0.012, Color("b79b6c"), Color("b79b6c"))
	_painted(body, frame)
	var cloth := KitPaint.new()
	var colors: Array = spec.get("tissus", CLOTHS)
	var u := 0.07
	var index := 0
	while u < 0.86:
		var wide := rng.randf_range(0.7, 1.15) / size.x
		var start: Vector3 = rope.call(u)
		var end: Vector3 = rope.call(minf(u + wide, 0.95))
		_hang(cloth, start, end - start, rng.randf_range(0.8, 1.35), Color(str(colors[index % colors.size()])))
		u += wide + 0.05
		index += 1
	_cloth(body, cloth)


## Étoffe pendue à [param at] le long de [param edge], haute de [param drop], une bande claire au bas.
static func _hang(paint: KitPaint, at: Vector3, edge: Vector3, drop: float, color: Color) -> void:
	var columns := 4
	var rows := 5
	for j in rows:
		for i in columns:
			var corners: Array = []
			var weights: Array = []
			for c: Vector2i in [Vector2i(i, j), Vector2i(i + 1, j), Vector2i(i + 1, j + 1), Vector2i(i, j + 1)]:
				var fall := float(c.y) / rows
				var fold := 0.04 * sin(float(c.x) * 2.4) * (0.4 + fall)
				corners.append(at + edge * (float(c.x) / columns) + Vector3.DOWN * drop * fall
					+ Vector3.BACK * fold)
				weights.append(fall * fall)
			var tone := color.lightened(0.45) if j == rows - 1 else color
			paint.face(corners, tone, Vector3.BACK, weights)


static func pigments(spec: Dictionary) -> Array:
	return (spec.get("couleurs", PIGMENTS) as Array).map(func(c: Variant) -> Color: return Color(str(c)))


## Enduit du mur à la `teinte` de la bâtisse (le matériau partagé reste intact).
static func tinted(material: Material, spec: Dictionary) -> Material:
	var base := material as StandardMaterial3D
	if base == null or not spec.has("teinte"):
		return material
	var copy := base.duplicate() as StandardMaterial3D
	copy.albedo_color = copy.albedo_color * Color(str(spec.teinte))
	return copy


static func _painted(body: Node3D, paint: KitPaint) -> void:
	KitModeled._add(body, paint.mesh(), Vector3.ZERO, paint_material())


## Matière partagée des pièces peintes : la couleur vient des sommets ; le grain (taches et relief
## de l'enduit) vient de la terre du dépôt, projetée, pour que rien ne soit lisse comme du plastique.
static func paint_material() -> StandardMaterial3D:
	if _paint_material != null:
		return _paint_material
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.albedo_texture = _grain()
	material.normal_enabled = ResourceLoader.exists(GRAIN_NORMAL)
	if material.normal_enabled:
		material.normal_texture = load(GRAIN_NORMAL)
		material.normal_scale = 1.3
	material.uv1_triplanar = true
	material.uv1_scale = Vector3.ONE * 0.9
	material.roughness = 0.95
	material.metallic_specular = 0.2
	_paint_material = material
	return material


## Taches claires et sombres en boucle (0,84 à 1), calculées une fois.
static func _grain() -> ImageTexture:
	var noise := FastNoiseLite.new()
	noise.seed = 9
	noise.frequency = 0.11
	noise.fractal_octaves = 4
	var image := noise.get_seamless_image(128, 128)
	image.convert(Image.FORMAT_RGB8)
	for y in 128:
		for x in 128:
			var tone := lerpf(0.84, 1.0, smoothstep(0.25, 0.75, image.get_pixel(x, y).r))
			image.set_pixel(x, y, Color(tone, tone * 0.985, tone * 0.96))
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)


static func _cloth(body: Node3D, paint: KitPaint) -> void:
	var material := ShaderMaterial.new()
	material.shader = CLOTH_SHADER
	KitModeled._add(body, paint.mesh(), Vector3.ZERO, material)


static func _cylinder_collider(body: StaticBody3D, radius: float, height: float) -> void:
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = height / 2.0
	body.add_child(collider)


static func _rng(body: Node3D) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(body.name)
	return rng
