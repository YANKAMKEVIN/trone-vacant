// Corps commun des matériaux de personnages (inclus par character_skin.gdshader et
// character_hair_cards.gdshader).
// Matériau des personnages : charte des peaux (docs/tech/peaux.md, data/personnages/peau.json).
// Une seule texture Meshy pour tout le corps ; le masque de peau (tools/assets/masque_peau.py)
// dit où est la peau. Sur la peau : teinte ramenée vers la teinte d'Ekondo du personnage,
// diffusion (lumière enveloppante qui rougit dans la transition ombre/lumière), brillance douce,
// lumière de contour chaude. Partout : brouillard plafonné, pour que la brume ne grise jamais
// un visage. Coût : un éclairage par lumière comme le matériau standard, aucune passe en plus.

global uniform vec4 perso_brouillard;          // rgb : couleur, a : densité
global uniform vec4 perso_brouillard_hauteur;  // x : hauteur, y : densité en hauteur, z : 1 si actif

uniform sampler2D albedo_texture : source_color, filter_linear_mipmap, repeat_enable;
// Une tenue alternative peut conserver le visage et les cheveux du corps original.
uniform sampler2D tenue_origine : source_color, filter_linear_mipmap, repeat_enable;
uniform float tete_origine_y = -10000.0;
uniform sampler2D masque_peau : hint_default_black, filter_linear_mipmap, repeat_enable;
uniform vec3 teinte_cible : source_color = vec3(0.36, 0.2, 0.13);
uniform float correction : hint_range(0.0, 1.0) = 0.5;
// Plafond de clarté de la peau, en part de la teinte cible : une texture trop claire est ramenée
// vers sa teinte d'Ekondo (sinon le plein jour la délave).
uniform float clarte_max : hint_range(1.0, 3.0) = 1.05;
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
// Cheveux (canal vert du masque) : crépus, mats, un reflet de velours sur les bords et un halo
// à contre-jour ; un relief fin de boucles casse l'aspect pâte à modeler du modèle sculpté.
uniform float cheveux_clarte : hint_range(0.3, 1.5) = 0.85;
uniform float cheveux_saturation : hint_range(0.0, 2.0) = 1.05;
uniform float cheveux_rugosite : hint_range(0.0, 1.0) = 0.7;
uniform float cheveux_brillance : hint_range(0.0, 1.0) = 0.2;
uniform vec3 cheveux_reflet : source_color = vec3(0.63, 0.42, 0.24);
uniform float cheveux_velours : hint_range(0.0, 2.0) = 0.5;
uniform float cheveux_relief : hint_range(0.0, 1.0) = 0.35;
uniform float cheveux_frequence : hint_range(10.0, 600.0) = 160.0;
// Coiffure HD en mèches modélisées (docs/tech/coiffure.md) : 1 sur ses surfaces. Ses tubes fins
// sont presque tout en bords : contour et velours y sont ramenés à [meches_reflet], et le relief
// de bruit (fait pour les coiffures sculptées) à [meches_reflet] aussi.
uniform float meches : hint_range(0.0, 1.0) = 0.0;
uniform float meches_reflet : hint_range(0.0, 1.0) = 0.3;
// Mèches plates peintes (character_hair_cards.gdshader) : seuil de transparence de la texture.
uniform float cartes_seuil : hint_range(0.0, 1.0) = 0.5;
// Matières lues dans la texture (hors peau et cheveux), sans carte en plus : l'or et le laiton
// (teinte dorée, saturée, claire) deviennent du métal, le cuir (brun sombre) un reflet gras et
// serré. Avant, tout rendait comme du tissu mat.
uniform float metal_force : hint_range(0.0, 1.0) = 0.8;
uniform float metal_rugosite : hint_range(0.05, 1.0) = 0.3;
uniform float metal_eclat : hint_range(0.0, 4.0) = 1.4;
uniform float cuir_rugosite : hint_range(0.05, 1.0) = 0.5;
uniform float cuir_brillance : hint_range(0.0, 1.0) = 0.45;
// Planche de contrôle : 1 = le personnage rend son masque de peau en blanc pur (mesures).
uniform float vue_masque : hint_range(0.0, 1.0) = 0.0;

#ifndef CARTES
#include "res://game/characters/face_warp.gdshaderinc"
#else
const float visage_vivant = 0.0;
#endif

varying float v_peau;
varying float v_cheveux;
varying float v_metal;
varying float v_cuir;
varying vec3 v_monde;
varying vec3 v_corps;  // repère du maillage, après l'animation

// Teinte, saturation, valeur d'une couleur (x : 0..1).
vec3 teinte_sv(vec3 c) {
	float mx = max(c.r, max(c.g, c.b));
	float mn = min(c.r, min(c.g, c.b));
	float d = mx - mn;
	float h = 0.0;
	if (d > 0.0001) {
		if (mx == c.r) h = mod((c.g - c.b) / d, 6.0);
		else if (mx == c.g) h = (c.b - c.r) / d + 2.0;
		else h = (c.r - c.g) / d + 4.0;
		h /= 6.0;
	}
	return vec3(h, mx > 0.0001 ? d / mx : 0.0, mx);
}

