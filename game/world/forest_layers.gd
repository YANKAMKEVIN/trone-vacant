class_name ForestLayers
extends RefCounted
## Massif de lointain peint en plans fixes : parallaxe entre les strates, alpha découpé
## et lumière du lieu. Ne remplace jamais les arbres proches ni le terrain praticable.


static func build(spec: Dictionary, root: Node3D) -> Array[MeshInstance3D]:
	var result: Array[MeshInstance3D] = []
	var texture := load(str(spec.texture)) as Texture2D
	for layer: Dictionary in spec.couches:
		var material := StandardMaterial3D.new()
		material.albedo_texture = texture
		material.albedo_color = Color(str(layer.couleur))
		material.roughness = 1.0
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		material.alpha_scissor_threshold = float(spec.seuil_alpha)
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		if bool(layer.get("miroir", false)):
			material.uv1_scale.x = -1
			material.uv1_offset.x = 1
		var quad := QuadMesh.new()
		quad.size = Vector2(layer.taille[0], layer.taille[1])
		var node := MeshInstance3D.new()
		node.name = str(layer.id)
		node.mesh = quad
		node.material_override = material
		var p: Array = layer.position
		node.position = Vector3(p[0], p[1], p[2])
		node.rotation.y = deg_to_rad(float(layer.get("rotation_deg", 0)))
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(node)
		result.append(node)
	return result
