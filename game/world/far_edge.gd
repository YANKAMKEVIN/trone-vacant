class_name FarEdge
extends RefCounted
## Le bord naturel d'un lieu en plein air (voie C, lot C2) : lèvre irrégulière autour du sol puis
## falaise jusqu'à la mer de nuages ([EdgeCollar], réglages `bords` du lointain de la région).
## Vu de haut, le lieu n'est plus un rectangle ; à hauteur de joueur, le bord se lit comme un
## à-pic. Sans collision (les bords invisibles du lieu retiennent toujours le joueur), sans ombre
## portée ; textures : `bord_sol` du lieu (sinon `sol` des bords de la région) pour la lèvre,
## `roche` du lieu pour la falaise.

## Retrait vers l'intérieur pour lire la hauteur du sol au bord, en mètres.
const INSET: float = 0.5


## Ajoute le bord du lieu [param layout] sous [param parent] ; null si la région n'a pas de bords.
static func build(layout: RoomLayout, far: FarScenery, parent: Node3D) -> MeshInstance3D:
	var spec: Dictionary = far.far.region.get("bords", {})
	if spec.is_empty():
		return null
	var half := Vector2(layout.size.x, layout.size.z) * 0.5
	if layout.trail != null:
		half += Vector2.ONE * float(layout.trail.marge)
	var around := EdgeCollar.outline(half)
	var ground := PackedFloat32Array()
	for sample: Dictionary in around:
		var p: Vector2 = sample.point - (sample.normale as Vector2) * INSET
		ground.append(layout.ground_y(p.x, p.y))
	var rings := EdgeCollar.rings(half, spec, ground, FarLayout.cloud_sea_y(far.far),
		int((far.far.region.get("relief", {}) as Dictionary).get("graine", 0)))
	var surfaces: Dictionary = layout.data.get("surfaces", {})
	var lip_spec: Dictionary = surfaces.get("bord_sol", spec.get("sol", surfaces.get("floor", {})))
	var materials: Array[Material] = [
		SurfaceMaterial.build(lip_spec, "6e7a6a"),
		SurfaceMaterial.build(surfaces.get("roche", {}), "5a5f66"),
	]
	# Arête au-dessus des nuages : le bord prolonge la matière du sol, déjà projetée selon la pente.
	var ridge := RidgeGround.join_haze(layout, parent.get_parent(), far.haze)
	if ridge != null:
		materials = [ridge, ridge]
	for material in materials if ridge == null else ([] as Array[Material]):
		(material as BaseMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
	var lip_rings := int(spec.get("anneaux_levre", 2))
	var mesh := ArrayMesh.new()
	_add_band(mesh, rings, 0, lip_rings - 1, materials[0])
	_add_band(mesh, rings, lip_rings - 1, rings.size() - 1, materials[1])
	var node := MeshInstance3D.new()
	node.name = "Bord"
	node.mesh = mesh
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return node


## Bande de triangles entre les anneaux [param from] et [param to], refermée sur le tour.
static func _add_band(mesh: ArrayMesh, rings: Array[PackedVector3Array], from: int, to: int,
		material: Material) -> void:
	if to <= from:
		return
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in range(from, to):
		var inner := rings[k]
		var outer := rings[k + 1]
		var n := inner.size()
		for i in n:
			var j := (i + 1) % n
			# Tour dans le sens des aiguilles vu de haut : faces tournées vers le ciel et le dehors.
			tool.add_vertex(inner[i])
			tool.add_vertex(outer[i])
			tool.add_vertex(outer[j])
			tool.add_vertex(inner[i])
			tool.add_vertex(outer[j])
			tool.add_vertex(inner[j])
	tool.generate_normals()
	tool.set_material(material)
	tool.commit(mesh)
