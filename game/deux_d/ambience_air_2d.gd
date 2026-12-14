class_name AmbienceAir2D
extends RefCounted
## L'air des décors peints ([Ambience2D]) : brume qui dérive, nuées peintes qui coulent, tissus et
## feuillages qui respirent, lucioles et poussières de lumière. Données : `brumes`, `nuees`, `souffles`
## et `lucioles` de `data/deux_d/ambiances/<lieu>.json` (règle de Kevin du 14/12 : « les brumes aussi
## doivent être vivantes, la nuée… autant que possible »). Au niveau de graphismes bas, seules les
## lucioles restent (chaque brume relit la peinture ou calcule un bruit sur toute sa zone).

const MIST_SHADER: Shader = preload("res://game/deux_d/mist_2d.gdshader")
const CLOUD_SHADER: Shader = preload("res://game/deux_d/cloud_2d.gdshader")
const SWAY_SHADER: Shader = preload("res://game/deux_d/sway_2d.gdshader")


static func build(node: Ambience2D, data: Dictionary, painting: Texture2D, to_map: Vector2, light: bool) -> void:
	for swarm: Dictionary in data.get("lucioles", []):
		node.add_child(_fireflies(swarm, to_map))
	if light:
		return
	for cloud: Dictionary in data.get("nuees", []):
		_cloud(node, cloud, painting, to_map)
	for sway: Dictionary in data.get("souffles", []):
		_sway(node, sway, painting, to_map)
	for mist: Dictionary in data.get("brumes", []):
		_mist(node, mist, painting, to_map)


## Brume qui dérive dans le rectangle « zone », fondue sur ses bords ; « masque » (couleur) et
## « tolerance » : seulement là où la peinture est déjà brumeuse.
static func _mist(node: Ambience2D, mist: Dictionary, painting: Texture2D, to_map: Vector2) -> void:
	var rect := AmbienceData2D.rect_of(mist.zone)
	var mat := _material(MIST_SHADER)
	mat.set_shader_parameter("zone", _vec4(rect))
	mat.set_shader_parameter("tint", Color(str(mist.get("couleur", "fae6e0"))))
	mat.set_shader_parameter("density", float(mist.get("densite", 0.34)))
	var wind: Array = mist.get("vent", [29.0, -2.0])
	mat.set_shader_parameter("wind", Vector2(wind[0], wind[1]))
	if mist.has("masque"):
		mat.set_shader_parameter("key", _rgb(str(mist.masque)))
		mat.set_shader_parameter("tolerance", float(mist.get("tolerance", 0.36)))
	node.add_child(polygon("Brume_%s" % mist.get("id", ""), AmbienceData2D.corners(rect), painting, to_map, mat))


## Nuée déjà peinte qui coule dans « polygone » : « couleur » = teinte de la nuée (le reste ne bouge pas),
## « fondu » = rectangle aux bords duquel elle s'apaise (là où le polygone coupe en pleine nuée).
static func _cloud(node: Ambience2D, cloud: Dictionary, painting: Texture2D, to_map: Vector2) -> void:
	var mat := _material(CLOUD_SHADER)
	var flow: Array = cloud.get("trajet", [80.0, 0.0])
	mat.set_shader_parameter("flow", Vector2(flow[0], flow[1]))
	mat.set_shader_parameter("period", float(cloud.get("duree", 9.0)))
	mat.set_shader_parameter("key", _rgb(str(cloud.couleur)))
	mat.set_shader_parameter("tolerance", float(cloud.get("tolerance", 0.36)))
	mat.set_shader_parameter("swell", float(cloud.get("relief", 0.07)))
	if cloud.has("fondu"):
		mat.set_shader_parameter("fade", _vec4(AmbienceData2D.rect_of(cloud.fondu)))
	node.add_child(polygon("Nuee_%s" % cloud.get("id", ""), AmbienceData2D.points(cloud.polygone), painting, to_map, mat))


## Tissu (« plis » > 0) ou feuillage qui respire dans son rectangle, « ampleur » en px de la peinture.
static func _sway(node: Ambience2D, sway: Dictionary, painting: Texture2D, to_map: Vector2) -> void:
	var rect := AmbienceData2D.rect_of(sway.zone)
	var mat := _material(SWAY_SHADER)
	mat.set_shader_parameter("zone", _vec4(rect))
	mat.set_shader_parameter("amplitude", float(sway.get("ampleur", 3.0)))
	mat.set_shader_parameter("fold", float(sway.get("plis", 0.0)))
	mat.set_shader_parameter("phase", rect.position.x * 0.013 + rect.position.y * 0.007)
	node.add_child(polygon("Souffle_%d" % node.get_child_count(), AmbienceData2D.corners(rect), painting, to_map, mat))


## Lucioles, ou poussières dans un rayon de lune : elles naissent, errent et s'éteignent dans « zone ».
static func _fireflies(swarm: Dictionary, to_map: Vector2) -> CPUParticles2D:
	var rect := AmbienceData2D.rect_of(swarm.zone)
	var p := CPUParticles2D.new()
	p.name = "Lucioles_%s" % swarm.get("id", "")
	p.position = rect.get_center() * to_map
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = rect.size * 0.5 * to_map
	p.amount = int(swarm.get("nombre", 16))
	p.lifetime = 5.0
	p.preprocess = 5.0
	p.randomness = 1.0
	p.spread = 180.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = 5.0
	p.initial_velocity_max = 20.0
	p.orbit_velocity_min = -0.01
	p.orbit_velocity_max = 0.01
	p.texture = Ambience2D.glow_texture()
	var grain := float(swarm.get("taille", 14.0)) * to_map.x / float(p.texture.get_width())
	p.scale_amount_min = grain * 0.6
	p.scale_amount_max = grain * 1.2
	p.color = Color(str(swarm.get("couleur", "c8ff6a")))
	var pulse := Gradient.new()  # elle s'allume, faiblit, se rallume, s'éteint
	pulse.offsets = PackedFloat32Array([0.0, 0.2, 0.45, 0.65, 1.0])
	pulse.colors = PackedColorArray([Color(1, 1, 1, 0), Color.WHITE, Color(1, 1, 1, 0.25), Color.WHITE, Color(1, 1, 1, 0)])
	p.color_ramp = pulse
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	p.material = mat
	return p


## Polygone [param uvs] (px de la peinture) posé sur la carte avec son matériau.
static func polygon(node_name: String, uvs: PackedVector2Array, painting: Texture2D, to_map: Vector2,
		mat: ShaderMaterial) -> Polygon2D:
	var poly := Polygon2D.new()
	poly.name = node_name
	var points := PackedVector2Array()
	for uv in uvs:
		points.append(uv * to_map)
	poly.polygon = points
	poly.uv = uvs
	poly.texture = painting
	poly.material = mat
	return poly


static func _material(shader: Shader) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = shader
	return mat


static func _vec4(r: Rect2) -> Vector4:
	return Vector4(r.position.x, r.position.y, r.size.x, r.size.y)


static func _rgb(hex: String) -> Vector3:
	var c := Color(hex)
	return Vector3(c.r, c.g, c.b)
