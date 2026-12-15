class_name PlaceSmoke
extends RefCounted
## Fumées d'un lieu en plein air : un panache doux monte de chaque point de la liste `fumees`
## du lieu ({id, position}), poussé par le vent. Un système de particules par point, un appel de
## dessin chacun, rangé dans le décor dense (masqué au niveau bas, [constant TrailDressing.DENSE_GROUP]).
## Réglages : `data/monde/fumees.json`.

const PATH: String = "res://data/monde/fumees.json"

static var _data: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


## Ajoute les panaches de [param points] sous [param root] ; rend le nœud « Fumees ».
static func build(points: Array, root: Node3D) -> Node3D:
	var node := Node3D.new()
	node.name = "Fumees"
	root.add_child(node)
	if points.is_empty():
		return node
	node.add_to_group(TrailDressing.DENSE_GROUP)
	for point: Dictionary in points:
		var plume := _plume(data())
		plume.name = str(point.get("id", "fumee"))
		var at: Array = point.get("position", [0.0, 0.0, 0.0])
		plume.position = Vector3(float(at[0]), float(at[1]), float(at[2]))
		node.add_child(plume)
	return node


static func _plume(spec: Dictionary) -> GPUParticles3D:
	var plume := GPUParticles3D.new()
	plume.amount = int(spec.get("particules", 12))
	plume.lifetime = float(spec.get("duree", 4.5))
	plume.preprocess = plume.lifetime
	plume.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	plume.local_coords = false
	plume.visibility_aabb = AABB(Vector3(-4, -1, -4), Vector3(8, 8, 8))
	var material := ParticleProcessMaterial.new()
	material.direction = Vector3.UP
	material.spread = 12.0
	material.initial_velocity_min = float(spec.get("montee", 0.9)) * 0.8
	material.initial_velocity_max = float(spec.get("montee", 0.9))
	var wind := DataFile.load_dict("res://data/monde/vent.json").get("vent", {}) as Dictionary
	var heading := deg_to_rad(float(wind.get("direction_deg", 35.0)))
	var drift := float(spec.get("derive", 0.55))
	material.gravity = Vector3(sin(heading) * drift, 0.0, cos(heading) * drift)
	material.scale_min = 0.8
	material.scale_max = 1.2
	var grow := Curve.new()
	grow.add_point(Vector2(0.0, 0.5))
	grow.add_point(Vector2(1.0, 2.0))
	var grow_tex := CurveTexture.new()
	grow_tex.curve = grow
	material.scale_curve = grow_tex
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.2, 1.0])
	fade.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	var ramp := GradientTexture1D.new()
	ramp.gradient = fade
	material.color_ramp = ramp
	plume.process_material = material
	var quad := QuadMesh.new()
	var size := float(spec.get("taille", 0.55))
	quad.size = Vector2(size, size)
	var draw := StandardMaterial3D.new()
	draw.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	draw.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	draw.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	draw.vertex_color_use_as_albedo = true
	var color := Color(str(spec.get("couleur", "#b9ada0")))
	color.a = float(spec.get("opacite", 0.22))
	draw.albedo_color = color
	draw.albedo_texture = _soft_disc()
	quad.material = draw
	plume.draw_pass_1 = quad
	return plume


## Disque doux (centre opaque, bord transparent) : la volute n'a pas d'arêtes de carré.
static func _soft_disc() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	gradient.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.45), Color(1, 1, 1, 0)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	texture.width = 64
	texture.height = 64
	return texture
