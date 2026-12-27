class_name TorchFlames
extends RefCounted
## Le feu des torchères posées par dizaines dans une région (`batisses`) : la flamme peinte des torches, un seul
## maillage répété, donc un seul appel de dessin pour tout le lieu ; un second pour les cercles éclairés au sol.
## À part des lueurs du village ([VillageGlow]), qui s'éteignent avec l'énergie de la province : un feu reste un feu.

const NODE_NAME: String = "Flammes"
const SHADER: Shader = preload("res://game/world/torch_flames.gdshader")
## Pièce → hauteur du feu et taille de la flamme, en mètres du modèle [D].
const FIRES := {"torchere": {"y": 2.62, "taille": 1.35}}
## Langues de feu par torche selon le niveau de graphismes [D].
const TONGUES := {"haut": 7, "moyen": 5, "bas": 3}
## Force du halo selon le moment [D].
const HALO := {"matin": 0.1, "jour": 0.05, "soir": 0.22, "nuit": 0.28}
## Cercle éclairé au pied, du soir au matin seulement [D].
const POOL := {"matin": 0.25, "soir": 0.6, "nuit": 0.65}
const POOL_REACH: float = 3.4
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
		_pools(layout, spots, node, float(POOL[moment]))
	return node


static func _pools(layout: RoomLayout, spots: Array[Transform3D], node: Node3D, force: float) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for spot in spots:
		VillageGlow._halo(tool, layout, [spot.origin.x, spot.origin.z, POOL_REACH, POOL_COLOR], force)
	var pools := Node3D.new()
	pools.name = "Sol"
	pools.add_to_group(TrailDressing.DENSE_GROUP)
	node.add_child(pools)
	VillageGlow._add(pools, "Cercles", tool.commit(), true)


## Cœur de chaque feu du lieu ; l'échelle porte la taille de la flamme.
static func places(layout: RoomLayout) -> Array[Transform3D]:
	var out: Array[Transform3D] = []
	for piece: Dictionary in layout.data.get("batisses", []):
		var fire: Dictionary = FIRES.get(str(piece.type), {})
		if fire.is_empty():
			continue
		var ratio := float(piece.taille[0]) / float(KitWind.shape_of(str(piece.type)).largeur)
		var at: Array = piece.position
		var ground := 0.0 if piece.get("absolu", false) else layout.ground_y(at[0], at[2])
		var heart := Vector3(at[0], float(at[1]) + ground + float(fire.y) * ratio, at[2])
		out.append(Transform3D(Basis.from_scale(Vector3.ONE * float(fire.taille) * ratio), heart))
	return out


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
