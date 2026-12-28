// Ciel peint d'un lieu en plein air : une peinture à la gouache par région et par moment
// (bande de ciel à 360°, répétée `tours` fois), recolorée vers le ciel du moment (données) pour
// s'accorder avec la lumière cuite et le soleil ; une seconde couche de nuages, tirée de la même
// peinture, plus grosse et plus rapide, donne la profondeur ; soleil peint en halo, lune peinte
// et étoiles de la peinture la nuit. Au-dessus de la bande, le zénith reprend la couleur du haut
// de la peinture ; sous l'horizon, la brume puis le sol.
//
// Coût mobile : deux à trois lectures de texture par pixel de ciel visible, aucun calcul de
// lumière. Le temps vient d'un paramètre global (`ciel_temps`) : il ne marque pas le ciel comme
// changé, donc la carte de reflets (inutilisée) n'est jamais recalculée à chaque image.
shader_type sky;
render_mode use_debanding;

global uniform float ciel_temps;

uniform sampler2D peinture : source_color, filter_linear, repeat_enable;
uniform bool a_peinture = false;
// Ciel du moment (données de la région).
uniform vec4 haut : source_color = vec4(0.37, 0.56, 0.82, 1.0);
uniform vec4 horizon : source_color = vec4(0.85, 0.89, 0.93, 1.0);
uniform vec4 sol : source_color = vec4(0.34, 0.36, 0.37, 1.0);
// Couleurs moyennes du haut et du bas de la peinture (mesurées à l'import).
uniform vec4 peint_haut : source_color = vec4(1.0);
uniform vec4 peint_bas : source_color = vec4(1.0);
// Part de la correction vers le ciel du moment (0 : peinture brute, 1 : couleurs des données).
uniform float accord : hint_range(0.0, 1.0) = 0.6;
uniform float tours = 2.0;
// Hauteur couverte par la peinture, en part de l'angle horizon → zénith.
uniform float bande = 0.62;
// Dérive des nuages, en tours de ciel par seconde (couche du fond et couche proche).
uniform float derive = 0.0004;
uniform float derive_proche = 0.0012;
uniform float proche = 0.55;
uniform float energie = 1.0;
// Étoiles affinées : rayon, en pixels de la peinture, dont chaque point clair rétrécit (0 : telles que peintes).
uniform float etoiles = 0.0;
// Astre : direction vers lui, couleur et halo ; lune peinte la nuit.
uniform vec3 astre_direction = vec3(0.0, 0.7, -0.7);
uniform vec4 astre_couleur : source_color = vec4(1.0, 0.95, 0.85, 1.0);
uniform float halo = 0.35;
uniform bool nuit = false;
uniform sampler2D lune : source_color, filter_linear;
// Sans lune peinte : un disque clair, assombri au bord, aux mers plus sombres.
uniform bool a_lune = false;
uniform float lune_rayon = 0.045;
uniform float lune_eclat = 1.6; // au-delà de 1, le disque blanchit et perd ses mers

vec3 painted(vec2 uv) {
	return textureLod(peinture, uv, 0.0).rgb;
}

// La plus sombre des cinq lectures voisines : les étoiles maigrissent. Jamais sous [fond], le ciel moyen à cette
// hauteur : le cerne sombre peint autour d'une étoile ne s'étale pas.
vec3 fine(vec2 uv, vec3 fond) {
	vec2 e = etoiles / vec2(textureSize(peinture, 0));
	vec3 cross_ = min(min(painted(uv + vec2(e.x, 0.0)), painted(uv - vec2(e.x, 0.0))),
		min(painted(uv + vec2(0.0, e.y)), painted(uv - vec2(0.0, e.y))));
	vec3 here = painted(uv);
	return max(min(here, cross_), min(here, fond));
}

