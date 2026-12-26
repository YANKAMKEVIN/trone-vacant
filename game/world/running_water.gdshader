shader_type spatial;
// Eau vive (ruisseaux, canaux, torrents) et eau posée (marais, rizières) : rides qui suivent le
// courant, reflet du ciel, écume des rives et filets d'écume au fil de l'eau, ronds de pluie.
// Sans texture ni lecture de l'écran (budget du S21) : un bruit de valeur calculé ici.
// UV : mètres (x en travers, y le long du courant) ; UV2 : la même chose ramenée à 0..1.
render_mode blend_mix, depth_draw_never, cull_disabled, specular_schlick_ggx;

uniform vec4 shallow : source_color = vec4(0.44, 0.66, 0.63, 1.0);
uniform vec4 deep : source_color = vec4(0.12, 0.29, 0.29, 1.0);
uniform vec4 foam_color : source_color = vec4(0.93, 0.96, 0.94, 1.0);
uniform float speed = 0.9;        // m/s vers l'aval (0 : eau posée)
uniform float foam = 0.5;         // écume des rives et filets (0..1)
uniform float rain = 0.0;         // ronds de pluie (0..1)
uniform float opacity = 0.9;
uniform vec4 sky_tint : source_color = vec4(0.74, 0.84, 0.88, 1.0); // ciel reflété à l'horizon [D]
uniform float sheen = 0.35;       // part du ciel reflété sous un angle rasant (0 : eau mate)
uniform float caustics = 0.18;    // lueurs mouvantes sur le fond clair (0 : aucune)
uniform float banks = 1.0;        // 1 : ruisseau (rives sur les côtés) ; 0 : nappe (bords tout autour)
// Traînée de lune ([RunningWater], `lune`) : direction vers l'astre (monde) et force (0 : aucune).
uniform vec3 moon_direction = vec3(0.0, 0.2, -1.0);
uniform vec4 moon_color : source_color = vec4(0.8, 0.87, 1.0, 1.0);
uniform float moon_path = 0.0;
uniform float moon_edge = 0.988;  // cosinus du bord de la traînée : plus près de 1, plus étroite
uniform float glint = 0.7;        // éclat spéculaire (0.7 : plein jour)

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

// Surface de l'eau : deux couches de rides qui descendent le courant (une seule si l'eau dort).
float waves(vec2 p, float t) {
	vec2 a = p * vec2(1.6, 0.9) - vec2(0.0, t * speed * 1.1);
	vec2 b = p * vec2(2.9, 2.1) + vec2(t * 0.07, -t * (speed * 1.6 + 0.05));
	return noise(a) * 0.6 + noise(b) * 0.4;
}

// Lueurs du fond : mailles de lumière qui glissent et se déforment, vives dans les hauts-fonds.
float glow(vec2 p, float t) {
	vec2 a = p * 2.4 + vec2(t * 0.11, -t * 0.07) + noise(p * 1.3 + t * 0.15) * 0.8;
	vec2 b = p * 3.1 - vec2(t * 0.09, t * 0.12) + noise(p * 1.7 - t * 0.1) * 0.8;
	float ca = 1.0 - abs(noise(a) * 2.0 - 1.0);
	float cb = 1.0 - abs(noise(b) * 2.0 - 1.0);
	return pow(ca * cb, 3.0);
}

// Ronds de pluie : un anneau qui s'élargit dans chaque case, à son propre rythme.
float rings(vec2 p, float t) {
	vec2 cell = floor(p * 1.7);
	vec2 local = fract(p * 1.7) - 0.5;
	float phase = fract(t * 0.9 + hash(cell) * 7.0);
	vec2 offset = vec2(hash(cell + 3.1), hash(cell + 5.7)) - 0.5;
	float r = length(local - offset * 0.5);
	float ring = 1.0 - smoothstep(0.0, 0.05, abs(r - phase * 0.45));
	return ring * (1.0 - phase);
}