float luminance(vec3 c) {
	return dot(c, vec3(0.2126, 0.7152, 0.0722));
}

// Bruit de valeur 2D, lissé : les boucles du relief des cheveux.
float bruit(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = fract(sin(dot(i, vec2(127.1, 311.7))) * 43758.5453);
	float b = fract(sin(dot(i + vec2(1.0, 0.0), vec2(127.1, 311.7))) * 43758.5453);
	float c = fract(sin(dot(i + vec2(0.0, 1.0), vec2(127.1, 311.7))) * 43758.5453);
	float d = fract(sin(dot(i + vec2(1.0, 1.0), vec2(127.1, 311.7))) * 43758.5453);
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void vertex() {
	v_corps = VERTEX;
	v_monde = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

// Le choix de texture précède la fermeture des paupières pour conserver les visages vivants.
vec3 tete_de_la_tenue(vec3 base, vec2 uv, vec2 dx, vec2 dy) {
	if (tete_origine_y > -9999.0 && v_corps.y > tete_origine_y - 0.015) {
		float head = smoothstep(tete_origine_y - 0.015, tete_origine_y + 0.015, v_corps.y);
		return mix(base, textureGrad(tenue_origine, uv, dx, dy).rgb, head);
	}
	return base;
}

void fragment() {
	vec2 lu = UV;
	float trou = 0.0;
	float lid = 0.0;
#ifndef CARTES
	if (visage_vivant > 1.5) {
		lu = visage_projete(UV, v_corps, trou, lid);
	} else if (visage_vivant > 0.5) {
		lu = visage(UV, trou);
	}
#endif
	vec3 base;
	vec2 masque;
	if (visage_vivant > 0.5) {
		// Pentes de la carte d'origine : une peinture qui glisse ne doit pas changer de finesse.
		vec2 pente_x = dFdx(UV);
		vec2 pente_y = dFdy(UV);
		base = textureGrad(albedo_texture, lu, pente_x, pente_y).rgb;
		base = tete_de_la_tenue(base, lu, pente_x, pente_y);
		masque = textureGrad(masque_peau, lu, pente_x, pente_y).rg;
#ifndef CARTES
		if (lid > 0.001) {
			base = mix(mix(base, paupiere_peau, min(lid, 1.0)), paupiere_peau * 0.22, clamp(lid - 1.0, 0.0, 1.0) * 0.8);
			masque = mix(masque, vec2(1.0, 0.0), min(lid, 1.0));
		}
#endif
	} else {
		base = texture(albedo_texture, UV).rgb;
		base = tete_de_la_tenue(base, UV, dFdx(UV), dFdy(UV));
		masque = texture(masque_peau, UV).rg;
	}
	float peau = masque.r;
	float cheveux = masque.g * (1.0 - peau);
	v_peau = peau;
	v_cheveux = cheveux;
	// Teinte : la couleur d'Ekondo à la clarté exacte du texel. La charte corrige la teinte
	// (moins orange, moins cireuse) mais ne pâlit jamais une peau ; seule une texture bien plus
	// claire que sa teinte est ramenée sous le plafond [clarte_max].
	float rapport = min(luminance(base) / max(luminance(teinte_cible), 0.001), clarte_max);
	vec3 corrigee = clamp(teinte_cible * rapport, 0.0, 1.0);
	ALBEDO = mix(base, corrigee, peau * correction);
#ifdef CARTES
	// `discard` et non ALPHA_SCISSOR : avec lui, dès qu'une lampe était proche, les mèches perdaient toute la
	// lumière du soleil (cheveux de Kamé noirs, 23 décembre 2026).
	if (texture(albedo_texture, UV).a < cartes_seuil) {
		discard;
	}
#endif
	// Cheveux : plus profonds et plus riches que la texture, jamais grisés.
	vec3 riche = mix(vec3(luminance(base)), base, cheveux_saturation) * cheveux_clarte;
	ALBEDO = mix(ALBEDO, clamp(riche, 0.0, 1.0), cheveux);
	// Matières : seulement là où il n'y a ni peau ni cheveux.
	vec3 tsv = teinte_sv(base);
	float libre = (1.0 - peau) * (1.0 - cheveux);
	float or_teinte = smoothstep(0.05, 0.08, tsv.x) * (1.0 - smoothstep(0.14, 0.18, tsv.x));
	float metal = or_teinte * smoothstep(0.4, 0.55, tsv.y) * smoothstep(0.42, 0.6, tsv.z) * libre;
	float cuir = (1.0 - smoothstep(0.3, 0.4, tsv.z)) * smoothstep(0.25, 0.4, tsv.y)
		* smoothstep(0.02, 0.05, tsv.x) * (1.0 - smoothstep(0.1, 0.14, tsv.x)) * libre * (1.0 - metal);
	v_metal = metal;
	v_cuir = cuir;
	ALBEDO = mix(ALBEDO, ALBEDO * vec3(1.12, 1.0, 0.8), metal);
	METALLIC = metal * metal_force;
	ROUGHNESS = mix(mix(mix(tissu_rugosite, peau_rugosite, peau), cheveux_rugosite, cheveux),
		mix(cuir_rugosite, metal_rugosite, metal), max(metal, cuir));
	// Reflet du ciel et des lieux : faible, sinon le ciel du jour délave une peau foncée.
	SPECULAR = mix(mix(0.3, 0.25, peau), 0.15, cheveux);
	if (cheveux > 0.01 && cheveux_relief > 0.0) {
		// Relief des boucles : la normale penche selon la pente d'un bruit fin (écran).
		vec2 q = UV * cheveux_frequence * mix(1.0, 0.25, meches);
		float n0 = bruit(q);
		vec2 pente = vec2(bruit(q + vec2(0.35, 0.0)) - n0, bruit(q + vec2(0.0, 0.35)) - n0);
		vec3 penche = normalize(NORMAL + (TANGENT * pente.x + BINORMAL * pente.y) * cheveux_relief * 4.0);
		NORMAL = normalize(mix(NORMAL, penche, cheveux));
		AO = mix(1.0, 0.75 + 0.25 * n0, cheveux);
		AO_LIGHT_AFFECT = 0.5;
	}
#ifndef CARTES
	if (trou > 0.001) {
		vec3 creux = mix(vec3(0.045, 0.012, 0.012), vec3(0.5, 0.45, 0.4), max(trou - 1.0, 0.0));
		ALBEDO = mix(ALBEDO, creux, min(trou, 1.0));
	}
#endif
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
		// Bornés à 1 : un rien au-dessus, `pow` d'un nombre négatif laissait un point noir sur les fronts.
		float ndv = clamp(dot(NORMAL, VIEW), 0.001, 1.0);
		float hdv = clamp(dot(h, VIEW), 0.0, 1.0);
		float r = mix(mix(tissu_rugosite, peau_rugosite, v_peau), cheveux_rugosite, v_cheveux);
		float a2 = r * r * r * r;
		float d = a2 / (PI * pow(ndh * ndh * (a2 - 1.0) + 1.0, 2.0));
		float fresnel = 0.028 + 0.972 * pow(1.0 - hdv, 5.0);
		float brillance = mix(mix(0.15, peau_brillance, v_peau), cheveux_brillance, v_cheveux);
		SPECULAR_LIGHT += LIGHT_COLOR / PI * ATTENUATION * d * fresnel * brillance * max(ndl, 0.0);
		// Métal : reflet serré et teinté, sans le voile de diffusion ; cuir : reflet gras.
		float rm = mix(metal_rugosite, cuir_rugosite, v_cuir);
		float a2m = pow(rm, 4.0);
		float dm = a2m / (PI * pow(ndh * ndh * (a2m - 1.0) + 1.0, 2.0));
		vec3 f0m = mix(vec3(0.04), ALBEDO, v_metal);
		vec3 fm = f0m + (1.0 - f0m) * pow(1.0 - hdv, 5.0);
		SPECULAR_LIGHT += LIGHT_COLOR / PI * ATTENUATION * dm * fm * max(ndl, 0.0)
			* (v_metal * metal_eclat + v_cuir * cuir_brillance);
		DIFFUSE_LIGHT -= LIGHT_COLOR / PI * ATTENUATION * diffus * teinte * v_metal * 0.6;
#ifndef CARTES
		// (Les mèches plates n'ont pas de vrais bords : ni contour ni velours.)
		// Contour : les bords tournés vers la lumière s'allument d'or chaud, surtout à contre-jour.
		float bord = pow(1.0 - ndv, contour_puissance);
		float face = clamp(ndl + 0.35, 0.0, 1.0);
		float contre_jour = 0.5 + 0.5 * clamp(dot(LIGHT, -VIEW), 0.0, 1.0);
		SPECULAR_LIGHT += LIGHT_COLOR / PI * ATTENUATION * contour_couleur * bord * face * contre_jour
			* contour_force * mix(0.4, 1.0, max(v_peau, v_cheveux)) * mix(1.0, meches_reflet, meches);
		// Velours des cheveux crépus : les boucles du bord accrochent la lumière, chaude.
		float velours = pow(1.0 - ndv, 2.0) * clamp(ndl + 0.5, 0.0, 1.0);
		SPECULAR_LIGHT += LIGHT_COLOR / PI * ATTENUATION * cheveux_reflet * velours * cheveux_velours
			* v_cheveux * mix(1.0, meches_reflet, meches);
#endif
	}
}