void sky() {
	vec3 dir = normalize(EYEDIR);
	// Hauteur : 0 à l'horizon, 1 au zénith.
	float up = asin(clamp(dir.y, -1.0, 1.0)) / (PI * 0.5);
	vec3 gradient = mix(horizon.rgb, haut.rgb, smoothstep(0.0, 0.8, max(up, 0.0)));
	vec3 color = gradient;
	if (AT_CUBEMAP_PASS || !a_peinture) {
		color = gradient;
	} else {
		float around = atan(dir.x, -dir.z) / (2.0 * PI) + 0.5;
		float v = clamp(1.0 - max(up, 0.0) / bande, 0.002, 0.998);
		vec2 far_uv = vec2(around * tours + ciel_temps * derive, v);
		vec3 base = etoiles > 0.0 ? fine(far_uv, mix(peint_bas.rgb, peint_haut.rgb, 1.0 - v)) : painted(far_uv);
		// Couche proche : la même peinture, plus grande et plus rapide, gardée là où elle est plus
		// claire que son ciel (les nuages), basse sur l'horizon ; un nombre entier de tours, sans couture.
		vec2 near_uv = vec2(around * max(1.0, floor(tours * 0.5)) + ciel_temps * derive_proche + 0.37,
			clamp(0.45 + v * 0.55, 0.002, 0.998));
		vec3 near = painted(near_uv);
		vec3 sky_at = mix(peint_bas.rgb, peint_haut.rgb, 1.0 - near_uv.y);
		float cloud = smoothstep(0.03, 0.16, dot(near - sky_at, vec3(0.3, 0.5, 0.2)));
		cloud *= proche * smoothstep(0.0, 0.08, up) * (1.0 - smoothstep(0.25, 0.5, up));
		base = mix(base, near, cloud);
		// Accord avec le ciel du moment : rapport couleur voulue / couleur peinte, par hauteur.
		float h = 1.0 - v;
		vec3 want = mix(horizon.rgb, haut.rgb, h);
		vec3 had = max(mix(peint_bas.rgb, peint_haut.rgb, h), vec3(0.02));
		base *= mix(vec3(1.0), clamp(want / had, vec3(0.6), vec3(1.6)), accord);
		// Zénith : au-dessus de la bande, la couleur du haut de la peinture, accordée.
		vec3 zenith = peint_haut.rgb * mix(vec3(1.0), clamp(haut.rgb / max(peint_haut.rgb,
			vec3(0.02)), vec3(0.6), vec3(1.6)), accord);
		color = mix(base, zenith, smoothstep(bande * 0.75, bande, up));
		color *= energie;
	}
	// Sous l'horizon : brume de l'horizon, puis sol.
	color = mix(color, mix(horizon.rgb, sol.rgb, smoothstep(0.0, 0.25, -up)),
		smoothstep(0.0, -0.03, up));
	float facing = dot(dir, normalize(astre_direction));
	if (nuit) {
		vec3 m = normalize(astre_direction);
		vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), m));
		vec3 top = cross(m, right);
		vec2 uv = vec2(dot(dir, right), -dot(dir, top)) / lune_rayon * 0.5 + 0.5;
		if (facing > 0.0 && uv.x > 0.0 && uv.x < 1.0 && uv.y > 0.0 && uv.y < 1.0) {
			vec2 c = (uv - 0.5) * 2.0;
			vec3 moon = vec3(0.93, 0.91, 0.86) * (0.7 + 0.3 * sqrt(max(0.0, 1.0 - dot(c, c))));
			moon *= 1.0 - 0.18 * smoothstep(0.35, 0.0, length(c - vec2(-0.25, -0.2)))
				- 0.12 * smoothstep(0.25, 0.0, length(c - vec2(0.3, 0.15)));
			if (a_lune) {
				moon = texture(lune, uv).rgb;
			}
			float disc = smoothstep(0.5, 0.47, length(uv - 0.5));
			color = mix(color, moon * astre_couleur.rgb * lune_eclat, disc);
		}
		color += astre_couleur.rgb * pow(max(facing, 0.0), 300.0) * halo * 0.6;
	} else {
		// Soleil peint : un disque doux dans un large halo, jamais aveuglant.
		float disc = smoothstep(0.9993, 0.9997, facing);
		color += astre_couleur.rgb * (pow(max(facing, 0.0), 40.0) * halo + disc * 1.2);
	}
	COLOR = color;
}
