class_name SkirtLayout
extends RefCounted
## Répartition d'une jupe en chaînes d'os de tissu ([SecondaryMotion]) : secteurs autour de l'axe
## des hanches, os placés au milieu des sommets de chaque secteur, poids des sommets partagés entre
## le corps (haut cousu, une part des jambes gardée en bas) et les os de tissu. Calcul pur sur les
## tableaux du maillage : testable sans écran.

## Os ajoutés : [{name, parent, pos}] (pos dans l'espace du squelette, au repos).
var new_bones: Array[Dictionary] = []
## Os et poids de chaque sommet après répartition (même nombre par sommet qu'avant).
var out_bones: PackedInt32Array
var out_weights: PackedFloat32Array

var _top: float
var _bottom: float
var _joints: int
var _influence: float
var _start: float
var _sectors: Array[float] = []
var _width: float
var _axis: Vector2
var _flesh: float
## Segments des jambes au repos ([a, b] : cuisses et tibias) : la peau nue n'est jamais du tissu.
var legs: Array = []


func _init(spec: Dictionary, height: float, hips: Vector3) -> void:
	_top = float(spec.get("haut", 0.5)) * height
	_bottom = float(spec.get("bas", 0.3)) * height
	_joints = maxi(1, int(spec.get("os", 2)))
	_influence = clampf(float(spec.get("influence", 0.7)), 0.0, 1.0)
	_start = clampf(float(spec.get("debut", 0.2)), 0.0, 0.95)
	for s in spec.get("secteurs", []):
		_sectors.append(float(s))
	_width = maxf(float(spec.get("largeur", 60.0)), 1.0)
	_axis = Vector2(hips.x, hips.z)
	_flesh = maxf(float(spec.get("chair", 0.0)), 0.0)


## Vrai si [param v] est sur la jambe elle-même (plus près de l'axe d'une cuisse ou d'un tibia que
## [code]chair[/code]) : la peau suit la jambe, seul le tissu autour devient mobile.
func on_leg(v: Vector3) -> bool:
	for segment: Array in legs:
		var a: Vector3 = segment[0]
		var b: Vector3 = segment[1]
		var t := clampf((v - a).dot(b - a) / maxf((b - a).length_squared(), 1e-8), 0.0, 1.0)
		if v.distance_to(a.lerp(b, t)) < _flesh:
			return true
	return false


## Angle du sommet autour de l'axe des hanches : 0° devant (+z), 90° à gauche du personnage (+x).
func angle_of(v: Vector3) -> float:
	return fposmod(rad_to_deg(atan2(v.x - _axis.x, v.z - _axis.y)), 360.0)


## Part de chaque secteur pour l'angle [param deg] (somme 1, ou vide hors de tout secteur).
func sector_shares(deg: float) -> PackedFloat32Array:
	var shares := PackedFloat32Array()
	shares.resize(_sectors.size())
	var total := 0.0
	for s in _sectors.size():
		var gap := absf(fposmod(deg - _sectors[s] + 180.0, 360.0) - 180.0)
		shares[s] = maxf(0.0, 1.0 - gap / _width)
		total += shares[s]
	if total > 0.0:
		for s in shares.size():
			shares[s] /= total
	return shares


## Part du tissu à la hauteur [param y] : nulle en haut de la zone (cousu), [code]influence[/code]
## à l'ourlet, montée douce entre les deux.
func cloth_share(y: float) -> float:
	if y > _top or y < _bottom - 0.02:
		return 0.0
	var t := clampf((_top - y) / maxf(_top - _bottom, 1e-4), 0.0, 1.0)
	return _influence * smoothstep(_start, 1.0, t)


## Calcule les chaînes (noms d'os, de la racine au bout) et les nouveaux poids. Les os ajoutés
## prennent les numéros de liaison à partir de [param bind_count].
func chains(verts: PackedVector3Array, bones: PackedInt32Array, weights: PackedFloat32Array,
		per: int, body_binds: Dictionary, bind_count: int) -> Array:
	out_bones = bones.duplicate()
	out_weights = weights.duplicate()
	var cloth := PackedInt32Array()
	for i in verts.size():
		var v := verts[i]
		if v.y > _top or v.y < _bottom - 0.02 or on_leg(v):
			continue
		var best := 0
		for k in range(1, per):
			if weights[i * per + k] > weights[i * per + best]:
				best = k
		if body_binds.has(bones[i * per + best]):
			cloth.append(i)
	var result: Array = []
	if cloth.is_empty():
		return result
	var first_bind := bind_count
	for s in _sectors.size():
		var names: Array[String] = []
		for j in _joints + 1:
			var bone_name := "tissu_%d_%d" % [s, j]
			names.append(bone_name)
			new_bones.append({"name": bone_name, "parent": SecondaryMotion.HIPS if j == 0 else names[j - 1],
				"pos": _joint_position(verts, cloth, s, j)})
		result.append(names)
	for i in cloth:
		_spread(i, verts[i], per, first_bind)
	return result


