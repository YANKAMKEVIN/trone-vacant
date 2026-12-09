shader_type canvas_item;
// Portrait en médaillon : disque net au bord, assombri vers l'anneau (lumière du palais).
uniform float feather = 0.012;
uniform float vignette = 0.45;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float d = distance(UV, vec2(0.5));
	c.rgb *= mix(1.0, 1.0 - vignette, smoothstep(0.28, 0.5, d));
	c.a *= 1.0 - smoothstep(0.5 - feather, 0.5, d);
	COLOR = c * COLOR;
}
