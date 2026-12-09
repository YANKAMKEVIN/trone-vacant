// Reflet du cadre d'écran (piste « palais ») : une bande claire traverse l'écran en diagonale
// toutes les « period » secondes et n'allume que les veines turquoise du laiton.
shader_type canvas_item;

uniform float period = 7.0;
uniform float width = 0.07;
uniform vec4 glow : source_color = vec4(0.62, 1.0, 0.95, 1.0);

void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	float turquoise = clamp(((c.g + c.b) * 0.5 - c.r) * 2.5, 0.0, 1.0);
	float pos = fract(TIME / period) * 1.6 - 0.3;
	float x = (SCREEN_UV.x + SCREEN_UV.y * 0.35) / 1.35;
	float band = smoothstep(width, 0.0, abs(x - pos));
	c.rgb += glow.rgb * turquoise * band * 1.4;
	COLOR = c;
}