void fragment() {
	vec2 p = UV;
	float t = TIME;
	float e = 0.12;
	float h = waves(p, t);
	float hx = waves(p + vec2(e, 0.0), t);
	float hy = waves(p + vec2(0.0, e), t);
	// Fines rides par-dessus : un grain de surface qui accroche le soleil.
	float fine = noise(p * 7.0 + vec2(t * 0.3, -t * speed * 0.6)) * 0.5 + noise(p * 11.0 - vec2(t * 0.2, 0.0)) * 0.5;
	float fine_x = noise((p + vec2(e, 0.0)) * 7.0 + vec2(t * 0.3, -t * speed * 0.6)) * 0.5 + noise((p + vec2(e, 0.0)) * 11.0 - vec2(t * 0.2, 0.0)) * 0.5;
	float fine_y = noise((p + vec2(0.0, e)) * 7.0 + vec2(t * 0.3, -t * speed * 0.6)) * 0.5 + noise((p + vec2(0.0, e)) * 11.0 - vec2(t * 0.2, 0.0)) * 0.5;
	float ripple = rain * rings(p, t);
	vec3 bend = vec3(hx - h, 0.0, hy - h) * (2.2 + speed * 0.8) + vec3(ripple, 0.0, ripple) * 0.6
		+ vec3(fine_x - fine, 0.0, fine_y - fine) * 0.28 * (1.0 - smoothstep(6.0, 22.0, length(VERTEX)));
	vec3 world_normal = normalize(vec3(0.0, 1.0, 0.0) - bend);
	NORMAL = normalize((VIEW_MATRIX * vec4(world_normal, 0.0)).xyz);

	// Rives : distance au bord en travers (ruisseau) ou au bord le plus proche (nappe).
	float across = min(UV2.x, 1.0 - UV2.x);
	float around = min(across, min(UV2.y, 1.0 - UV2.y));
	float edge = mix(around * 6.0, across, banks);
	float fade = smoothstep(0.0, 0.06, edge);

	// Écume : le long des rives et en filets qui suivent le courant (plus vif s'il est rapide).
	float strand = noise(vec2(UV.x * 3.5, UV.y * 0.7 - t * speed * 1.2));
	float strands = smoothstep(0.72, 0.9, strand) * clamp(speed * 0.6, 0.0, 1.0);
	float bank_foam = (1.0 - smoothstep(0.0, 0.16, across)) * banks * (0.55 + 0.45 * h);
	float white = clamp((strands * 0.7 + bank_foam) * foam + ripple * 0.5, 0.0, 1.0);

	// Angle de vue : à pic on voit le fond (clair, lueurs), sous un angle rasant le ciel (miroir).
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float fresnel = pow(1.0 - facing, 4.0);
	float shallowness = smoothstep(0.25, 0.85, h) * 0.6 + (1.0 - fade) * 0.4;
	vec3 water = mix(deep.rgb, shallow.rgb, shallowness);
	water += caustics * glow(p, t) * shallow.rgb * facing * (0.35 + 0.65 * shallowness);
	water = mix(water, sky_tint.rgb, clamp(fresnel * sheen * 2.0, 0.0, 0.6));
	ALBEDO = mix(water, foam_color.rgb, white);
	if (moon_path > 0.0) {
		// L'eau sous la lune brille par éclats, dans l'axe de l'astre vu d'ici.
		vec2 ahead = normalize((INV_VIEW_MATRIX * vec4(-VIEW, 0.0)).xz);
		float axis = smoothstep(moon_edge, 1.0, dot(ahead, normalize(moon_direction.xz)));
		float spark = smoothstep(0.42, 0.72, h * 0.6 + fine * 0.4 + axis * 0.12);
		EMISSION = moon_color.rgb * axis * (0.12 + spark) * moon_path * fade;
	}
	ROUGHNESS = mix(0.04, 0.5, white);
	SPECULAR = glint;
	METALLIC = 0.0;
	ALPHA = clamp(opacity * fade + white * 0.3 + fresnel * 0.25, 0.0, 1.0);
}
