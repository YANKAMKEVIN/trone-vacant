shader_type canvas_item;
render_mode unshaded;
// Flamme peinte qui danse : la peinture est relue en montant et en ondulant, mais seuls les pixels
// couleur de feu changent (le bord de la vasque ne se tord pas).

uniform vec2 base;    // braises, px de la peinture
uniform vec2 extent;  // demi-largeur, hauteur de la zone
// Teinte du moment (nuit, aube) : la vasque la prend, pas la flamme, qui est sa propre lumière.
uniform vec3 ambient = vec3(1.0);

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

float fire(vec3 c) {
	return smoothstep(0.30, 0.55, c.r - c.b) * smoothstep(0.80, 0.95, c.r);
}

void fragment() {
	vec2 px = 1.0 / TEXTURE_PIXEL_SIZE;
	vec2 at = UV * px;
	float s = extent.x / 27.0;
	vec2 q = (at - base) / s;
	vec2 p = at / s;
	float up = clamp((8.0 - q.y) / 34.0, 0.0, 1.0);
	float inside = smoothstep(1.0, 0.55, length((q + vec2(0.0, 10.0)) / vec2(21.0, 27.0))) * smoothstep(6.0, -4.0, q.y);
	float t = TIME;
	vec2 d = vec2((noise(vec2(p.x * 0.09, p.y * 0.09 + t * 4.5)) - 0.5) * 13.0,
		(noise(vec2(p.x * 0.12 + 5.0, p.y * 0.06 + t * 5.5)) - 0.5) * 15.0) * up * inside;
	vec3 c = texture(TEXTURE, UV).rgb;
	vec3 moved = texture(TEXTURE, UV + d * s / px).rgb;
	vec3 seen = mix(c, moved, max(fire(c), fire(moved)));
	float hot = smoothstep(0.72, 0.90, min(seen.r, seen.g));  // cœur blanc de la flamme
	// Hors de la flamme, rien n'est repeint : la zone rectangulaire effaçait la brume autour des torches.
	float flame = max(max(fire(c), fire(moved)), hot * inside);
	COLOR = vec4(seen * mix(ambient, vec3(1.0), max(fire(seen), hot)), COLOR.a * smoothstep(0.0, 0.35, flame));
}
