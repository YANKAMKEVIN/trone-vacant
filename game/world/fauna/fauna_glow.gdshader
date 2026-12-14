shader_type spatial;
// Lucioles : de petits points qui luisent et palpitent chacun à son rythme (INSTANCE_CUSTOM.x).
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform float energy = 3.0;

varying vec3 tint;
varying float pulse;

void vertex() {
	tint = COLOR.rgb;
	pulse = 0.25 + 0.75 * pow(0.5 + 0.5 * sin(TIME * 2.2 + INSTANCE_CUSTOM.x * 6.2831), 3.0);
	// Toujours face à la caméra.
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1],
		INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

void fragment() {
	float d = length(UV - vec2(0.5)) * 2.0;
	float core = clamp(1.0 - d, 0.0, 1.0);
	ALBEDO = tint * energy * pulse * core * core;
}
