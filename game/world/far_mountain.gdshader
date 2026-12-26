shader_type spatial;
// Montagne du lointain ([MountainMesh]) : couleur et lumière du moment peintes dans les sommets,
// part de brume dans leur alpha, grain de roche projeté sur deux faces. Deux lectures de texture.
render_mode unshaded, fog_disabled, shadows_disabled;

uniform sampler2D roche : source_color, repeat_enable, filter_linear_mipmap;
uniform vec4 brume : source_color = vec4(0.7, 0.75, 0.8, 1.0);
uniform float echelle = 0.02; // répétitions par mètre

varying vec3 lieu;
varying float face;

vec3 lineaire(vec3 c) {
	return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c));
}

void vertex() {
	lieu = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz * echelle;
	// Le pied déjà noyé plonge sous les nuages : sinon il dépasse d'un creux en plaque unie.
	VERTEX.y -= 30.0 * smoothstep(0.75, 1.0, COLOR.a);
	face = NORMAL.x * NORMAL.x / max(NORMAL.x * NORMAL.x + NORMAL.z * NORMAL.z, 0.001);
}

void fragment() {
	float grain = mix(texture(roche, lieu.xy).g, texture(roche, lieu.zy).g, smoothstep(0.3, 0.7, face));
	vec3 pierre = lineaire(COLOR.rgb) * clamp(0.35 + grain * 3.4, 0.4, 1.7);
	ALBEDO = mix(pierre, brume.rgb, COLOR.a);
}
