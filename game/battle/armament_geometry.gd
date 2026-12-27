class_name ArmamentGeometry
extends RefCounted
## Maillages finis par matière : tubes effilés, lames à arête et courbes sans texture externe.

## Tons du sabre, posés sur la couleur de l'acier : plat, naissance du biseau, fil, dos.
const FLAT := Color(0.42, 0.44, 0.48)
const BEVEL := Color(0.62, 0.64, 0.68)
const EDGE := Color(1, 1, 1)
const BACK := Color(0.3, 0.31, 0.34)

var _surfaces: Dictionary = {}


func tube(points: Array[Vector3], radii: Array[float], material: String, sides: int = 10) -> void:
	for k in points.size() - 1:
		var axis := (points[k + 1] - points[k]).normalized()
		var x := axis.cross(Vector3.FORWARD).normalized()
		if x.length_squared() < 0.1:
			x = axis.cross(Vector3.RIGHT).normalized()
		var z := axis.cross(x).normalized()
		for i in sides:
			var a := TAU * float(i) / sides
			var b := TAU * float(i + 1) / sides
			var da := x * cos(a) + z * sin(a)
			var db := x * cos(b) + z * sin(b)
			var p := points[k] + da * radii[k]
			var q := points[k] + db * radii[k]
			var r := points[k + 1] + db * radii[k + 1]
			var s := points[k + 1] + da * radii[k + 1]
			_face(material, p, q, r)
			_face(material, p, r, s)
			if k == 0:
				_face(material, points[k], q, p)
			if k == points.size() - 2:
				_face(material, points[k + 1], s, r)


func blade(length: float, width: float, bend: float, at: float = 0.16,
		material: String = "acier") -> void:
	var rings: Array[PackedVector3Array] = []
	for i in 9:
		var t := float(i) / 8.0
		var w := width * (sin(PI * (0.18 + t * 0.82)) if t < 1.0 else 0.008)
		var center := Vector3(bend * t * t, at + length * t, 0)
		rings.append(PackedVector3Array([center + Vector3(-w, 0, 0),
			center + Vector3(0, 0, width * 0.19), center + Vector3(w, 0, 0),
			center + Vector3(0, 0, -width * 0.19)]))
	for i in rings.size() - 1:
		for j in 4:
			var n := (j + 1) % 4
			_face(material, rings[i][j], rings[i][n], rings[i + 1][n])
			_face(material, rings[i][j], rings[i + 1][n], rings[i + 1][j])


func band(y: float, radius: float, height: float = 0.022) -> void:
	tube([Vector3(0, y - height / 2, 0), Vector3(0, y + height / 2, 0)] as Array[Vector3],
		[radius, radius] as Array[float], "laiton", 12)


func grip(y: float, length: float, radius: float, wire: String = "laiton") -> void:
	tube([Vector3(0, y, 0), Vector3(0, y + length, 0)] as Array[Vector3],
		[radius, radius * 0.95] as Array[float], "cuir")
	var points: Array[Vector3] = []
	var radii: Array[float] = []
	for i in 65:
		var t := float(i) / 64
		points.append(Vector3(cos(t * TAU * 7) * radius, y + t * length,
			sin(t * TAU * 7) * radius))
		radii.append(radius * 0.15)
	tube(points, radii, wire, 4)


## Lame de sabre à un tranchant : dos, plat sombre et biseau clair, lisse d'un bout à l'autre [D].
func sabre_blade(length: float, width: float, bend: float, at: float) -> void:
	var rows: Array[PackedVector3Array] = []
	for i in 29:
		var t := float(i) / 28.0
		var w := width * (lerpf(0.72, 1.0, t / 0.72) if t < 0.72
			else sqrt(maxf(1.0 - pow((t - 0.72) / 0.28, 2.0), 0.0004)))
		var c := Vector3(bend * t * t, at + length * t, 0)
		var thick := width * 0.13 * (1.0 - 0.6 * t)
		# Le tranchant suit le côté bombé de la courbe.
		rows.append(PackedVector3Array([c + Vector3(width * 0.62, 0, thick * 0.7),
			c + Vector3(width * 0.62 - w * 1.05, 0, thick), c + Vector3(width * 0.62 - w * 1.6, 0, 0),
			c + Vector3(width * 0.62 - w * 1.05, 0, -thick), c + Vector3(width * 0.62, 0, -thick * 0.7)]))
	var tones: Array[PackedColorArray] = [PackedColorArray([FLAT, BEVEL]), PackedColorArray([BEVEL, EDGE]),
		PackedColorArray([EDGE, BEVEL]), PackedColorArray([BEVEL, FLAT]), PackedColorArray([BACK, BACK])]
	for j in 5:
		_strip("acier_sabre", rows, j, (j + 1) % 5, tones[j])


## Une bande de la lame, normales lissées dans la longueur : aucune facette.
func _strip(material: String, rows: Array[PackedVector3Array], a: int, b: int,
		tint: PackedColorArray) -> void:
	var normals: Array[Vector3] = []
	for i in rows.size():
		var along := rows[mini(i + 1, rows.size() - 1)][b] - rows[maxi(i - 1, 0)][b]
		var across := rows[i][b] - rows[i][a]
		var n := along.cross(across).normalized()
		var out := (rows[i][a] + rows[i][b]) / 2.0 - (rows[i][0] + rows[i][2] + rows[i][4]) / 3.0
		normals.append(-n if n.dot(out) < 0.0 else n)
	var tool := _tool(material)
	for i in rows.size() - 1:
		for corner: Array in [[i, a, 0], [i, b, 1], [i + 1, b, 1], [i, a, 0], [i + 1, b, 1], [i + 1, a, 0]]:
			tool.set_normal(normals[corner[0]])
			tool.set_color(tint[corner[2]])
			tool.add_vertex(rows[corner[0]][corner[1]])


func finish(materials: Dictionary) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	for key: String in _surfaces:
		var tool: SurfaceTool = _surfaces[key]
		tool.set_material(materials[key])
		tool.commit(mesh)
	return mesh


func _tool(material: String) -> SurfaceTool:
	if not _surfaces.has(material):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_surfaces[material] = st
	return _surfaces[material]


func _face(material: String, a: Vector3, b: Vector3, c: Vector3) -> void:
	var tool := _tool(material)
	var normal := (b - a).cross(c - a).normalized()
	for vertex in [a, b, c]:
		tool.set_normal(normal)
		tool.add_vertex(vertex)


func shield(length: float) -> void:
	var rim: Array[Vector3] = []
	var radii: Array[float] = []
	for i in 25:
		var a := TAU * float(i) / 24
		var p := Vector3(cos(a) * length * 0.38, sin(a) * length * 0.5, 0)
		rim.append(p)
		radii.append(0.014)
		if i > 0:
			_face("bois", Vector3(0, 0, 0.07), rim[i - 1], p)
	tube(rim, radii, "laiton", 6)
	tube([Vector3(0, 0, 0.04), Vector3(0, 0, 0.09)] as Array[Vector3],
		[0.085, 0.035] as Array[float], "acier", 12)
