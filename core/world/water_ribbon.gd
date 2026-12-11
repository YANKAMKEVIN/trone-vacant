class_name WaterRibbon
extends RefCounted
## Géométrie de l'eau vive (sections `ruisseaux` et `nappes` d'un lieu), sans le moteur de rendu :
## testable seule. Un ruisseau est un ruban qui suit une courbe (amont → aval) ; une nappe est
## un rectangle d'eau posée (marais, rizière inondée). Les coordonnées de texture sont en
## mètres (UV : x en travers, y le long du courant) pour que le courant défile à la même vitesse
## quelle que soit la longueur ; UV2 est la même chose ramenée à 0..1 (rives, bords).

## Pas d'échantillonnage du ruban, en mètres [D].
const STEP: float = 0.6
## Lissage de la hauteur de l'eau le long du courant (échantillons de part et d'autre) [D].
const SMOOTH: int = 3


## Échantillons (x, y, z) d'un ruisseau : la courbe qui passe par [param points] ([x, z] ou
## [x, z, y]) ; la hauteur des points sans y vient de [param ground] (Callable(x, z) → y)
## augmentée de [param lift]. L'eau ne remonte jamais vers l'aval.
static func samples(points: Array, lift: float, ground: Callable) -> PackedVector3Array:
	var control: Array[Vector3] = []
	var explicit: Array[bool] = []
	for p: Array in points:
		control.append(Vector3(float(p[0]), float(p[2]) if p.size() > 2 else 0.0, float(p[1])))
		explicit.append(p.size() > 2)
	var curve := TrailLayout.catmull_rom(control, STEP)
	var all_explicit := not explicit.has(false)
	var levels := PackedFloat32Array()
	for s in curve:
		levels.append(s.y if all_explicit else float(ground.call(s.x, s.z)) + lift)
	if not all_explicit:
		levels = smoothed(levels, SMOOTH)
	levels = downhill(levels)
	var out := PackedVector3Array()
	for i in curve.size():
		out.append(Vector3(curve[i].x, levels[i], curve[i].z))
	return out


## Moyenne glissante de [param radius] échantillons de part et d'autre.
static func smoothed(levels: PackedFloat32Array, radius: int) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for i in levels.size():
		var total := 0.0
		var count := 0
		for k in range(maxi(0, i - radius), mini(levels.size(), i + radius + 1)):
			total += levels[k]
			count += 1
		out.append(total / count)
	return out


## Chaque niveau au plus égal au précédent : l'eau descend ou reste à plat vers l'aval.
static func downhill(levels: PackedFloat32Array) -> PackedFloat32Array:
	var out := levels.duplicate()
	for i in range(1, out.size()):
		out[i] = minf(out[i], out[i - 1])
	return out


## Ruban de [param width] mètres sur les échantillons : {vertices, uv, uv2, indices}. Deux
## sommets par échantillon (rive gauche, rive droite), deux triangles par tronçon.
static func strip(points: PackedVector3Array, width: float) -> Dictionary:
	var vertices := PackedVector3Array()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var indices := PackedInt32Array()
	if points.size() < 2:
		return {"vertices": vertices, "uv": uv, "uv2": uv2, "indices": indices}
	var half := width / 2.0
	var along := 0.0
	var total := 0.0
	for i in range(1, points.size()):
		total += _flat(points[i]).distance_to(_flat(points[i - 1]))
	for i in points.size():
		if i > 0:
			along += _flat(points[i]).distance_to(_flat(points[i - 1]))
		var ahead := _flat(points[mini(i + 1, points.size() - 1)])
		var behind := _flat(points[maxi(i - 1, 0)])
		var dir := (ahead - behind).normalized()
		var side := Vector3(-dir.y, 0.0, dir.x) * half
		vertices.append(points[i] - side)
		vertices.append(points[i] + side)
		uv.append(Vector2(0.0, along))
		uv.append(Vector2(width, along))
		uv2.append(Vector2(0.0, along / maxf(total, 0.001)))
		uv2.append(Vector2(1.0, along / maxf(total, 0.001)))
		if i > 0:
			var a := (i - 1) * 2
			indices.append_array([a, a + 1, a + 2, a + 1, a + 3, a + 2])
	return {"vertices": vertices, "uv": uv, "uv2": uv2, "indices": indices}


## Nappe : rectangle {centre: [x, z], taille: [largeur, profondeur], y, yaw_deg} découpé en
## cases de [param cell] mètres (pour que la lumière et le brouillard varient dessus).
static func sheet(spec: Dictionary, cell: float = 4.0) -> Dictionary:
	var size: Array = spec.get("taille", [4.0, 4.0])
	var centre: Array = spec.get("centre", [0.0, 0.0])
	var y := float(spec.get("y", 0.0))
	var basis := Basis(Vector3.UP, deg_to_rad(float(spec.get("yaw_deg", 0.0))))
	var w := float(size[0])
	var d := float(size[1])
	var nx := maxi(1, ceili(w / cell))
	var nz := maxi(1, ceili(d / cell))
	var vertices := PackedVector3Array()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var indices := PackedInt32Array()
	for j in nz + 1:
		for i in nx + 1:
			var u := float(i) / nx
			var v := float(j) / nz
			var local := Vector3((u - 0.5) * w, 0.0, (v - 0.5) * d)
			vertices.append(basis * local + Vector3(float(centre[0]), y, float(centre[1])))
			uv.append(Vector2(u * w, v * d))
			uv2.append(Vector2(u, v))
	for j in nz:
		for i in nx:
			var a := j * (nx + 1) + i
			var b := a + nx + 1
			indices.append_array([a, a + 1, b, a + 1, b + 1, b])
	return {"vertices": vertices, "uv": uv, "uv2": uv2, "indices": indices}


static func _flat(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)
