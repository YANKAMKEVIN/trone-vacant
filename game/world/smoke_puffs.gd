class_name SmokePuffs
extends RefCounted
## Fumée d'un foyer (`"fumee": true` sur une torche) : de grandes bouffées grises, douces et
## lentes, qui montent au-dessus des flammes et s'effacent. Sans ombre ni lumière.

const AMOUNT: int = 14


static func build(at: Vector3, rise: float) -> CPUParticles3D:
	var smoke := CPUParticles3D.new()
	smoke.name = "Fumee"
	smoke.position = at + Vector3(0, 0.6, 0)
	smoke.amount = AMOUNT
	smoke.lifetime = 4.5
	smoke.preprocess = 4.5
	smoke.local_coords = false
	smoke.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	smoke.emission_sphere_radius = 0.12
	smoke.direction = Vector3.UP
	smoke.spread = 7.0
	smoke.gravity = Vector3(0, 0.02, 0)
	smoke.initial_velocity_min = rise / 5.5
	smoke.initial_velocity_max = rise / 4.5
	var grow := Curve.new()
	grow.add_point(Vector2(0, 0.25))
	grow.add_point(Vector2(1, 1.0))
	smoke.scale_amount_curve = grow
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.7, 0.7, 0.75, 0.0))
	ramp.set_color(1, Color(0.6, 0.65, 0.8, 0.0))
	ramp.add_point(0.25, Color(0.75, 0.72, 0.72, 0.11))
	smoke.color_ramp = ramp
	smoke.mesh = _puff()
	smoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return smoke


static func _puff() -> QuadMesh:
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 1))
	fade.set_color(1, Color(1, 1, 1, 0))
	var texture := GradientTexture2D.new()
	texture.gradient = fade
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	texture.width = 64
	texture.height = 64
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.vertex_color_use_as_albedo = true
	material.albedo_texture = texture
	var quad := QuadMesh.new()
	quad.size = Vector2(1.1, 1.1)
	quad.material = material
	return quad
