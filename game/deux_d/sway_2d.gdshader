shader_type canvas_item;
// Tissu et feuillage peints qui respirent dans leur rectangle : rien ne bouge sur les bords (la
// peinture n'a pas de fond derrière eux), tout ondule au milieu ; le tissu prend aussi des plis de lumière.

uniform vec4 zone;  // x, y, largeur, hauteur (px de la peinture)
uniform float amplitude = 3.0;
uniform float fold = 0.0;  // plis de lumière du tissu
uniform float phase = 0.0;
uniform vec2 blow = vec2(0.0);  // souffle d'un coup (px de la peinture), au combat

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
	vec2 k = (p - zone.xy) / zone.zw;
	float win = smoothstep(0.0, 0.3, k.x) * smoothstep(1.0, 0.7, k.x) * smoothstep(0.0, 0.25, k.y) * smoothstep(1.0, 0.8, k.y);
	float t = TIME + phase;
	float gust = 0.55 + 0.45 * sin(t * 0.37 + phase);
	vec2 d;
	if (fold > 0.0) {
		d = vec2(sin(k.y * 7.0 - t * 2.1 + k.x * 1.5), 0.0);
	} else {
		d = vec2(noise(p * 0.022 + vec2(t * 0.75, 0.0)) - 0.5, noise(p * 0.022 + vec2(19.0, t * 0.6)) - 0.5) * 2.0;
	}
	// Le haut plie plus que le pied ; chaque touffe répond avec un léger retard.
	vec2 whip = blow * mix(1.0, 0.35, k.y) * (0.75 + 0.5 * noise(p * 0.03));
	vec3 c = texture(TEXTURE, (p + (d * amplitude * gust - whip) * win) * TEXTURE_PIXEL_SIZE).rgb;
	c *= 1.0 + cos(k.y * 7.0 - t * 2.1 + k.x * 1.5) * fold * win;
	// Bords transparents : deux zones qui se chevauchent ne s'effacent pas l'une l'autre en rectangle.
	COLOR = vec4(c, smoothstep(0.0, 0.5, win));
}
