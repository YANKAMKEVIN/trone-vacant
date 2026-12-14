class_name KitShapes
extends RefCounted
## Formes du décor courant ([KitBuildings]) : blocs aux arêtes arrondies et aux faces bombées,
## toit de chaume en croupe qui retombe aux avant-toits, rochers à facettes, murets en pierres
## appareillées. Rien n'est généré : tout est calculé ici, à la taille demandée, avec un bruit
## tiré du nom de la bâtisse (la même à chaque visite).
##
## Lumière « cuite » dans les sommets (couleur de sommet = occlusion ambiante) : le pied des murs
## s'assombrit là où ils entrent dans le sol, le dessous du chaume et les joints entre pierres
## aussi. Aucune lumière en jeu pour cela : une couleur de sommet est lue gratuitement. Le
## matériau doit avoir `vertex_color_use_as_albedo` ([KitBuildings.materials_for]).

## Obscurité maximale du pied d'un mur au ras du sol [D].
const FOOT_DARK: float = 0.5
## Hauteur sur laquelle le pied d'un mur s'éclaircit, en mètres [D].
const FOOT_RISE: float = 0.9


## Maillage en cours : sommets, normales, couleurs (lumière cuite), UV, indices.
class Buf:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()

	func add(p: Vector3, n: Vector3, ao: float, uv: Vector2) -> void:
		verts.append(p)
		normals.append(n)
		colors.append(Color(ao, ao, ao))
		uvs.append(uv)

	## Grille [param rows] × [param rows] commencée au sommet [param first] ; [param up] : face
	## visible dans le sens (t, b) -> t croisé b.
	func grid(first: int, rows: int, outward: bool) -> void:
		for j in rows - 1:
			for i in rows - 1:
				var a := first + j * rows + i
				var quad: Array[int] = [a, a + rows, a + 1, a + 1, a + rows, a + rows + 1]
				if not outward:
					quad.reverse()
				indices.append_array(PackedInt32Array(quad))

	func append(other: Buf, at: Vector3) -> void:
		var offset := verts.size()
		for v in other.verts:
			verts.append(v + at)
		normals.append_array(other.normals)
		colors.append_array(other.colors)
		uvs.append_array(other.uvs)
		for k in other.indices:
			indices.append(k + offset)

	func mesh() -> ArrayMesh:
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_NORMAL] = normals
		arrays[Mesh.ARRAY_COLOR] = colors
		arrays[Mesh.ARRAY_TEX_UV] = uvs
		arrays[Mesh.ARRAY_INDEX] = indices
		var result := ArrayMesh.new()
		result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		return result


## Faces d'un bloc : normale, axe horizontal de la grille, axe vertical (tangent × bitangent =
## normale).
const FACES := [
	[Vector3.RIGHT, Vector3.UP, Vector3.BACK],
	[Vector3.LEFT, Vector3.UP, Vector3.FORWARD],
	[Vector3.UP, Vector3.BACK, Vector3.RIGHT],
	[Vector3.DOWN, Vector3.RIGHT, Vector3.BACK],
	[Vector3.BACK, Vector3.RIGHT, Vector3.UP],
	[Vector3.FORWARD, Vector3.UP, Vector3.RIGHT],
]


static func block(size: Vector3, radius: float, bulge: float, grain: float, seed_value: int,
		floor_y: float = -INF, cells: int = 6) -> ArrayMesh:
	return _block(size, radius, bulge, grain, seed_value, floor_y, cells).mesh()


## Bloc de [param size] (centré sur l'origine) aux arêtes de rayon [param radius], faces bombées de
## [param bulge] mètres et grain de [param grain] mètres. [param floor_y] : hauteur du sol dans le
## repère du bloc (le pied s'assombrit au-dessus de ce niveau) ; [param cells] : mailles par face.
static func _block(size: Vector3, radius: float, bulge: float, grain: float, seed_value: int,
		floor_y: float, cells: int) -> Buf:
	var noise := _noise(seed_value, 2.2)
	var buf := Buf.new()
	var half := size / 2.0
	var core := (half - Vector3.ONE * radius).max(Vector3.ZERO)
	var rows := cells + 1
	for face: Array in FACES:
		var normal: Vector3 = face[0]
		var first := buf.verts.size()
		for j in rows:
			for i in rows:
				var s := float(i) / cells * 2.0 - 1.0
				var t := float(j) / cells * 2.0 - 1.0
				var p := normal * half + (face[1] as Vector3) * s * half + (face[2] as Vector3) * t * half
				var shaped := _round(p, core, radius)
				var n: Vector3 = shaped[1]
				var q: Vector3 = shaped[0]
				var swell := 1.0 - maxf(absf(s), absf(t)) ** 2
				q += n * (bulge * swell + grain * noise.get_noise_3dv(q * 3.0))
				buf.add(q, n, _foot(q.y - floor_y), Vector2(q.x + q.z, q.y))
		buf.grid(first, rows, true)
	return buf


