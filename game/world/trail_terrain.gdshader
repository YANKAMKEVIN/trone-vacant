shader_type spatial;
// Terrain d'un lieu tracé : l'herbe (ou la terre) sur le plat, projetée d'en haut ; la roche sur
// les pentes raides (talus, parois des ravins), projetée sur trois axes. Quatre lectures de
// texture par pixel, pas de calcul de lumière particulier : bon marché sur mobile.

uniform sampler2D flat_texture : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D steep_texture : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 flat_tint : source_color = vec4(1.0);
uniform vec4 steep_tint : source_color = vec4(1.0);
// Répétitions par mètre de chaque texture.
uniform float flat_scale = 0.33;
uniform float steep_scale = 0.33;
// Pente (1 - normale.y) où la roche commence et où elle couvre tout.
uniform float steep_from = 0.18;
uniform float steep_to = 0.42;
uniform float roughness_value = 0.95;

varying vec3 world_pos;
varying vec3 world_normal;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 flat_color = texture(flat_texture, world_pos.xz * flat_scale).rgb * flat_tint.rgb;
	vec3 n = abs(world_normal);
	vec3 w = pow(n, vec3(4.0));
	w /= (w.x + w.y + w.z);
	vec3 steep_color = (texture(steep_texture, world_pos.zy * steep_scale).rgb * w.x
		+ texture(steep_texture, world_pos.xz * steep_scale).rgb * w.y
		+ texture(steep_texture, world_pos.xy * steep_scale).rgb * w.z) * steep_tint.rgb;
	float steep = smoothstep(steep_from, steep_to, 1.0 - world_normal.y);
	ALBEDO = mix(flat_color, steep_color, steep);
	ROUGHNESS = roughness_value;
}
