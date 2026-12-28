class_name BasinFall
extends RefCounted
## Chute d'eau dans une vasque de pierre (section `chutes` d'un lieu), d'après PROLOGUE_PORTES_AUBE : l'eau passe
## l'encoche du faîte, décolle de la roche, tombe en trois voiles bombés dans une vasque sculptée portée par une
## console. L'eau a un départ et une arrivée : elle ne s'arrête jamais en l'air. Décor seul, sans collision ; ni
## texture d'eau ni transparence large (deux shaders sans image).
##
## Une chute : {id, faite [x, y, z] (la lèvre d'où l'eau tombe), vasque [x, y, z] (centre du bord), rayon, largeur,
## couleur, pierre (couleur), surface (clé de `surfaces`), bruine (gouttes), filets [[x, z], …] (trop-plein : un mince
## filet tombe de ce point du bord jusqu'au sol, où il mouille les dalles)}. Valeurs [D].

const FALL: Shader = preload("res://game/world/basin_fall.gdshader")
const POOL: Shader = preload("res://game/world/basin_pool.gdshader")
## Hauteur de l'eau sous le bord de la vasque, et voiles : [écart vers l'avant, part de la largeur, opacité, phase].
const FREEBOARD: float = 0.09
const VEILS: Array = [[0.0, 1.0, 0.92, 0.0], [0.13, 0.72, 0.62, 3.7], [0.24, 0.4, 0.5, 8.1]]
const ROWS: int = 16
const COLUMNS: int = 8


static func build(specs: Array, surfaces: Dictionary, root: Node3D) -> void:
	if specs.is_empty():
		return
	var holder := Node3D.new()
	holder.name = "Chutes"
	root.add_child(holder)
	for spec: Dictionary in specs:
		holder.add_child(place(spec, surfaces))


static func place(spec: Dictionary, surfaces: Dictionary) -> Node3D:
	var node := Node3D.new()
	node.name = str(spec.id)
	var lip := _point(spec.faite)
	var bowl := _point(spec.vasque)
	var radius := float(spec.rayon)
	var width := float(spec.largeur)
	var color := Color(str(spec.couleur))
	var water := bowl - Vector3.UP * FREEBOARD
	_stonework(node, spec, surfaces, lip, bowl, radius, width)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var first := 0
	for veil: Array in VEILS:
		first = _veil(tool, first, lip, water, width, veil)
	for spout: Array in spec.get("filets", []):
		var edge := Vector3(spout[0], bowl.y + 0.03, spout[1])
		first = _veil(tool, first, edge, Vector3(edge.x, 0.05, edge.z + 0.14), 0.15, [0.0, 1.0, 0.6, edge.x])
		var puddle := PlaneMesh.new()
		puddle.size = Vector2(0.8, 0.6)
		_show(node, "Flaque", puddle, POOL, {"couleur": color.darkened(0.45), "chute": 0.24}).position = Vector3(edge.x, 0.05, edge.z + 0.16)
	_show(node, "Eau", tool.commit(), FALL, {"couleur": color})
	var disc := PlaneMesh.new()
	disc.size = Vector2.ONE * radius * 1.84
	disc.subdivide_depth = 1
	var pool := _show(node, "Nappe", disc, POOL, {"couleur": color.darkened(0.25), "chute": width / (radius * 1.84)})
	pool.position = water
	var drops := int(spec.get("bruine", 14))
	if drops > 0:
		var mist := Waterfalls._mist(width * 1.2, 0.0, drops, color)
		mist.position = water + Vector3(0, 0.1, 0.25)
		_soften((mist.mesh as QuadMesh).material)
		node.add_child(mist)
	return node


## Point de la chute à la part [param t] de la descente (0 : la lèvre) : l'eau file vers l'avant puis tombe droit.
static func path(lip: Vector3, water: Vector3, t: float) -> Vector3:
	var at := lip.lerp(water, t)
	var out := sqrt(minf(t * 3.0, 1.0))
	return Vector3(at.x, at.y + 0.1 * exp(-t * 30.0), lerpf(lip.z, water.z, out))