## Os et poids encodés comme le tampon de peau du moteur : par sommet, les os en entiers de
## 16 bits puis les poids normalisés sur 16 bits (somme 65535).
func skin_bytes(per: int) -> PackedByteArray:
	var count := out_bones.size() / per
	var bytes := PackedByteArray()
	bytes.resize(count * per * 4)
	for i in count:
		var base := i * per * 4
		var left := 65535
		var heaviest := 0
		for k in per:
			bytes.encode_u16(base + k * 2, out_bones[i * per + k])
			if out_weights[i * per + k] > out_weights[i * per + heaviest]:
				heaviest = k
		var encoded := PackedInt32Array()
		encoded.resize(per)
		for k in per:
			encoded[k] = int(roundf(clampf(out_weights[i * per + k], 0.0, 1.0) * 65535.0))
			left -= encoded[k]
		encoded[heaviest] = clampi(encoded[heaviest] + left, 0, 65535)
		for k in per:
			bytes.encode_u16(base + per * 2 + k * 2, encoded[k])
	return bytes


func _joint_position(verts: PackedVector3Array, cloth: PackedInt32Array, sector: int, joint: int) -> Vector3:
	var y := lerpf(_top, _bottom, float(joint) / _joints)
	var band := (_top - _bottom) / _joints * 0.6
	var sum := Vector3.ZERO
	var count := 0.0
	for i in cloth:
		var v := verts[i]
		if absf(v.y - y) > band:
			continue
		var share := sector_shares(angle_of(v))[sector]
		if share > 0.6:
			sum += Vector3(v.x, 0, v.z) * share
			count += share
	var dir := deg_to_rad(_sectors[sector])
	var fallback := Vector3(_axis.x + sin(dir) * 0.1, 0, _axis.y + cos(dir) * 0.1)
	var at := sum / count if count > 0.0 else fallback
	return Vector3(at.x, y, at.z)


## Le sommet [param i] donne [method cloth_share] de son poids aux os de son secteur, répartis le
## long de la chaîne ; on garde les [param per] plus lourds.
func _spread(i: int, v: Vector3, per: int, first_bind: int) -> void:
	var share := cloth_share(v.y)
	var sectors := sector_shares(angle_of(v))
	if share <= 0.0 or sectors.is_empty():
		return
	var pool := {}
	for k in per:
		var w := out_weights[i * per + k] * (1.0 - share)
		if w > 0.0:
			pool[out_bones[i * per + k]] = float(pool.get(out_bones[i * per + k], 0.0)) + w
	var along := clampf((_top - v.y) / maxf(_top - _bottom, 1e-4), 0.0, 1.0) * _joints - 0.5
	var lower := clampi(floori(along), 0, _joints - 1)
	var upper := mini(lower + 1, _joints - 1)
	var frac := clampf(along - floorf(along), 0.0, 1.0) if lower != upper else 0.0
	for s in sectors.size():
		if sectors[s] <= 0.0:
			continue
		var base := first_bind + s * (_joints + 1)
		pool[base + lower] = float(pool.get(base + lower, 0.0)) + share * sectors[s] * (1.0 - frac)
		if frac > 0.0:
			pool[base + upper] = float(pool.get(base + upper, 0.0)) + share * sectors[s] * frac
	var keys := pool.keys()
	keys.sort_custom(func(a: int, b: int) -> bool: return float(pool[a]) > float(pool[b]))
	var total := 0.0
	for k in mini(per, keys.size()):
		total += float(pool[keys[k]])
	for k in per:
		var has := k < keys.size()
		out_bones[i * per + k] = int(keys[k]) if has else 0
		out_weights[i * per + k] = float(pool[keys[k]]) / total if has and total > 0.0 else 0.0