## Toit de chaume en croupe, [param size] : largeur et profondeur des murs, hauteur du faîtage.
## Déborde de [param overhang], retombe aux avant-toits de [param droop], grain [param grain].
static func thatch_roof(size: Vector3, overhang: float, droop: float, grain: float,
		seed_value: int, cells: int = 14) -> ArrayMesh:
	var noise := _noise(seed_value + 11, 3.0)
	var w := size.x + 2.0 * overhang
	var d := size.z + 2.0 * overhang
	var buf := Buf.new()
	var rows := cells + 1
	for j in rows:
		for i in rows:
			var x := (float(i) / cells - 0.5) * w
			var z := (float(j) / cells - 0.5) * d
			var edge := minf(w / 2.0 - absf(x), d / 2.0 - absf(z))
			var t := clampf(edge / (minf(w, d) / 2.0), 0.0, 1.0)
			var y := size.y * (1.0 - (1.0 - t) ** 1.7)
			y -= droop * (1.0 - smoothstep(0.0, 0.22, t)) + 0.04 * (1.0 - t)
			y += grain * noise.get_noise_3dv(Vector3(x, y, z) * 2.0)
			buf.add(Vector3(x, y, z), Vector3.UP, lerpf(0.55, 1.0, smoothstep(0.0, 0.5, t)),
				Vector2(x, z))
	buf.grid(0, rows, false)
	# Dessous : plan sombre, pour qu'on ne voie pas le ciel à travers le chaume.
	var under := buf.verts.size()
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		buf.add(Vector3(corner.x * w / 2.0, -droop - 0.02, corner.y * d / 2.0), Vector3.DOWN, 0.3,
			Vector2(corner.x * w / 2.0, corner.y * d / 2.0))
	buf.indices.append_array(PackedInt32Array(
		[under, under + 2, under + 1, under + 1, under + 2, under + 3]))
	var mesh := buf.mesh()
	return _smooth(mesh)


## Rocher : un volume de [param size] (diamètre, hauteur, diamètre) à facettes, posé sur sa base.
static func rock(size: Vector3, seed_value: int) -> ArrayMesh:
	var sphere := SphereMesh.new()
	sphere.radial_segments = 20
	sphere.rings = 12
	var arrays := sphere.get_mesh_arrays()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var colors := PackedColorArray()
	var normals := PackedVector3Array()
	var broad := _noise(seed_value, 1.3)
	var fine := _noise(seed_value + 5, 4.0)
	for i in verts.size():
		var v := verts[i] * 2.0
		var bump := 1.0 + 0.22 * broad.get_noise_3dv(v * 2.0) + 0.07 * fine.get_noise_3dv(v * 5.0)
		# Facettes : la forme est ramenée vers des plans (arêtes franches sous la lumière rasante).
		bump = lerpf(bump, roundf(bump * 9.0) / 9.0, 0.45)
		var shaped := Vector3(v.x * bump, maxf(v.y * bump, -0.25), v.z * bump)
		verts[i] = shaped * 0.5
		normals.append(shaped.normalized())
		var ao := lerpf(0.5, 1.0, smoothstep(-0.25, 0.35, shaped.y))
		colors.append(Color(ao, ao, ao))
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## Muret en pierres appareillées : [param size] = longueur, hauteur, épaisseur ; deux à quatre
## rangs de pierres inégales, jointes, le dernier un peu plus large (chaperon). Une seule
## surface (un appel de dessin). Centré en x et z, pied à y = 0.
static func stone_wall(size: Vector3, seed_value: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var courses := clampi(roundi(size.y / 0.22), 2, 4)
	var course_h := size.y / courses
	var buf := Buf.new()
	for c in courses:
		var x := -size.x / 2.0 - rng.randf() * 0.4 * float(c % 2)
		var thick := size.z + (0.1 if c == courses - 1 else -0.02 * c)
		while x < size.x / 2.0 - 0.05:
			var length := rng.randf_range(0.55, 1.0)
			var left := maxf(x, -size.x / 2.0)
			var right := minf(x + length, size.x / 2.0)
			if right - left > 0.15:
				var stone := _block(Vector3(right - left - 0.04, course_h - 0.02, thick), 0.07,
					0.012, 0.02, rng.randi(), -INF if c > 0 else -course_h / 2.0 - 0.05, 2)
				buf.append(stone, Vector3((left + right) / 2.0, course_h * (c + 0.5),
					rng.randf_range(-0.03, 0.03)))
			x += length
	return buf.mesh()


## Pente de l'occlusion cuite du pied d'un mur : [param height] = hauteur au-dessus du sol.
static func _foot(height: float) -> float:
	return lerpf(FOOT_DARK, 1.0, smoothstep(0.0, FOOT_RISE, height))


## Point [param p] de la surface d'une boîte ramené sur un bloc arrondi (rayon [param radius],
## cœur [param core]) ; rend [position, normale lisse].
static func _round(p: Vector3, core: Vector3, radius: float) -> Array:
	var inner := p.clamp(-core, core)
	var offset := p - inner
	if offset.length() < 0.0001 or radius <= 0.0:
		return [p, offset.normalized() if offset.length() > 0.0001 else Vector3.UP]
	var n := offset.normalized()
	return [inner + n * radius, n]


## Normales lisses recalculées d'un maillage à une surface (toit : la pente doit se lire).
static func _smooth(mesh: ArrayMesh) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.create_from(mesh, 0)
	tool.generate_normals()
	return tool.commit()


static func _noise(seed_value: int, frequency: float) -> FastNoiseLite:
	var noise := FastNoiseLite.new()
	noise.seed = seed_value
	noise.frequency = frequency
	return noise