static func _veil(tool: SurfaceTool, first: int, lip: Vector3, water: Vector3, width: float, veil: Array) -> int:
	var tall := lip.y - water.y
	for row in ROWS + 1:
		var t := pow(float(row) / ROWS, 1.5)
		var at := path(lip, water, t)
		var half := width * float(veil[1]) * 0.5 * lerpf(0.86, 1.12, t)
		for column in COLUMNS + 1:
			var s := float(column) / COLUMNS * 2.0 - 1.0
			# Bombé vers l'avant : le voile garde du volume vu de côté.
			var swell := (minf(0.22, width * 0.2) * (1.0 - s * s) + float(veil[0])) * smoothstep(0.0, 0.25, t)
			tool.set_uv(Vector2((s * 0.5 + 0.5), t))
			tool.set_uv2(Vector2(s * half + float(veil[3]), t * tall + float(veil[3])))
			tool.set_color(Color(1, 1, 1, float(veil[2])))
			tool.add_vertex(at + Vector3(s * half, 0, swell))
	var line := COLUMNS + 1
	for row in ROWS:
		for column in COLUMNS:
			var a := first + row * line + column
			for k: int in [a, a + 1, a + line, a + 1, a + line + 1, a + line]:
				tool.add_index(k)
	return first + (ROWS + 1) * line


## Vasque tournée, becs du trop-plein, console qui la porte jusqu'à la roche, et les deux rochers de l'encoche.
static func _stonework(node: Node3D, spec: Dictionary, surfaces: Dictionary, lip: Vector3, bowl: Vector3,
		radius: float, width: float) -> void:
	var stone := {"surface": str(spec.get("surface", "stone")), "couleur": str(spec.pierre)}
	var kit := MountainYard._atelier(node, "Pierre", MountainYard._materials(
		{"pierre": stone}, surfaces))
	var buf := ShapeBuffer.new()
	var profile := PackedVector2Array([Vector2(0.12, -1.25), Vector2(0.3, -1.2), Vector2(0.36, -1.02), Vector2(0.26, -0.92),
		Vector2(0.5, -0.76), Vector2(0.86, -0.5), Vector2(1.0, -0.2), Vector2(1.0, -0.16), Vector2(1.08, -0.13),
		Vector2(1.08, 0.0), Vector2(0.94, 0.02), Vector2(0.9, -0.1), Vector2(0.8, -0.4)])
	var tones := PackedColorArray()
	for i in profile.size():
		profile[i] *= Vector2(radius, 1.0)
		tones.append(Color.WHITE * lerpf(0.5, 1.0, smoothstep(-1.3, -0.2, profile[i].y)))
	buf.lathe(profile, tones, 28, bowl, 1.2)
	kit.put(buf.mesh(), "pierre", Vector3.ZERO)
	# La console part du fond de la vasque et rentre dans la falaise.
	for i in 3:
		kit.block(Vector3(0.95 - i * 0.2, 0.34, 1.5 - i * 0.3), bowl + Vector3(0, -0.72 - i * 0.32, -0.75), "pierre",
			Vector3.ZERO, true)
	for spout: Array in spec.get("filets", []):
		kit.block(Vector3(0.36, 0.1, 0.34), Vector3(spout[0], bowl.y - 0.04, spout[1] - 0.12), "pierre", Vector3.ZERO, true)
	for side: int in [-1, 1]:
		var far := width * 0.5
		kit.put(_boulder(Vector3(1.5, 1.7, 1.6), 11 + side), "pierre", lip + Vector3(side * (far + 0.55), 0.1, 0.25))
		kit.put(_boulder(Vector3(1.1, 1.0, 1.2), 21 + side), "pierre", lip + Vector3(side * (far + 1.6), -0.05, 0.3))
	kit.finish()


static func _boulder(size: Vector3, seed_value: int) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.append_from(KitShapes.rock(size, seed_value), 0, Transform3D(Basis.from_scale(size), Vector3.ZERO))
	return tool.commit()


## Goutte ronde aux bords fondus : de près, la bruine commune montre ses carrés.
static func _soften(paint: StandardMaterial3D) -> void:
	var fade := Gradient.new()
	fade.set_color(0, Color.WHITE)
	fade.set_color(1, Color(1, 1, 1, 0))
	var puff := GradientTexture2D.new()
	puff.gradient = fade
	puff.width = 32
	puff.height = 32
	puff.fill = GradientTexture2D.FILL_RADIAL
	puff.fill_from = Vector2(0.5, 0.5)
	puff.fill_to = Vector2(1.0, 0.5)
	paint.albedo_texture = puff
	paint.albedo_color.a = 0.6


static func _show(node: Node3D, label: String, mesh: Mesh, shader: Shader, values: Dictionary) -> MeshInstance3D:
	var paint := ShaderMaterial.new()
	paint.shader = shader
	for key: String in values:
		paint.set_shader_parameter(key, values[key])
	var out := MeshInstance3D.new()
	out.name = label
	out.mesh = mesh
	out.material_override = paint
	out.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_child(out)
	return out


static func _point(at: Array) -> Vector3:
	return Vector3(at[0], at[1], at[2])
