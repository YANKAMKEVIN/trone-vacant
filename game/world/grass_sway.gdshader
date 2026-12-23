shader_type spatial;
render_mode cull_disabled;
// Herbes et touffes : le vent les couche en vagues lentes. Le pied reste planté, la pointe
// oscille ; la phase suit la position de chaque touffe, donc une vague traverse la prairie
// au lieu d'un battement unique. Un seul calcul de sommet, aucune texture : bon marché.

uniform float amplitude = 0.09;
uniform float vitesse = 1.1;
uniform vec2 vent = vec2(0.8, 0.35);
uniform float roughness_value = 1.0;
// Reflet : à baisser quand le soleil est bas en face (les brins blanchissaient à contre-jour).
uniform float specular_value = 0.5;

void vertex() {
	float hauteur = max(VERTEX.y, 0.0);
	vec3 touffe = MODEL_MATRIX[3].xyz;
	float vague = sin(TIME * vitesse + dot(touffe.xz, vent) * 0.9)
		+ 0.5 * sin(TIME * vitesse * 2.3 + touffe.x * 1.7 + touffe.z * 0.6);
	float souffle = 0.6 + 0.4 * sin(TIME * 0.31 + dot(touffe.xz, vent) * 0.15);
	float courbe = hauteur * hauteur;
	VERTEX.x += vent.x * amplitude * courbe * vague * souffle;
	VERTEX.z += vent.y * amplitude * courbe * vague * souffle;
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = roughness_value;
	SPECULAR = specular_value;
}
