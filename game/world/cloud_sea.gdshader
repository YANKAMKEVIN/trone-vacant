shader_type spatial;
// Mer de nuages en relief ([CloudSea]) : deux couches de bancs (grande houle et bourrelets) lues dans
// la même texture, l'une par les sommets pour le relief, les deux par pixel pour la lumière.
// Opaque, sans lumière du moteur : trois lectures de texture par pixel.
render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled;

uniform sampler2D nuages : repeat_enable, filter_linear_mipmap_anisotropic; // r hauteur, g lumière
uniform vec4 clair : source_color = vec4(1.0);
uniform vec4 sombre : source_color = vec4(0.55, 0.62, 0.7, 1.0);
uniform vec4 brume : source_color = vec4(0.75, 0.8, 0.86, 1.0);
uniform float relief = 14.0;
uniform float tuile = 260.0;
uniform float calme = 60.0;
uniform float fin = 1700.0;
uniform float derive = 0.8;
// Part du rayon où les bancs commencent à se perdre dans la brume, puis y sont perdus.
uniform vec2 horizon = vec2(0.12, 0.92);

varying vec3 lieu;
varying float haut;
varying float loin;

vec2 houle(vec2 p) {
	return (p + vec2(0.8, 0.3) * TIME * derive) / tuile;
}

void vertex() {
	lieu = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	loin = length(VERTEX.xz);
	haut = textureLod(nuages, houle(lieu.xz), 2.0).r * 0.7
		+ textureLod(nuages, houle(lieu.xz * 0.31 + 90.0), 1.0).r * 0.3;
	// Bas et calme sous le lieu, de plus en plus haut vers le large, plat à l'horizon.
	VERTEX.y += (haut - 0.45) * relief * mix(0.3, 1.0, smoothstep(calme, calme * 4.0, loin))
		* (1.0 - smoothstep(fin * 0.6, fin, loin));
}

void fragment() {
	vec2 grande = texture(nuages, houle(lieu.xz)).rg;
	vec2 fine = texture(nuages, houle(lieu.zx * 3.7) + 0.31).rg;
	vec2 large = texture(nuages, houle(lieu.xz * 0.31 + 90.0)).rg;
	float jour = grande.y * 0.55 + mix(fine.y, 0.6, smoothstep(80.0, 420.0, loin)) * 0.25 + large.y * 0.2;
	float ton = smoothstep(0.42, 0.8, jour * 0.72 + haut * 0.46);
	vec3 couleur = mix(sombre.rgb, clair.rgb, ton);
	ALBEDO = mix(couleur, brume.rgb, smoothstep(fin * horizon.x, fin * horizon.y, loin));
}
