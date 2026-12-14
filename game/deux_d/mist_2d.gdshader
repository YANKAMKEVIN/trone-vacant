shader_type canvas_item;
// Brume légère qui dérive, fondue sur les bords de sa zone. Avec une teinte de référence (`key`),
// elle ne se pose que là où la peinture est déjà brumeuse : elle passe derrière rochers et murs.

uniform vec4 zone;  // x, y, largeur, hauteur (px de la peinture)
uniform vec4 tint : source_color = vec4(0.98, 0.90, 0.88, 1.0);
uniform float density = 0.34;
uniform vec2 wind = vec2(29.0, -2.0);  // px de la peinture par seconde
uniform vec3 key = vec3(0.0);
uniform float tolerance = 0.0;  // 0 : partout dans la zone
uniform vec4 walker = vec4(-9999.0);  // marcheur (xy) et sa traîne (zw), px de la peinture
uniform float opening = 95.0;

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
	vec2 m = p - wind * TIME;
	// Grain tourné d'une octave à l'autre et replié sur lui-même : sans cela, la brume dessine des carrés.
	const mat2 TURN = mat2(vec2(0.80, 0.60), vec2(-0.60, 0.80));
	vec2 q = TURN * vec2(m.x * 0.0029, m.y * 0.0062);
	q += (vec2(noise(q * 1.7 + 11.0), noise(q * 1.7 + 47.0)) - 0.5) * 0.9;
	float n = noise(q) * 0.5 + noise(TURN * q * 2.1 + vec2(7.0, 7.0 + TIME * 0.05)) * 0.32
		+ noise(TURN * TURN * q * 4.3 + 23.0) * 0.18;
	vec2 k = (p - zone.xy) / zone.zw;
	float edge = smoothstep(0.0, 0.25, k.y) * smoothstep(1.0, 0.8, k.y) * smoothstep(0.0, 0.08, k.x) * smoothstep(1.0, 0.92, k.x);
	if (tolerance > 0.0) {
		edge *= smoothstep(tolerance, tolerance * 0.5, distance(texture(TEXTURE, UV).rgb, key));
	}
	// La nappe s'ouvre autour du marcheur et se referme derrière lui.
	vec2 flat_view = vec2(1.0, 1.6);
	edge *= mix(0.15, 1.0, smoothstep(opening * 0.35, opening, distance(p * flat_view, walker.xy * flat_view)));
	edge *= mix(0.5, 1.0, smoothstep(opening * 0.3, opening * 0.9, distance(p * flat_view, walker.zw * flat_view)));
	COLOR = vec4(tint.rgb, smoothstep(0.40, 0.74, n) * edge * density);
}
