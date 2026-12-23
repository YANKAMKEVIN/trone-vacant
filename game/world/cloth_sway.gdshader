shader_type spatial;
render_mode cull_disabled;
// Linge et rideaux pendus : le haut tient à la corde, le bas flotte (alpha des sommets : 0 en haut,
// 1 en bas). Un calcul de sommet, aucune texture.

uniform float amplitude = 0.16;

void vertex() {
	vec3 at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float wave = sin(TIME * 1.5 + at.x * 0.9 + at.z * 0.7) + 0.45 * sin(TIME * 3.7 + at.x * 3.1 + at.y * 2.0);
	float gust = 0.6 + 0.4 * sin(TIME * 0.37 + at.x * 0.1);
	VERTEX += NORMAL * wave * gust * amplitude * COLOR.a;
}

void fragment() {
	ALBEDO = pow(COLOR.rgb, vec3(2.2));
	ROUGHNESS = 1.0;
	SPECULAR = 0.1;
	BACKLIGHT = pow(COLOR.rgb, vec3(2.2)) * 0.35;
}
