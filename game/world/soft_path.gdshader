shader_type spatial;
// Chemin aux bords fondus ([SoftPath]) : la matière de la voie s'efface dans le terrain, d'un tracé
// mangé par son propre dessin (les creux partent d'abord). Deux lectures de texture.
render_mode depth_draw_never;

uniform sampler2D image : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec4 teinte : source_color = vec4(1.0);
uniform float echelle = 0.45;
uniform float rugosite = 0.95;

varying vec3 lieu;

void vertex() {
	lieu = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz * echelle;
}

void fragment() {
	vec3 peint = texture(image, lieu.xz).rgb;
	// Une seconde lecture, large et tournée : le chemin ne se lit plus comme une dalle unie.
	float plage = texture(image, mat2(vec2(0.06, 0.05), vec2(-0.05, 0.06)) * lieu.xz).g;
	ALBEDO = peint * teinte.rgb * (0.75 + 0.7 * plage);
	ROUGHNESS = rugosite;
	SPECULAR = 0.15;
	float usure = COLOR.a + (dot(peint, vec3(0.33)) - 0.4) * 0.8 * (1.0 - COLOR.a);
	ALPHA = smoothstep(0.12, 0.7, usure) * step(0.001, COLOR.a);
}
