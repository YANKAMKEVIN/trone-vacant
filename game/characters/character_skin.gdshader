shader_type spatial;
// Matériau des personnages : charte des peaux (docs/tech/peaux.md, data/personnages/peau.json).
// Une seule texture Meshy pour tout le corps ; le masque de peau (tools/assets/masque_peau.py)
// dit où est la peau. Sur la peau : teinte ramenée vers la teinte d'Ekondo du personnage,
// diffusion (lumière enveloppante qui rougit dans la transition ombre/lumière), brillance douce,
// lumière de contour chaude. Partout : brouillard plafonné, pour que la brume ne grise jamais
// un visage. Coût : un éclairage par lumière comme le matériau standard, aucune passe en plus.
render_mode blend_mix, depth_draw_opaque, cull_back;

global uniform vec4 perso_brouillard;          // rgb : couleur, a : densité
global uniform vec4 perso_brouillard_hauteur;  // x : hauteur, y : densité en hauteur, z : 1 si actif

uniform sampler2D albedo_texture : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D masque_peau : hint_default_black, filter_linear_mipmap, repeat_enable;
uniform vec3 teinte_cible : source_color = vec3(0.36, 0.2, 0.13);
uniform float correction : hint_range(0.0, 1.0) = 0.5;
uniform float peau_rugosite : hint_range(0.0, 1.0) = 0.42;
uniform float peau_brillance : hint_range(0.0, 1.0) = 0.5;
uniform float peau_enveloppe : hint_range(0.0, 1.0) = 0.45;
uniform vec3 peau_diffusion : source_color = vec3(0.85, 0.32, 0.2);
uniform vec3 contour_couleur : source_color = vec3(1.0, 0.72, 0.45);
uniform float contour_force : hint_range(0.0, 4.0) = 0.9;
uniform float contour_puissance : hint_range(0.5, 8.0) = 3.0;
uniform float rebond : hint_range(0.0, 0.5) = 0.1;
uniform float tissu_rugosite : hint_range(0.0, 1.0) = 0.82;
uniform float tissu_enveloppe : hint_range(0.0, 1.0) = 0.2;
uniform float brouillard_part : hint_range(0.0, 1.0) = 0.55;
uniform float brouillard_max : hint_range(0.0, 1.0) = 0.3;
// Planche de contrôle : 1 = le personnage rend son masque de peau en blanc pur (mesures).
uniform float vue_masque : hint_range(0.0, 1.0) = 0.0;

varying float v_peau;
varying vec3 v_monde;

float luminance(vec3 c) {
	return dot(c, vec3(0.2126, 0.7152, 0.0722));
}

void vertex() {
	v_monde = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 base = texture(albedo_texture, UV).rgb;
	float peau = texture(masque_peau, UV).r;
	v_peau = peau;
	// Teinte : la couleur d'Ekondo à la clarté exacte du texel. La charte corrige la teinte
	// (moins orange, moins cireuse) mais ne pâlit ni n'assombrit jamais une peau.
	float rapport = luminance(base) / max(luminance(teinte_cible), 0.001);
	vec3 corrigee = clamp(teinte_cible * rapport, 0.0, 1.0);
	ALBEDO = mix(base, corrigee, peau * correction);
	ROUGHNESS = mix(tissu_rugosite, peau_rugosite, peau);
	// Reflet du ciel et des lieux : faible, sinon le ciel du jour délave une peau foncée.
	SPECULAR = mix(0.3, 0.25, peau);
	if (vue_masque > 0.5) {
		ALBEDO = vec3(0.0);
		EMISSION = vec3(step(0.5, peau));
		ROUGHNESS = 1.0;
		SPECULAR = 0.0;
		FOG = vec4(0.0);
	} else {
		// Rebond : la lumière renvoyée par le sol et les vêtements ; une peau foncée n'est
		// jamais un trou noir, même loin des torches.
		EMISSION = ALBEDO * peau * rebond;
		// Brouillard plafonné (même loi que l'environnement : profondeur, puis hauteur).
		float dist = length(VERTEX);
		float part = 1.0 - exp(-dist * perso_brouillard.a);
		if (perso_brouillard_hauteur.z > 0.5) {
			float h = 1.0 - exp(min(0.0, (v_monde.y - perso_brouillard_hauteur.x) * perso_brouillard_hauteur.y));
			part = max(part, h);
		}
		FOG = vec4(perso_brouillard.rgb, min(part * brouillard_part, brouillard_max));
	}
}

void light() {
	if (vue_masque < 0.5) {
		float ndl = dot(NORMAL, LIGHT);
		float enveloppe = mix(tissu_enveloppe, peau_enveloppe, v_peau);
		float diffus = clamp((ndl + enveloppe) / (1.0 + enveloppe), 0.0, 1.0);
		// Diffusion sous la peau : la transition vers l'ombre se teinte de rouge chaud.
		float transition = 1.0 - smoothstep(-enveloppe, 0.45, ndl);
		vec3 teinte = mix(vec3(1.0), peau_diffusion * 1.6, transition * v_peau * 0.6);
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * ATTENUATION * diffus * teinte;
		// Brillance douce (GGX, F0 de la peau) : c'est elle qui fait vivre une peau foncée.
		vec3 h = normalize(LIGHT + VIEW);
		float ndh = max(dot(NORMAL, h), 0.0);
		float ndv = max(dot(NORMAL, VIEW), 0.001);
		float r = mix(tissu_rugosite, peau_rugosite, v_peau);
		float a2 = r * r * r * r;
		float d = a2 / (PI * pow(ndh * ndh * (a2 - 1.0) + 1.0, 2.0));
		float fresnel = 0.028 + 0.972 * pow(1.0 - max(dot(h, VIEW), 0.0), 5.0);
		float brillance = mix(0.15, peau_brillance, v_peau);
		SPECULAR_LIGHT += LIGHT_COLOR / PI * ATTENUATION * d * fresnel * brillance * max(ndl, 0.0);
		// Contour : les bords tournés vers la lumière s'allument d'or chaud, surtout à contre-jour.
		float bord = pow(1.0 - ndv, contour_puissance);
		float face = clamp(ndl + 0.35, 0.0, 1.0);
		float contre_jour = 0.5 + 0.5 * clamp(dot(LIGHT, -VIEW), 0.0, 1.0);
		SPECULAR_LIGHT += LIGHT_COLOR / PI * ATTENUATION * contour_couleur * bord * face * contre_jour
			* contour_force * mix(0.4, 1.0, v_peau);
	}
}
