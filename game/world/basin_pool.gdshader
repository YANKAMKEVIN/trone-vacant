shader_type spatial;
// Eau de la vasque : disque découpé dans un carré, cercles qui partent du pied de la chute, écume au centre.
render_mode unshaded, depth_draw_never, blend_mix;

uniform vec4 couleur : source_color = vec4(0.5, 0.78, 0.80, 1.0);
uniform float chute = 0.5;

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p);
	float pied = length(p / vec2(max(chute, 0.1), 0.35));
	float cercle = sin(pied * 9.0 - TIME * 5.0 + sin(atan(p.y, p.x) * 5.0) * 0.5) * 0.5 + 0.5;
	float ecume = 1.0 - smoothstep(0.6, 1.5, pied + 0.2 * cercle);
	ALBEDO = mix(couleur.rgb * (0.75 + 0.3 * cercle), vec3(1.0), clamp(ecume + smoothstep(0.88, 1.0, cercle) * 0.3, 0.0, 1.0));
	ALPHA = 0.94 * (1.0 - smoothstep(0.96, 1.0, r));
}
