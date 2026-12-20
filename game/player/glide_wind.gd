class_name GlideWind
extends RefCounted
## Le voile de vent du vol plané de Kamé ([KameModel.glide]), construit à part.


## Voile de vent : 24 traits clairs qui filent autour du corps (particules CPU, sans ombre).
static func make() -> CPUParticles3D:
	var wind := CPUParticles3D.new()
	wind.name = "SouffleAlma"
	wind.amount = 24
	wind.lifetime = 0.6
	wind.emitting = false
	wind.position = Vector3(0, 0.75, 0)
	wind.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	wind.emission_sphere_radius = 0.6
	wind.direction = Vector3(0, 0.2, 1)  # vers l'arrière du corps (il regarde vers −z)
	wind.spread = 12.0
	wind.gravity = Vector3.ZERO
	wind.initial_velocity_min = 2.5
	wind.initial_velocity_max = 4.0
	wind.local_coords = false
	var streak := QuadMesh.new()
	streak.size = Vector2(0.025, 0.35)
	var look := StandardMaterial3D.new()
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	look.albedo_color = Color(0.9, 0.97, 1.0, 0.45)
	look.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	look.vertex_color_use_as_albedo = true
	streak.material = look
	wind.mesh = streak
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 0.0))
	fade.add_point(0.3, Color(1, 1, 1, 1.0))
	fade.set_color(fade.get_point_count() - 1, Color(1, 1, 1, 0.0))
	wind.color_ramp = fade
	wind.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return wind
