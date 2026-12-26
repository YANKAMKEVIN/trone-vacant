shader_type spatial;
render_mode cull_disabled;
uniform bool vent = true;
uniform sampler2D feuillage : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 teinte_base = vec3(0.204, 0.357, 0.141);
// Teinte du lieu (nuit bleutée) ; blanc : la feuille telle que peinte.
uniform vec3 teinte_lieu : source_color = vec3(1.0);

void vertex() {
	vec3 location = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float sway = sin(TIME * 1.1 + location.x * 0.7 + location.z * 0.8);
	VERTEX.x += (vent ? 0.035 : 0.0) * (1.0 - UV.y) * sway;
}

void fragment() {
	vec4 texel = texture(feuillage, UV);
	ALBEDO = texel.rgb * mix(vec3(1.0), COLOR.rgb / max(teinte_base, vec3(0.01)), 0.15) * teinte_lieu;
	ALPHA = texel.a;
	ALPHA_SCISSOR_THRESHOLD = 0.4;
	ROUGHNESS = 0.86;
	// Pas de NORMAL = -NORMAL au dos : le moteur la retourne déjà (cull_disabled), le dos restait noir.
}
