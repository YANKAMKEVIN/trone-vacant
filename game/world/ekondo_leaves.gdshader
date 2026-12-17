shader_type spatial;
render_mode cull_disabled;
uniform bool vent = true;

void vertex() {
	vec3 location = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float sway = sin(TIME * 1.1 + location.x * 0.7 + location.z * 0.8);
	VERTEX.x += (vent ? 0.035 : 0.0) * UV.y * sway;
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.86;
	if (!FRONT_FACING) NORMAL = -NORMAL;
}
