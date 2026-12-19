shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec4 tint : source_color = vec4(0.39, 0.85, 0.94, 1.0);
uniform float opacity : hint_range(0.0, 1.0) = 1.0;
varying vec4 ribbon_color;
void vertex() {
	ribbon_color = COLOR;
}
void fragment() {
	float across = abs(UV.y * 2.0 - 1.0);
	float core = exp(-across * across * 24.0);
	float halo = pow(max(0.0, 1.0 - across), 2.0);
	float ends = smoothstep(0.0, 0.08, UV.x) * (1.0 - smoothstep(0.92, 1.0, UV.x));
	ALBEDO = tint.rgb;
	EMISSION = tint.rgb * (core * 1.5 + halo * 0.3);
	ALPHA = (core * 0.8 + halo * 0.2) * ends * ribbon_color.a * opacity;
}
