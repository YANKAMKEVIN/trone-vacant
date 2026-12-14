shader_type canvas_item;
// Filtre doux du mode photo (palette d'Ekondo, data/ui/photo.json) : saturation, contraste,
// teinte multipliée en douceur et vignette. Une seule passe plein écran, seulement pendant le
// mode photo (le monde est figé : aucun coût en jeu).

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform vec4 tint : source_color = vec4(1.0);
uniform float strength : hint_range(0.0, 1.0) = 0.0;
uniform float saturation = 1.0;
uniform float contrast = 1.0;
uniform float vignette : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec3 c = textureLod(screen_texture, SCREEN_UV, 0.0).rgb;
	float luma = dot(c, vec3(0.2126, 0.7152, 0.0722));
	c = mix(vec3(luma), c, saturation);
	c = (c - 0.5) * contrast + 0.5;
	// Teinte : on éclaire les ombres vers la couleur et on garde les hautes lumières.
	// La teinte est ramenée à sa plus forte composante : elle colore sans assombrir l'image.
	vec3 hue = tint.rgb / max(max(tint.r, tint.g), max(tint.b, 0.001));
	vec3 toned = mix(c * hue, c, smoothstep(0.55, 1.0, luma));
	c = mix(c, toned, strength);
	vec2 d = UV - 0.5;
	float v = smoothstep(0.85, 0.25, length(d * vec2(1.15, 1.0)));
	c *= mix(1.0, v, vignette);
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
