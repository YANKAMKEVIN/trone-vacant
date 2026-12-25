shader_type spatial;
// Sol d'une région continue : herbe sèche, latérite des chemins, lit de sable, champs, et strates sur les
// pentes. Où passe-t-on ? La carte `sol` (tools/region/sol.py) le dit au quart de mètre : rouge = usure,
// vert = champ, bleu = sable, alpha = lumière (1) ou ombre au pied des choses (0).
// Chaque matière est lue à deux échelles : la répétition ne se lit plus. `fin` = 0 : une seule lecture.

uniform sampler2D sol : filter_linear, repeat_disable;
uniform sampler2D herbe : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D laterite : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sable : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D strates : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float cote = 300.0;
uniform bool fin = true;
// Favoriser les volumes et les acteurs : adoucir les fissures photographiques sous les feux.
// Le biais conserve le filtrage selon la distance, sans lecture supplémentaire de texture.
uniform float finesse_bias : hint_range(0.0, 3.0) = 1.2;
uniform vec4 herbe_teinte : source_color = vec4(1.0);
uniform vec4 terre_teinte : source_color = vec4(1.0);
uniform vec4 roche_teinte : source_color = vec4(1.0);

varying vec3 at;
varying vec3 n;

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

// `far` : au loin, la même matière douze fois plus grande ; la grille des tuiles disparaît.
vec3 two(sampler2D tex, vec2 uv, float far, float broken) {
	vec3 a = texture(tex, uv, finesse_bias).rgb;
	if (far > 0.0) {
		a = mix(a, texture(tex, uv.yx * 0.083 + 0.37, finesse_bias).rgb, far);
	}
	if (!fin) {
		return a;
	}
	vec3 b = texture(tex, vec2(uv.x * 0.8 - uv.y * 0.6, uv.x * 0.6 + uv.y * 0.8) * 0.31, finesse_bias).rgb;
	return a * mix(vec3(1.0), b / max(dot(b, vec3(0.333)), 0.05) * (0.45 + 1.1 * dot(b, vec3(0.333))), broken);
}

void fragment() {
	float far = smoothstep(18.0, 75.0, length(VERTEX)) * 0.85;
	vec4 map = texture(sol, at.xz / cote + 0.5);
	vec3 grass = two(herbe, at.xz * 0.27, far, 0.28) * herbe_teinte.rgb;
	// Les brins clairs résistent à l'usure, les creux cèdent : le bord suit la texture, pas une ligne.
	float blade = dot(grass, vec3(0.45, 0.45, 0.1)) * 2.2 - 0.5;
	float worn = smoothstep(0.32, 0.68, map.r - blade * 0.5);
	vec3 color = grass;
	float field = smoothstep(0.3, 0.7, map.g);
	float sand = smoothstep(0.3, 0.75, map.b - blade * 0.3);
	// Chaque matière n'est lue que là où elle se voit : le terrain pesait plus de la moitié de l'image. Au bord
	// d'une branche la finesse de lecture est incertaine, mais la matière y pèse encore zéro.
	if (worn + field > 0.0) {
		vec3 earth = two(laterite, at.xz * 0.24, far, 0.18) * terre_teinte.rgb;
		color = mix(grass, earth, worn);
		// Champ : terre retournée, sillons nord-sud.
		float furrow = 0.72 + 0.28 * sin(at.x * 5.71);
		color = mix(color, earth * vec3(0.72, 0.66, 0.62) * furrow, field);
	}
	if (sand > 0.0) {
		color = mix(color, texture(sable, at.xz * 0.16).rgb, sand);
	}
	float steep = smoothstep(0.13, 0.27, 1.0 - n.y + (blade - 0.1) * 0.05);
	if (steep > 0.01) {
		vec2 w = abs(n.xz) + 0.001;
		w = w * w * w / (w.x * w.x * w.x + w.y * w.y * w.y);
		vec3 rock = texture(strates, vec2(at.z, -at.y) * 0.085).rgb * w.x + texture(strates, vec2(at.x, -at.y) * 0.085).rgb * w.y;
		color = mix(color, rock * roche_teinte.rgb, steep);
	}
	// Grandes nappes de couleur, à l'échelle du paysage.
	float wide = sin(at.x * 0.061 + 1.7 * sin(at.z * 0.043)) * sin(at.z * 0.071 + 1.3 * sin(at.x * 0.037));
	color *= 1.0 + 0.10 * wide;
	ALBEDO = color * mix(0.42, 1.0, map.a);
	AO = map.a;
	ROUGHNESS = 0.97;
	SPECULAR = 0.12;
}
