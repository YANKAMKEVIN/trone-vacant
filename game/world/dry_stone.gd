class_name DryStone
extends RefCounted
## Pierres sèches de la montagne : murets en galets inégaux, posés rang par rang sans mortier, et
## bordures en arc. Un mur entier est un seul maillage ; chaque pierre a sa taille, son penché et sa
## teinte, tirés d'une graine (le même mur à chaque visite).


## Mur de [param size] = longueur (x), hauteur, épaisseur, pied à y = 0, centré. Le faîte ondule.
## [param coarse] : grosseur des pierres (1 : comme la Cour d'armes ; 1,4 : deux fois moins de pierres).
static func wall(size: Vector3, seed_value: int, tones: Array, coarse: float = 1.0) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var buf := ShapeBuffer.new()
	# Âme sombre : aucun jour entre deux pierres.
	buf.stone(KitShapes._block(Vector3(size.x, size.y * 0.86, size.z * (0.55 if size.y / coarse < 2.0 else 0.4)), 0.02, 0.0, 0.0, 1, -INF, 1),
		Transform3D(Basis(), Vector3(0, size.y * 0.43, 0)), Color(0.16, 0.15, 0.14))
	var courses := maxi(2, roundi(size.y / (0.25 * coarse)))
	var course_h := size.y / courses
	for c in courses:
		var x := -size.x / 2.0 - rng.randf() * 0.25
		while x < size.x / 2.0 - 0.08:
			var length := rng.randf_range(0.3, 0.72) * coarse
			var left := maxf(x, -size.x / 2.0)
			var right := minf(x + length, size.x / 2.0)
			x += length
			if right - left < 0.14:
				continue
			var tall := course_h * rng.randf_range(0.98, 1.22)
			var thick := size.z * rng.randf_range(0.86, 1.06) * maxf(1.0 - 0.05 * c, 0.65)
			var part := KitShapes._block(Vector3(right - left + 0.015, tall, thick), minf(0.11, tall * 0.42),
				0.02, 0.05, rng.randi(), -course_h * (c + 0.5), 2)
			var turn := Basis.from_euler(Vector3(rng.randf_range(-0.05, 0.05), rng.randf_range(-0.05, 0.05),
				rng.randf_range(-0.07, 0.07)))
			buf.stone(part, Transform3D(turn, Vector3((left + right) / 2.0, course_h * (c + 0.5),
				rng.randf_range(-0.035, 0.035))), _tone(tones, rng))
	return buf.mesh()


## Bordure de pierres plates le long du cercle de rayon [param radius], à demi enfoncées.
static func ring(radius: float, count: int, stone: Vector3, seed_value: int, tones: Array) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var buf := ShapeBuffer.new()
	for i in count:
		var angle := TAU * (i + rng.randf_range(-0.08, 0.08)) / count
		var size := Vector3(TAU * radius / count * rng.randf_range(0.88, 0.99), stone.y * rng.randf_range(0.8, 1.2),
			stone.z * rng.randf_range(0.8, 1.15))
		var part := KitShapes._block(size, 0.06, 0.015, 0.03, rng.randi(), -INF, 2)
		var turn := Basis(Vector3.UP, -angle + PI / 2.0 + rng.randf_range(-0.05, 0.05)) \
			* Basis(Vector3.RIGHT, rng.randf_range(-0.05, 0.05))
		buf.stone(part, Transform3D(turn, Vector3(cos(angle) * radius, stone.y * 0.18, sin(angle) * radius)),
			_tone(tones, rng))
	return buf.mesh()


## Pierres isolées : [param spots] = [[x, z, taille], …].
static func loose(spots: Array, seed_value: int, tones: Array) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var buf := ShapeBuffer.new()
	for spot: Array in spots:
		var size := float(spot[2])
		var box := Vector3(size, size * rng.randf_range(0.42, 0.62), size * rng.randf_range(0.65, 0.95))
		var part := KitShapes._block(box, box.y * 0.46, 0.02 * size, 0.1 * size, rng.randi(), -box.y * 0.25, 3)
		buf.stone(part, Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(spot[0], box.y * 0.25, spot[1])),
			_tone(tones, rng))
	return buf.mesh()


static func _tone(tones: Array, rng: RandomNumberGenerator) -> Color:
	return Color(str(tones[rng.randi() % tones.size()])) * rng.randf_range(0.86, 1.08)
