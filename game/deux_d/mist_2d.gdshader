shader_type canvas_item;
// Brume légère qui dérive au ras du sol, fondue sur les bords de sa zone : rien que de la couleur
// et de la transparence, la peinture n'est pas relue.

uniform vec4 zone;  // x, y, largeur, hauteur (px de la peinture)
uniform vec4 tint : source_color = vec4(0.98, 0.90, 0.88, 1.0);
uniform float density = 0.34;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 p = UV / TEXTURE_PIXEL_SIZE;
	vec2 q = vec2(p.x * 0.0031 - TIME * 0.09, p.y * 0.0068 + TIME * 0.012);
	float n = noise(q) * 0.58 + noise(q * 2.1 + 7.0) * 0.42;
	vec2 k = (p - zone.xy) / zone.zw;
	float edge = smoothstep(0.0, 0.25, k.y) * smoothstep(1.0, 0.8, k.y) * smoothstep(0.0, 0.08, k.x) * smoothstep(1.0, 0.92, k.x);
	COLOR = vec4(tint.rgb, smoothstep(0.45, 0.80, n) * edge * density);
}
