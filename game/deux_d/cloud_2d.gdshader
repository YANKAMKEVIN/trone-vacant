shader_type canvas_item;
// Nuées déjà peintes (mer de nuages, brume d'un ravin, fumée) qui coulent : la peinture est relue en
// glissant, deux phases fondues l'une dans l'autre, sans couture. Seuls les pixels couleur de nuée
// bougent, et ils ne relisent que de la nuée : rochers, arbres et murs restent nets et immobiles.

uniform vec2 flow = vec2(80.0, 0.0);  // trajet d'une phase, px de la peinture
uniform float period = 9.0;
uniform vec3 key;
uniform float tolerance = 0.36;
uniform float swell = 0.07;
uniform vec4 fade = vec4(0.0);  // cadre de fondu (px) ; largeur nulle : aucun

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

float cloud(vec3 c) {
	return smoothstep(tolerance, tolerance * 0.5, distance(c, key));
}

void fragment() {
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec2 p = UV / px;
	vec3 c = texture(TEXTURE, UV).rgb;
	float here = cloud(c);
	if (fade.z > 0.0) {
		vec2 to_edge = min(p - fade.xy, fade.xy + fade.zw - p);
		here *= smoothstep(0.0, 60.0, min(to_edge.x, to_edge.y));
	}
	float drift = noise(p * 0.006);
	float a = fract(TIME / period + drift);
	float b = fract(a + 0.5);
	vec2 curl = (vec2(noise(p * 0.011 + TIME * 0.10), noise(p * 0.011 + 31.0 - TIME * 0.08)) - 0.5) * 16.0;
	vec3 ca = texture(TEXTURE, (p - flow * (a - 0.5) + curl) * px).rgb;
	vec3 cb = texture(TEXTURE, (p - flow * (b - 0.5) + curl) * px).rgb;
	ca = mix(c, ca, cloud(ca));
	cb = mix(c, cb, cloud(cb));
	vec3 moved = mix(ca, cb, abs(a * 2.0 - 1.0));
	vec2 m = p - normalize(flow) * TIME * 22.0;
	moved += (noise(m * 0.007) * 0.6 + noise(m * 0.017) * 0.4 - 0.5) * swell * 2.0;
	COLOR = vec4(mix(c, moved, here), 1.0);
}
