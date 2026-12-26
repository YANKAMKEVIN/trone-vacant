shader_type spatial;
// Sol d'un lieu habité : prairie, terre battue là où l'on passe (rouge des sommets) et roche sur
// les pentes. Le bord entre l'herbe et la terre suit les brins de la texture, pas une ligne.
// Trois lectures de texture par pixel (projection d'en haut), pas de calcul de lumière à part.

uniform sampler2D prairie_texture : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D battue_texture : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D pente_texture : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 prairie_tint : source_color = vec4(1.0);
uniform vec4 battue_tint : source_color = vec4(1.0);
uniform vec4 pente_tint : source_color = vec4(1.0);
uniform float prairie_sourde = 0.0; // de nuit, l'œil perd les couleurs : 0 peinte, 1 grise
uniform float prairie_scale = 0.3;
uniform float battue_scale = 0.4;
uniform float pente_scale = 0.25;
uniform float steep_from = 0.12;
uniform float steep_to = 0.3;

varying vec3 world_pos;
varying float slope;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	slope = 1.0 - normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz).y;
}

void fragment() {
	vec2 at = world_pos.xz;
	vec3 grass = texture(prairie_texture, at * prairie_scale).rgb;
	float blade = dot(grass, vec3(0.4, 0.45, 0.15)) - 0.45;
	grass = mix(grass, vec3(dot(grass, vec3(0.3, 0.5, 0.2))), prairie_sourde);
	vec3 dirt = texture(battue_texture, at * battue_scale).rgb;
	vec3 rock = texture(pente_texture, at * pente_scale).rgb;
	// Les brins clairs résistent, les creux sombres cèdent à la terre.
	float worn = smoothstep(0.35, 0.65, COLOR.r - blade * 0.7);
	// Grandes taches douces : la répétition des textures ne se lit plus.
	float patch_tone = 0.88 + 0.12 * sin(at.x * 0.21 + sin(at.y * 0.17) * 2.0)
		* sin(at.y * 0.26 + sin(at.x * 0.13) * 2.0);
	vec3 color = mix(grass * prairie_tint.rgb, dirt * battue_tint.rgb, worn) * patch_tone;
	color = mix(color, rock * pente_tint.rgb, smoothstep(steep_from, steep_to, slope));
	ALBEDO = color;
	ROUGHNESS = 0.96;
	SPECULAR = 0.2;
}
