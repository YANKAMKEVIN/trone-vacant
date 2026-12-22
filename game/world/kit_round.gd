class_name KitRound
extends RefCounted
## Formes rondes du décor de village ([KitVillage]) : mur de terre tourné, un peu ventru, et toit de
## chaume conique à étages. Même principe que [KitShapes] : calculées à la taille demandée, bruit
## tiré du nom, occlusion dans les couleurs de sommet.

const SEGMENTS: int = 28
const ROOF_SEGMENTS: int = 36
## Étages du chaume, du bord au faîte.
const TIERS: int = 4


## Mur rond : pied à y = [param from], haut à [param to]. [param taper] : part du rayon perdue du bas
## vers le haut (négative : le mur s'évase, comme un grenier).
static func wall(radius: float, from: float, to: float, taper: float, seed_value: int,
		rows: int = 8) -> ArrayMesh:
	var noise := KitShapes._noise(seed_value, 1.6)
	var buf := KitShapes.Buf.new()
	for j in rows + 1:
		var t := float(j) / rows
		var y := lerpf(from, to, t)
		for i in SEGMENTS + 1:
			var out := direction(TAU * float(i % SEGMENTS) / SEGMENTS)
			var r := radius_at(radius, taper, t)
			r += 0.03 * noise.get_noise_3dv(Vector3(out.x, y, out.z) * 2.0)
			buf.add(out * r + Vector3.UP * y, (out + Vector3.UP * taper * 0.3).normalized(),
				KitShapes._foot(y), Vector2(float(i) / SEGMENTS, t))
	_bands(buf, 0, rows, SEGMENTS + 1)
	return buf.mesh()


## Rayon du mur à la part [param t] de sa hauteur : ventre léger au premier tiers.
static func radius_at(radius: float, taper: float, t: float) -> float:
	return radius * (1.0 - taper * t + 0.03 * sin(PI * minf(t * 1.3, 1.0)))


## Toit de chaume conique : [param radius] au bord, [param height] au faîte, bord du bas à y = 0.
## Chaque étage déborde sur le suivant, le bord est inégal comme une paille coupée à la main.
static func thatch_cone(radius: float, height: float, seed_value: int) -> ArrayMesh:
	var noise := KitShapes._noise(seed_value + 3, 3.4)
	var buf := KitShapes.Buf.new()
	# Du dessous vers le faîte : [rayon, hauteur, clarté].
	var profile: Array[Vector3] = [Vector3(radius * 0.72, height * 0.1, 0.28),
		Vector3(radius * 0.985, -0.03, 0.4)]
	for k in TIERS:
		var low := float(k) / TIERS
		var high := float(k + 1) / TIERS
		profile.append(Vector3(radius * _slope(low) + (0.09 if k > 0 else 0.0), height * low, 0.95))
		profile.append(Vector3(radius * _slope(lerpf(low, high, 0.55)) + 0.05,
			height * lerpf(low, high, 0.55), 1.0))
		profile.append(Vector3(radius * _slope(high) + 0.01, height * high + 0.02, 0.62))
	# Touffe liée au sommet.
	profile.append(Vector3(0.1, height * 1.03, 0.7))
	profile.append(Vector3(0.17, height * 1.03 + 0.28, 1.0))
	profile.append(Vector3(0.01, height * 1.03 + 0.34, 0.9))
	for ring in profile.size():
		var at := profile[ring]
		for i in ROOF_SEGMENTS + 1:
			var out := direction(TAU * float(i % ROOF_SEGMENTS) / ROOF_SEGMENTS)
			var ragged := noise.get_noise_3dv(out * 5.0 + Vector3.UP * at.y * 3.0)
			var r := maxf(at.x * (1.0 + 0.035 * ragged), 0.01)
			var y := at.y + (0.07 * ragged if ring < 4 or ring % 3 == 2 else 0.02 * ragged)
			buf.add(out * r + Vector3.UP * y, Vector3.UP, at.z, Vector2(float(i), at.y))
	_bands(buf, 0, profile.size() - 1, ROOF_SEGMENTS + 1)
	return KitShapes._smooth(buf.mesh())


## Pente du cône, un peu creusée vers le haut : 1 au bord, 0 au faîte.
static func _slope(t: float) -> float:
	return (1.0 - t) ** 1.12


## Direction du tour, à partir de la façade (+z).
static func direction(angle: float) -> Vector3:
	return Vector3(sin(angle), 0.0, cos(angle))


## Bandes de triangles entre des anneaux de [param across] sommets, faces vers le dehors.
static func _bands(buf: KitShapes.Buf, first: int, bands: int, across: int) -> void:
	for j in bands:
		for i in across - 1:
			var a := first + j * across + i
			var b := a + across
			buf.indices.append_array(PackedInt32Array([a, b, a + 1, a + 1, b, b + 1]))
