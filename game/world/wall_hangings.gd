class_name WallHangings
extends RefCounted
## Tentures peintes accrochées aux murs d'un lieu (section `hangings` de `data/lieux/<id>.json`) :
## bannières, tapisseries, fenêtres peintes. Chacune est un panneau plat, sans collision, posé à
## un centimètre du mur et tourné vers la salle ; il ondule doucement s'il est en tissu.

const SWAY_SHADER := "res://game/world/banner_sway.gdshader"


## Ajoute les tentures sous [param parent] (nœud « Tentures ») ; rend ce nœud.
static func build(hangings: Array, parent: Node3D) -> Node3D:
	var root := Node3D.new()
	root.name = "Tentures"
	parent.add_child(root)
	for hanging: Dictionary in hangings:
		var node := place(hanging)
		if node != null:
			root.add_child(node)
	return root


## Un panneau : `texture`, `position` (centre), `yaw_deg` (0 = tourné vers +z), `size` [l, h],
## `sway` (amplitude d'ondulation en mètres, 0 pour un panneau rigide), `emission` (lumière
## propre, pour une fenêtre), `emission_texture` (ce qui brille : le ciel d'une fenêtre, le
## verre d'un vitrail ; toute l'image sinon), `alpha_cut` (découpe par la transparence, pour une
## forme non rectangulaire). Null si la texture manque.
static func place(hanging: Dictionary) -> MeshInstance3D:
	var path := str(hanging.get("texture", ""))
	if not ResourceLoader.exists(path):
		push_error("Tenture sans texture : %s" % hanging.get("id", "?"))
		return null
	var size: Array = hanging.get("size", [1.0, 4.0])
	var quad := QuadMesh.new()
	quad.size = Vector2(size[0], size[1])
	var sway := float(hanging.get("sway", 0.0))
	if sway > 0.0:
		quad.subdivide_depth = 12
		quad.subdivide_width = 2
	var instance := MeshInstance3D.new()
	instance.name = str(hanging.get("id", "tenture"))
	instance.mesh = quad
	instance.material_override = material(load(path), sway, hanging)
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var at: Array = hanging.get("position", [0.0, 0.0, 0.0])
	instance.position = Vector3(at[0], at[1], at[2])
	instance.rotation.y = deg_to_rad(float(hanging.get("yaw_deg", 0.0)))
	return instance


## Tissu qui ondule (shader de sommets) ou panneau fixe (matériau standard).
static func material(texture: Texture2D, sway: float, hanging: Dictionary = {}) -> Material:
	if sway > 0.0:
		var shader := ShaderMaterial.new()
		shader.shader = load(SWAY_SHADER)
		shader.set_shader_parameter("albedo_texture", texture)
		shader.set_shader_parameter("amplitude", sway)
		return shader
	var standard := StandardMaterial3D.new()
	standard.albedo_texture = texture
	standard.roughness = 0.9
	standard.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if bool(hanging.get("alpha_cut", false)):
		standard.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		standard.alpha_scissor_threshold = 0.5
	var emission := float(hanging.get("emission", 0.0))
	if emission > 0.0:
		var glow_path := str(hanging.get("emission_texture", ""))
		standard.emission_enabled = true
		standard.emission = Color.BLACK  # opérateur « ajout » : seule la texture brille
		standard.emission_texture = load(glow_path) if ResourceLoader.exists(glow_path) else texture
		standard.emission_energy_multiplier = emission
	return standard
