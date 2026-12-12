shader_type spatial;
// Petits corps de la faune (oiseaux, papillons, libellules) en MultiMesh : les ailes battent
// autour de l'axe du corps (x = 0). INSTANCE_CUSTOM.x : phase de chaque bête, .y : part du
// battement (0 = ailes repliées, posé). La couleur vient de la couleur d'instance.
render_mode cull_disabled, depth_draw_opaque;

uniform float flap_rate = 14.0;
uniform float flap_amount = 1.1;
uniform float roughness_value : hint_range(0.0, 1.0) = 0.85;

varying vec3 tint;

void vertex() {
	tint = COLOR.rgb;
	float side = abs(VERTEX.x);
	float beat = sin(TIME * flap_rate + INSTANCE_CUSTOM.x * 6.2831) * INSTANCE_CUSTOM.y;
	// Ailes repliées au repos : elles se lèvent un peu vers le dos.
	float rest = (1.0 - INSTANCE_CUSTOM.y) * 0.9;
	VERTEX.y += side * (beat * flap_amount + rest);
	VERTEX.x *= 1.0 - rest * 0.45;
}

void fragment() {
	ALBEDO = tint;
	ROUGHNESS = roughness_value;
}
