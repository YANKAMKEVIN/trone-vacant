class_name TorchFlames
extends RefCounted
## Le feu des torchères, lampes, vasques et braseros d'une région (`batisses`, `data/decor/feux.json`) : la flamme peinte des torches, un seul
## maillage répété, donc un seul appel de dessin pour tout le lieu ; un second pour les cercles éclairés au sol.
## À part des lueurs du village ([VillageGlow]), qui s'éteignent avec l'énergie de la province : un feu reste un feu.

const NODE_NAME: String = "Flammes"
const SHADER: Shader = preload("res://game/world/torch_flames.gdshader")
## Pièce → ses feux et le rayon de son cercle au sol [D].
const DATA: String = "res://data/decor/feux.json"
## Langues de feu par torche selon le niveau de graphismes [D].
const TONGUES := {"haut": 7, "moyen": 5, "bas": 3}
## Force du halo selon le moment [D].
const HALO := {"matin": 0.1, "jour": 0.05, "soir": 0.22, "nuit": 0.28}
## Cercle éclairé au pied, du soir au matin seulement [D].
const POOL := {"matin": 0.25, "soir": 0.6, "nuit": 0.65}
const POOL_COLOR: String = "ff9440"


## Pose les flammes de [param layout] sous [param parent] ; null si aucune pièce ne brûle.
static func build(layout: RoomLayout, parent: Node3D, moment: String) -> MultiMeshInstance3D:
	var spots := places(layout)
	if spots.is_empty():
		return null
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = _tongues(int(TONGUES.get(Graphics.tier, TONGUES.moyen)))
	multi.instance_count = spots.size()
	for i in spots.size():
		multi.set_instance_transform(i, spots[i])
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("flamme", RoomLighting.FLAME)
	material.set_shader_parameter("halo", float(HALO.get(moment, HALO.jour)))
	var node := MultiMeshInstance3D.new()
	node.name = NODE_NAME
	node.multimesh = multi
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	if POOL.has(moment):
		_pools(layout, node, float(POOL[moment]))
	return node


static func _pools(layout: RoomLayout, node: Node3D, force: float) -> void:
	var lit := lit_circles(layout)
	if lit.is_empty():
		return
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for spot in lit:
		VillageGlow._halo(tool, layout, [spot.x, spot.y, spot.z, POOL_COLOR], force)
	var pools := Node3D.new()
	pools.name = "Sol"
	pools.add_to_group(TrailDressing.DENSE_GROUP)
	node.add_child(pools)
	VillageGlow._add(pools, "Cercles", tool.commit(), true)


## Cœur de chaque feu du lieu ; l'échelle porte la taille de la flamme.
static func places(layout: RoomLayout) -> Array[Transform3D]:
	var out: Array[Transform3D] = []
	var pieces := DataFile.load_dict(DATA)
	for piece: Dictionary in layout.data.get("batisses", []):
		if not pieces.has(str(piece.type)):
			continue
		for fire: Array in pieces[str(piece.type)].feux:
			out.append(_heart(layout, piece, fire))
	return out


## (x, z, rayon) des cercles éclairés : les petites lampes n'en ont pas, `lueurs` du lieu s'en charge.
static func lit_circles(layout: RoomLayout) -> Array[Vector3]:
	var out: Array[Vector3] = []
	var pieces := DataFile.load_dict(DATA)
	for piece: Dictionary in layout.data.get("batisses", []):
		var spec: Dictionary = pieces.get(str(piece.type), {})
		if not spec.has("sol"):
			continue
		for fire: Array in spec.feux:
			var at := _heart(layout, piece, fire).origin
			out.append(Vector3(at.x, at.z, float(spec.sol)))
	return out


static func _heart(layout: RoomLayout, piece: Dictionary, fire: Array) -> Transform3D:
	var ratio := float(piece.taille[0]) / float(KitWind.shape_of(str(piece.type)).largeur)
	var at: Array = piece.position
	var ground := 0.0 if piece.get("absolu", false) else layout.ground_y(at[0], at[2])
	var foot := Vector3(at[0], float(at[1]) + ground, at[2])
	var turn := Basis(Vector3.UP, deg_to_rad(float(piece.get("yaw_deg", 0.0))))
	return Transform3D(Basis.from_scale(Vector3.ONE * float(fire[3]) * ratio), foot + turn * Vector3(fire[0], fire[1], fire[2]) * ratio)


## [param count] langues et le halo : des carrés d'un mètre, tournés vers la caméra par la matière.
static func _tongues(count: int) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in count + 1:
		var halo := k == 0
		var half := Vector2(1.5, 1.5) if halo else Vector2(0.43, 0.5)
		for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			tool.set_color(Color(float(k) / count, 1.0 if halo else 0.0, 0.0))
			tool.set_uv(Vector2(c.x * 0.5 + 0.5, 0.5 - c.y * 0.5))
			tool.add_vertex(Vector3(c.x * half.x, c.y * half.y + (0.0 if halo else 0.2), 0.0))
	return tool.commit()
