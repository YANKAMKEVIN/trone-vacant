class_name EkondoForms
extends RefCounted
## Profils modelés de la cour : volumes fermés chanfreinés et bois courbes.
## Chaque triangle est orienté dans le sens horaire de Godot, normale vers l'extérieur.


static func _vertex(st: SurfaceTool, p: Vector3, n: Vector3, shade: float) -> void:
	st.set_normal(n)
	st.set_color(Color(shade, shade, shade))
	st.set_uv(Vector2(p.x + p.z, p.y))
	st.add_vertex(p)


static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3,
		n: Vector3, shade: float = 1.0) -> void:
	_vertex(st, a, n, shade)
	if (b - a).cross(c - a).dot(n) > 0:
		_vertex(st, c, n, shade)
		_vertex(st, b, n, shade)
	else:
		_vertex(st, b, n, shade)
		_vertex(st, c, n, shade)


static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3,
		n: Vector3, shade: float) -> void:
	_tri(st, a, b, c, n, shade)
	_tri(st, a, c, d, n, shade)


## Profil XY extrudé en profondeur ; le chanfrein est une vraie bande de géométrie.
static func extrude(profile: PackedVector2Array, depth: float, bevel: float) -> ArrayMesh:
	var polygon := profile.duplicate()
	var area := 0.0
	for i in polygon.size():
		area += polygon[i].cross(polygon[(i + 1) % polygon.size()])
	if area < 0:
		polygon.reverse()
	var offsets := Geometry2D.offset_polygon(polygon, -bevel, Geometry2D.JOIN_MITER)
	var inner := polygon
	if offsets.size() == 1 and offsets[0].size() == polygon.size():
		inner = offsets[0]
	else:
		bevel = 0.0
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var triangles := Geometry2D.triangulate_polygon(inner)
	for side: int in [-1, 1]:
		var z := side * depth / 2.0
		var normal := Vector3(0, 0, side)
		for i in range(0, triangles.size(), 3):
			var a := inner[triangles[i]]
			var b := inner[triangles[i + 1]]
			var c := inner[triangles[i + 2]]
			_tri(st, Vector3(a.x, a.y, z), Vector3(b.x, b.y, z), Vector3(c.x, c.y, z),
				normal, 0.94 if side > 0 else 0.7)
		for i in polygon.size():
			var j := (i + 1) % polygon.size()
			var a := polygon[i]
			var b := polygon[j]
			var edge := b - a
			var outward := Vector3(edge.y, -edge.x, 0).normalized()
			if bevel > 0:
				_quad(st, Vector3(a.x, a.y, z - side * bevel),
					Vector3(b.x, b.y, z - side * bevel), Vector3(inner[j].x, inner[j].y, z),
					Vector3(inner[i].x, inner[i].y, z), (outward + normal).normalized(), 0.88)
			if side > 0:
				_quad(st, Vector3(a.x, a.y, -depth / 2 + bevel),
					Vector3(b.x, b.y, -depth / 2 + bevel), Vector3(b.x, b.y, depth / 2 - bevel),
					Vector3(a.x, a.y, depth / 2 - bevel), outward, 0.78)
	return st.commit()


## Tube effilé sur une ligne courbe : branches, jambes de force et nervures de toiture.
static func tube(points: PackedVector3Array, radius_from: float, radius_to: float,
		segments: int = 10, smooth: bool = false) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: Array[PackedVector3Array] = []
	var frame_x := Vector3.ZERO
	for i in points.size():
		var tangent := (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]).normalized()
		var up := Vector3.RIGHT if absf(tangent.dot(Vector3.UP)) > 0.95 else Vector3.UP
		var projected := frame_x - tangent * frame_x.dot(tangent)
		var x := projected.normalized() if projected.length() > 0.001 else tangent.cross(up).normalized()
		frame_x = x
		var y := tangent.cross(x).normalized()
		var radius := lerpf(radius_from, radius_to, float(i) / (points.size() - 1))
		var ring := PackedVector3Array()
		for j in segments:
			var angle := TAU * j / segments
			ring.append(points[i] + radius * (cos(angle) * x + sin(angle) * y))
		rings.append(ring)
	for i in points.size() - 1:
		for j in segments:
			var next := (j + 1) % segments
			var normal := ((rings[i][j] + rings[i][next]) / 2 - points[i]).normalized()
			if smooth:
				var corners := [rings[i][j], rings[i][next], rings[i + 1][next], rings[i + 1][j]]
				var centres := [points[i], points[i], points[i + 1], points[i + 1]]
				for face: Array in [[0, 1, 2], [0, 2, 3]]:
					var a: Vector3 = corners[face[0]]
					var b: Vector3 = corners[face[1]]
					var c: Vector3 = corners[face[2]]
					if (b - a).cross(c - a).dot(normal) > 0:
						face.reverse()
					for index: int in face:
						_vertex(st, corners[index], (corners[index] - centres[index]).normalized(), 0.88)
			else:
				_quad(st, rings[i][j], rings[i][next], rings[i + 1][next], rings[i + 1][j], normal, 0.88)
	for side in [0, points.size() - 1]:
		var n := (points[0] - points[1]).normalized() if side == 0 else (points[-1] - points[-2]).normalized()
		for j in segments:
			_tri(st, points[side], rings[side][j], rings[side][(j + 1) % segments], n, 0.7)
	return st.commit()


## Même courbure que KitShapes.thatch_roof, sans bruit : les nervures suivent le chaume.
static func roof_point(x: float, z: float, width: float, depth: float, roof: Dictionary) -> Vector3:
	var w := width + 2 * float(roof.debord)
	var d := depth + 2 * float(roof.debord)
	var edge := minf(w / 2 - absf(x), d / 2 - absf(z))
	var t := clampf(edge / (minf(w, d) / 2), 0.0, 1.0)
	var y := float(roof.hauteur) * (1.0 - pow(1.0 - t, 1.7))
	y -= float(roof.retombe) * (1.0 - smoothstep(0.0, 0.22, t)) + 0.04 * (1.0 - t)
	return Vector3(x, y, z)


## Courbe Catmull–Rom, extrémités conservées ; réservée aux volumes organiques.
static func smooth_path(points: PackedVector3Array) -> PackedVector3Array:
	var result := PackedVector3Array()
	for i in points.size() - 1:
		var a := points[maxi(i - 1, 0)]
		var b := points[i]
		var c := points[i + 1]
		var d := points[mini(i + 2, points.size() - 1)]
		for t: float in [0.0, 0.5]:
			result.append(0.5 * (2 * b + (-a + c) * t +
				(2 * a - 5 * b + 4 * c - d) * t * t + (-a + 3 * b - 3 * c + d) * t * t * t))
	result.append(points[-1])
	return result
