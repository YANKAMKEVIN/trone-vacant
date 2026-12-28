shader_type spatial;
// Voile d'eau qui tombe dans une vasque : filets étirés à deux échelles, qui accélèrent vers le bas, trous entre
// les filets, bords déchirés, écume à l'arrivée. UV2 en mètres : le dessin ne dépend pas de la taille du voile.
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

uniform vec4 couleur : source_color = vec4(0.87, 0.96, 0.96, 1.0);
uniform vec3 creux : source_color = vec3(0.20, 0.47, 0.58);
uniform float vitesse = 3.2;

float hash(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.5);
	return fract(p.x * p.y);
}

float grain(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	// La racine étire les filets vers le bas : l'eau y va plus vite.
	float fall = sqrt(max(UV2.y, 0.0)) * 2.4 - TIME * vitesse;
	float large = grain(vec2(UV2.x * 7.0 + 0.4 * grain(vec2(UV2.x * 3.0, fall * 0.5)), fall * 0.55));
	float fin = grain(vec2(UV2.x * 24.0, fall * 1.3));
	float filet = large * 0.6 + fin * 0.4;
	float bord = min(UV.x, 1.0 - UV.x) * 2.0;
	float tenue = smoothstep(0.0, 0.32, bord - 0.22 * fin * UV.y);
	float ecume = smoothstep(0.8, 1.0, UV.y + 0.08 * (fin - 0.5));
	float levre = 1.0 - smoothstep(0.0, 0.08, UV.y);
	ALBEDO = mix(mix(creux, couleur.rgb, smoothstep(0.3, 0.68, filet)), vec3(1.0), clamp(ecume * 0.8 + levre * 0.35 + smoothstep(0.66, 0.85, filet), 0.0, 1.0));
	ALPHA = COLOR.a * tenue * clamp(smoothstep(0.12, 0.55, filet) + 0.35 * (1.0 - UV.y) + ecume, 0.0, 1.0);
}
