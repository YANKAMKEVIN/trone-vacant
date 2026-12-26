class_name ShapeBuffer
extends RefCounted
## Maillage à une surface construit sommet par sommet, avec tangentes (relief) et couleurs :
## tubes à matière déroulée, tournages, pierres arrondies. Sert aux objets modelés dans le moteur
## ([PineMesh], [RopeDummyMesh], [DryStone]).

var verts := PackedVector3Array()
var normals := PackedVector3Array()
var tangents := PackedFloat32Array()
var colors := PackedColorArray()
var uvs := PackedVector2Array()
var indices := PackedInt32Array()


func add(p: Vector3, n: Vector3, along: Vector3, color: Color, uv: Vector2) -> void:
	verts.append(p)
	normals.append(n)
	tangents.append_array([along.x, along.y, along.z, 1.0])
	colors.append(color)
	uvs.append(uv)


func mesh() -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TANGENT] = tangents
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return result


## Relie deux anneaux consécutifs de [param side] + 1 sommets commencés en [param first] (faces horaires vues du
## dehors, comme partout dans Godot : sinon le moteur retourne la normale et l'ombre passe du mauvais côté).
func _band(first: int, side: int) -> void:
	for j in side:
		var a := first + j
		var b := a + side + 1
		indices.append_array([a, b, a + 1, a + 1, b, b + 1])


## Tube de rayon [param radii] (un par point) le long de [param path]. La matière est déroulée :
## u fait le tour, v suit la longueur, et v avance comme u à chaque rayon ([param tile] mètres par tuile
## au pied, plus serré là où la branche est fine) : l'écorce n'est étirée dans aucun sens.
## [param gnarl] : bosses du tronc (part du rayon).
func tube(path: PackedVector3Array, radii: PackedFloat32Array, side: int, tile: float,
		color: Color, gnarl: float = 0.0, seed_value: int = 0) -> void:
	var turns := maxi(1, roundi(TAU * radii[0] / tile))
	var v := 0.0
	var x := Vector3.ZERO
	var first := verts.size()
	for i in path.size():
		var tangent := (path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)]).normalized()
		var guide := x if x != Vector3.ZERO else (Vector3.RIGHT if absf(tangent.y) > 0.8 else Vector3.UP)
		x = (guide - tangent * guide.dot(tangent)).normalized()
		var y := tangent.cross(x)
		var radius := radii[i]
		if i > 0:
			var middle := maxf((radius + radii[i - 1]) * 0.5, 0.03)
			v -= path[i].distance_to(path[i - 1]) * turns / (TAU * middle)
		for j in side + 1:
			var angle := TAU * (j % side) / side
			var out := x * cos(angle) + y * sin(angle)
			var bump := 1.0 + gnarl * (sin(angle * 3.0 + i * 0.9 + seed_value) * 0.6
				+ sin(angle * 5.0 - i * 1.3) * 0.4)
			add(path[i] + out * radius * bump, out, y * cos(angle) - x * sin(angle), color,
				Vector2(float(j) / side * turns, v))
	for i in path.size() - 1:
		_band(first + i * (side + 1), side)


## Forme tournée autour de l'axe vertical en [param at] : [param profile] = points (rayon, hauteur)
## du bas vers le haut, [param tones] une couleur par point.
func lathe(profile: PackedVector2Array, tones: PackedColorArray, side: int, at: Vector3,
		tile: float) -> void:
	var first := verts.size()
	for i in profile.size():
		var before := profile[maxi(i - 1, 0)]
		var after := profile[mini(i + 1, profile.size() - 1)]
		var slope := (after - before).normalized()
		for j in side + 1:
			var angle := TAU * (j % side) / side
			var out := Vector3(cos(angle), 0, sin(angle))
			add(at + out * profile[i].x + Vector3.UP * profile[i].y,
				(out * slope.y - Vector3.UP * slope.x).normalized(), Vector3(-sin(angle), 0, cos(angle)),
				tones[i], Vector2(float(j) / side * roundf(maxf(1.0, TAU * profile[i].x / tile)),
				-profile[i].y / tile))
	for i in profile.size() - 1:
		for j in side:
			var a := first + i * (side + 1) + j
			var b := a + side + 1
			indices.append_array([a, a + 1, b, a + 1, b + 1, b])


## Ajoute [param part] ([KitShapes].Buf) tournée et posée par [param xf], teintée de [param tint].
func stone(part: KitShapes.Buf, xf: Transform3D, tint: Color) -> void:
	var offset := verts.size()
	for i in part.verts.size():
		var n := (xf.basis * part.normals[i]).normalized()
		var p := xf * part.verts[i]
		add(p, n, n.cross(Vector3.UP if absf(n.y) < 0.9 else Vector3.RIGHT).normalized(),
			Color(part.colors[i].r * tint.r, part.colors[i].g * tint.g, part.colors[i].b * tint.b), Vector2(p.x + p.z, p.y))
	for k in part.indices:
		indices.append(k + offset)
