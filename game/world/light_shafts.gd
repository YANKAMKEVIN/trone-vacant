class_name LightShafts
extends RefCounted
## Rayons de lune des fenêtres (section `light_shafts` de `data/lieux/<id>.json`) : un volume
## lumineux additif, une tache de lune sur le sol (projecteur sans ombre) et de la poussière qui
## flotte dans le rayon. Tout est bon marché : un seul matériau, des particules CPU peu nombreuses.

const SHADER := "res://game/world/light_shaft.gdshader"
## Groupe des volumes, masqués aux niveaux de graphismes sans `light_shafts`.
const VOLUME_GROUP := "rayon_volume"


## Ajoute les rayons sous [param parent] (nœud « Rayons ») ; rend ce nœud.
## `moments` d'un rayon : il ne brille qu'à ces moments-là (un rai de soleil s'éteint la nuit).
static func build(shafts: Array, parent: Node3D, moment: String = "") -> Node3D:
	var root := Node3D.new()
	root.name = "Rayons"
	parent.add_child(root)
	for shaft: Dictionary in shafts:
		if not moment.is_empty() and shaft.has("moments") and not moment in shaft.moments:
			continue
		root.add_child(place(shaft))
	return root


## Un rayon : `from` (centre de la fenêtre), `direction` (vers où tombe la lumière), `size`
## [largeur, hauteur] à la fenêtre, `length` en mètres, `color`, `intensity` (volume), `light`
## (énergie de la tache au sol, 0 pour aucune), `tache` {centre [x, y, z], taille [l, L], tour (°), force} : le
## dessin net de la baie posé sur le sol, `dust` (nombre de grains de poussière).
static func place(shaft: Dictionary) -> Node3D:
	var from: Array = shaft.get("from", [0.0, 3.0, 0.0])
	var dir: Array = shaft.get("direction", [0.0, -0.6, 1.0])
	var size: Array = shaft.get("size", [2.0, 3.6])
	var length := float(shaft.get("length", 7.0))
	var color := Color(str(shaft.get("color", "9fbcff")))
	var node := Node3D.new()
	node.name = str(shaft.get("id", "rayon"))
	node.position = Vector3(from[0], from[1], from[2])
	node.basis = Basis.looking_at(Vector3(dir[0], dir[1], dir[2]).normalized(), Vector3.UP)
	var half := Vector3(size[0] / 2.0, size[1] / 2.0, length / 2.0)
	var volume := _volume(half, color, float(shaft.get("intensity", 0.06)))
	# `portee` : au-delà, le rayon est éteint (il ignore le brouillard et percerait toute la forêt).
	(volume.material_override as ShaderMaterial).set_shader_parameter("reach", float(shaft.get("portee", 0.0)))
	node.add_child(volume)
	var energy := float(shaft.get("light", 0.0))
	if energy > 0.0:
		node.add_child(_floor_light(length, energy, color, size))
	if shaft.has("tache"):
		node.add_child(_patch(shaft.tache, color, node.transform))
	var dust := int(shaft.get("dust", 0))
	if dust > 0:
		node.add_child(_dust(half, dust, color))
	return node


## Dessin de la baie au sol, dans le repère du lieu ([param frame] : celui du rayon).
static func _patch(spec: Dictionary, color: Color, frame: Transform3D) -> MeshInstance3D:
	var plane := PlaneMesh.new()
	plane.size = Vector2(spec.taille[0], spec.taille[1])
	var material := ShaderMaterial.new()
	material.shader = preload("res://game/world/light_patch.gdshader")
	material.set_shader_parameter("couleur", color)
	material.set_shader_parameter("force", float(spec.get("force", 0.4)))
	var patch := MeshInstance3D.new()
	patch.name = "Dessin"
	patch.mesh = plane
	patch.material_override = material
	patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var at := Transform3D(Basis(Vector3.UP, deg_to_rad(float(spec.get("tour", 180.0)))),
		Vector3(spec.centre[0], spec.centre[1], spec.centre[2]))
	patch.transform = frame.affine_inverse() * at
	return patch


static func _volume(half: Vector3, color: Color, intensity: float) -> MeshInstance3D:
	var box := BoxMesh.new()
	box.size = half * 2.0
	var material := ShaderMaterial.new()
	material.shader = load(SHADER)
	material.set_shader_parameter("beam_color", color)
	material.set_shader_parameter("intensity", intensity)
	material.set_shader_parameter("half_size", half)
	var volume := MeshInstance3D.new()
	volume.name = "Volume"
	volume.add_to_group(VOLUME_GROUP)
	volume.mesh = box
	volume.material_override = material
	volume.position = Vector3(0, 0, -half.z)
	volume.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return volume


## Projecteur sans ombre dans l'axe du rayon : la tache froide de la lune sur le sol.
static func _floor_light(length: float, energy: float, color: Color, size: Array) -> SpotLight3D:
	var spot := SpotLight3D.new()
	spot.name = "Tache"
	spot.light_color = color
	spot.light_energy = energy
	spot.spot_range = length + 2.0
	spot.spot_angle = rad_to_deg(atan(maxf(size[0], size[1]) / 2.0 / length)) + 12.0
	spot.spot_angle_attenuation = 1.6
	spot.shadow_enabled = false
	spot.set_meta("casts_shadow", false)
	return spot


static func _dust(half: Vector3, amount: int, color: Color) -> CPUParticles3D:
	var dust := CPUParticles3D.new()
	dust.name = "Poussiere"
	dust.amount = amount
	dust.lifetime = 9.0
	dust.preprocess = 9.0
	dust.local_coords = true
	dust.position = Vector3(0, 0, -half.z)
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents = half * Vector3(0.8, 0.8, 0.9)
	dust.direction = Vector3(0, 1, 0)
	dust.spread = 180.0
	dust.gravity = Vector3(0, -0.01, 0)
	dust.initial_velocity_min = 0.02
	dust.initial_velocity_max = 0.08
	dust.scale_amount_min = 0.6
	dust.scale_amount_max = 1.4
	var fade := Gradient.new()
	fade.set_color(0, Color(color, 0.0))
	fade.set_color(1, Color(color, 0.0))
	fade.add_point(0.3, Color(color, 0.9))
	fade.add_point(0.7, Color(color, 0.9))
	dust.color_ramp = fade
	var quad := QuadMesh.new()
	quad.size = Vector2(0.025, 0.025)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	material.vertex_color_use_as_albedo = true
	material.albedo_texture = RoomLighting.soft_dot()
	quad.material = material
	dust.mesh = quad
	dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return dust
