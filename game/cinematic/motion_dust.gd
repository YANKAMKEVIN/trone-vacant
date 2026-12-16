class_name MotionDust
extends RefCounted
## Poussière dorée des cinématiques ([MotionPlayer]).


## Grains de poussière dorée qui flottent dans la lumière des tableaux.
static func make(amount: int) -> CPUParticles2D:
	var d := CPUParticles2D.new()
	d.name = "Poussiere"
	d.amount = amount
	d.lifetime = 9.0
	d.preprocess = 9.0
	d.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	d.direction = Vector2(0.3, -1.0)
	d.spread = 35.0
	d.gravity = Vector2.ZERO
	d.initial_velocity_min = 6.0
	d.initial_velocity_max = 22.0
	d.scale_amount_min = 1.5
	d.scale_amount_max = 4.0
	var fade := Gradient.new()
	var gold := UiTokens.color("OR")
	fade.set_color(0, Color(gold, 0.0))
	fade.set_color(1, Color(gold, 0.0))
	fade.add_point(0.3, Color(gold, 0.55))
	fade.add_point(0.7, Color(gold, 0.4))
	d.color_ramp = fade
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	d.material = mat
	return d
