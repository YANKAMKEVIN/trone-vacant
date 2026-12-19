class_name ForestLayers
extends RefCounted
## Massif de lointain peint en plans fixes, regroupés en un seul maillage et matériau.
## Parallaxe entre strates, alpha découpé et lumière du lieu ; aucune ombre sur le duel.


static func build(spec: Dictionary, root: Node3D) -> MeshInstance3D:
	var material := StandardMaterial3D.new()
	material.albedo_texture = load(str(spec.texture)) as Texture2D
	material.roughness = 1.0
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.texture_repeat = false
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	material.alpha_scissor_threshold = float(spec.seuil_alpha)
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Données du loin vers le proche ; dessiner le proche d'abord limite le surdessin.
	for index in range((spec.couches as Array).size() - 1, -1, -1):
		var layer: Dictionary = spec.couches[index]
		var size := Vector2(layer.taille[0], layer.taille[1])
		var panel := _panel(size, float(spec.bord_fondu), Color(str(layer.couleur)),
			bool(layer.get("miroir", false)))
		var p: Array = layer.position
		var rotation := deg_to_rad(float(layer.get("rotation_deg", 0)))
		st.append_from(panel, 0, Transform3D(Basis(Vector3.UP, rotation), Vector3(p[0], p[1], p[2])))
	var node := MeshInstance3D.new()
	node.name = "MassifPeint"
	node.mesh = st.commit()
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.set_meta("couches", spec.couches.duplicate(true))
	root.add_child(node)
	return node


## Alpha de sommet aux bords : les raccords se perdent dans les masses superposées.
static func _panel(size: Vector2, edge: float, color: Color, mirror: bool) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var columns := [0.0, edge, 1.0 - edge, 1.0]
	for i in 3:
		for cell: Vector2i in [Vector2i(i, 0), Vector2i(i + 1, 1), Vector2i(i + 1, 0),
				Vector2i(i, 0), Vector2i(i, 1), Vector2i(i + 1, 1)]:
			var u := float(columns[cell.x])
			var v := float(cell.y)
			var tint := color
			tint.a = 0 if cell.x in [0, 3] else 1
			st.set_normal(Vector3.BACK)
			st.set_color(tint)
			st.set_uv(Vector2(1.0 - u if mirror else u, 1.0 - v))
			st.add_vertex(Vector3((u - 0.5) * size.x, (v - 0.5) * size.y, 0))
	return st.commit()
