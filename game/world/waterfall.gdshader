shader_type spatial;
// Ruban d'eau d'une cascade : filets clairs qui descendent, bords effilés, écume en bas.
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

uniform vec4 water_color : source_color = vec4(0.87, 0.96, 0.96, 1.0);
uniform float streaks = 9.0;
uniform float speed = 1.4;

float hash(float n) { return fract(sin(n) * 43758.5453); }

void fragment() {
	float column = floor(UV.x * streaks);
	float offset = hash(column) * 7.0;
	float flow = fract(UV.y * 3.0 - TIME * speed * (0.8 + hash(column + 3.0) * 0.5) + offset);
	float streak = smoothstep(0.0, 0.5, flow) * (1.0 - smoothstep(0.5, 1.0, flow));
	float edge = smoothstep(0.0, 0.18, UV.x) * smoothstep(1.0, 0.82, UV.x);
	float foam = smoothstep(0.82, 1.0, UV.y);
	ALBEDO = mix(water_color.rgb * 0.82, vec3(1.0), streak * 0.45 + foam * 0.6);
	ALPHA = edge * (0.55 + streak * 0.3 + foam * 0.3);
}
