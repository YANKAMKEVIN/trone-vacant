class_name SwarmMeshes
## Maillages d'un insecte de nuée, longueur 1 (le shader les met à l'échelle) : corps le long de
## +z (tête devant), quelques dizaines de triangles. Couleur du sommet : r = aile, g = patte
## (`swarm.gdshader` les fait battre et frétiller).

const BODY := Color(0, 0, 0)
const WING := Color(1, 0, 0)
const LEG := Color(0, 1, 0)


## Maillage de l'insecte [param kind] (« moustique », « fourmi ») ; inconnu : le moustique.
static func insect(kind: String) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if kind == "fourmi":
		_ant(st)
	else:
		_mosquito(st)
	st.generate_normals()
	return st.commit()


static func _mosquito(st: SurfaceTool) -> void:
	_blob(st, Vector3(0, 0, 0.36), Vector3(0.05, 0.05, 0.07))
	_blob(st, Vector3(0, 0.01, 0.2), Vector3(0.07, 0.07, 0.11))
	_blob(st, Vector3(0, -0.01, -0.18), Vector3(0.05, 0.045, 0.3))
	# Trompe.
	_strip(st, Vector3(0, -0.01, 0.42), Vector3(0, -0.06, 0.62), 0.012, BODY)
	for side in [-1.0, 1.0]:
		_wing(st, side)
		for k in 3:
			var z := 0.26 - 0.08 * k
			_strip(st, Vector3(0.04 * side, -0.03, z),
					Vector3(0.42 * side, -0.32, z + 0.18 - 0.2 * k), 0.012, LEG)


static func _ant(st: SurfaceTool) -> void:
	_blob(st, Vector3(0, 0.02, 0.36), Vector3(0.1, 0.085, 0.1))
	_blob(st, Vector3(0, 0.03, 0.12), Vector3(0.065, 0.06, 0.13))
	_blob(st, Vector3(0, 0.05, -0.24), Vector3(0.14, 0.12, 0.23))
	for side in [-1.0, 1.0]:
		_strip(st, Vector3(0.04 * side, 0.06, 0.44), Vector3(0.16 * side, 0.12, 0.62), 0.014, BODY)
		for k in 3:
			var z := 0.18 - 0.08 * k
			_strip(st, Vector3(0.05 * side, 0.02, z),
					Vector3(0.3 * side, -0.02, z + 0.16 - 0.17 * k), 0.018, LEG)


## Aile de moustique, d'un côté : une palette allongée vers l'arrière.
static func _wing(st: SurfaceTool, side: float) -> void:
	var root_a := Vector3(0.03 * side, 0.06, 0.24)
	var root_b := Vector3(0.03 * side, 0.06, 0.12)
	var tip_a := Vector3(0.36 * side, 0.09, 0.02)
	var tip_b := Vector3(0.3 * side, 0.08, -0.14)
	_tri(st, root_a, tip_a, tip_b, WING)
	_tri(st, root_a, tip_b, root_b, WING)


## Octaèdre aplati : un segment de corps.
static func _blob(st: SurfaceTool, c: Vector3, r: Vector3) -> void:
	var pts := [c + Vector3(r.x, 0, 0), c + Vector3(0, 0, r.z), c + Vector3(-r.x, 0, 0),
			c + Vector3(0, 0, -r.z)]
	var top := c + Vector3(0, r.y, 0)
	var bottom := c - Vector3(0, r.y, 0)
	for i in 4:
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[(i + 1) % 4]
		_tri(st, top, b, a, BODY)
		_tri(st, bottom, a, b, BODY)


## Bande fine de [param a] à [param b] (patte, antenne, trompe).
static func _strip(st: SurfaceTool, a: Vector3, b: Vector3, width: float, color: Color) -> void:
	var across := (b - a).cross(Vector3.UP)
	if across.length() < 0.0001:
		across = Vector3.RIGHT
	across = across.normalized() * width
	_tri(st, a - across, b - across, b + across, color)
	_tri(st, a - across, b + across, a + across, color)


static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, color: Color) -> void:
	for p in [a, b, c]:
		st.set_color(color)
		st.add_vertex(p)
