shader_type spatial;
// Matière unique des pièces du vent (Hautes Savanes, tools/blender/jeu_savanes.py) : la couleur et
// l'occlusion sont dans les sommets ; UV.x = métal, 1 - UV.y = lueur. Le grain de la terre du dépôt est
// projeté sur ce qui n'est ni métal ni lumière, pour que rien ne soit lisse comme du plastique.
render_mode specular_schlick_ggx, cull_disabled;

uniform sampler2D grain : source_color, repeat_enable, filter_linear_mipmap;
// Énergie de la province : 1 = les machines vivent, 0 = tout est éteint.
// Un cristal rendu à un appareil le réveille sans rallumer toute la province.
instance uniform float secours = 0.0;
// Teinte locale des matières mates, sans modifier laiton et cristaux.
instance uniform vec4 teinte_mate : source_color = vec4(1.0);
// Patine réservée au dallage du toit : les cristaux, voiles et métaux gardent leur éclat.
instance uniform float patine_sol : hint_range(0.0, 1.0) = 0.0;
instance uniform float reflet_local : hint_range(0.0, 1.0) = 1.0;
instance uniform float eclat_local : hint_range(0.0, 1.0) = 1.0;
// Foyer narratif froid : seul le pigment des braises s'assombrit, pas le métal ni les murs.
instance uniform float braise_froide : hint_range(0.0, 1.0) = 0.0;
instance uniform float grain_braise : hint_range(0.0, 1.0) = 0.0;
instance uniform vec2 hauteur_braise = vec2(0.0);
uniform float energie : hint_range(0.0, 1.0) = 1.0;
uniform float eclat = 1.0;
// 1 : une lueur chaude (rouge plus fort que bleu) reste allumée quand l'énergie baisse.
uniform float feux_libres = 0.0;
// Retour des cristaux ([RegionEnergy]) : la lumière gagne le pays en cercle depuis un centre.
uniform float energie_repos = 0.0;
uniform vec3 vague_centre = vec3(0.0);
uniform float vague_rayon = 100000.0;
// Ciel du moment ([method KitWind.set_sky]) : ce que le laiton reflète, sans sonde ni texture.
uniform vec3 ciel_haut : source_color = vec3(0.35, 0.40, 0.55);
uniform vec3 horizon : source_color = vec3(0.95, 0.68, 0.45);
uniform vec3 sol : source_color = vec3(0.30, 0.18, 0.12);
uniform float reflet = 0.55;
uniform vec3 astre = vec3(0.0, 0.3, 1.0);
uniform vec3 astre_couleur : source_color = vec3(1.0, 0.8, 0.5);

vec3 mirror(vec3 r) {
	vec3 sky = mix(horizon, ciel_haut, smoothstep(0.02, 0.65, r.y));
	vec3 c = mix(sol, sky, smoothstep(-0.10, 0.04, r.y));
	return c + astre_couleur * pow(max(dot(r, astre), 0.0), 40.0) * 2.5;
}

varying vec3 at;
varying vec3 facing;
varying float force;
varying float soft;

void vertex() {
	at = VERTEX;
	facing = abs(NORMAL);
	// Feuilles (alpha du sommet sous 1, tools/blender/jeu_foret.py) : le vent les berce, plus fort en hauteur.
	soft = 1.0 - COLOR.a;
	if (soft > 0.02) {
		vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		float gust = 0.6 + 0.4 * sin(TIME * 0.37 + w.x * 0.03);
		VERTEX.xz += vec2(sin(TIME * 1.1 + w.x * 0.45 + w.y * 0.3), cos(TIME * 0.9 + w.z * 0.5)) * soft * gust * min(VERTEX.y * 0.035, 0.24);
		VERTEX.y += sin(TIME * 1.7 + w.x + w.z) * soft * 0.03;
	}
	float away = distance((MODEL_MATRIX * vec4(VERTEX, 1.0)).xz, vague_centre.xz);
	force = mix(energie, energie_repos, smoothstep(vague_rayon - 6.0, vague_rayon, away));
	force = max(force, secours);
	force += 1.6 * smoothstep(vague_rayon - 14.0, vague_rayon - 5.0, away) * (1.0 - smoothstep(vague_rayon - 5.0, vague_rayon, away));
}

void fragment() {
	float lit = mix(force, max(force, 1.0), feux_libres * step(COLOR.b * 1.3, COLOR.r));
	// Une feuille éclairée par-dessus brille aussi par-dessous.
	if (soft > 0.02 && !FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	float metal = UV.x;
	float glow = 1.0 - UV.y; // le format glTF retourne V
	vec2 side = facing.x > facing.z ? at.zy : at.xy;
	vec2 uv = facing.y > max(facing.x, facing.z) ? at.xz : side;
	float g = dot(texture(grain, uv * 0.55).rgb, vec3(0.333));
	float rough = (1.0 - metal) * (1.0 - glow) * (1.0 - step(0.02, soft));
	float wear = patine_sol * step(at.y, 0.1) * smoothstep(0.85, 0.98, facing.y) * rough;
	float value = dot(COLOR.rgb, vec3(0.2126, 0.7152, 0.0722));
	vec3 pigment = mix(COLOR.rgb, vec3(value) * vec3(0.72, 0.67, 0.59), wear);
	vec3 base = pigment * mix(teinte_mate.rgb, vec3(1.0), clamp(metal + glow, 0.0, 1.0)) * mix(1.0, 0.62 + g * 1.15, rough);
	if (grain_braise > 0.001 && glow > 0.01 && at.y < hauteur_braise.y + 0.01) {
		float embers = clamp((hauteur_braise.y - at.y) / max(0.001, hauteur_braise.y - hauteur_braise.x), 0.0, 1.0);
		float grain_ember = 0.8 + 0.2 * texture(grain, uv * 0.75).r;
		vec3 core = mix(vec3(0.025, 0.013, 0.008), base, smoothstep(0.0, 1.0, embers) * 0.85);
		base = mix(base, core * grain_ember, grain_braise * glow);
	}
	base *= mix(1.0, 0.065, clamp(braise_froide * glow, 0.0, 1.0));
	float breath = 0.86 + 0.14 * sin(TIME * 1.3 + at.y * 1.7);
	ALBEDO = base * mix(1.0, 0.35, glow);
	METALLIC = metal * 0.6;
	ROUGHNESS = mix(0.93, 0.36, metal);
	SPECULAR = 0.25 * (1.0 - step(0.02, soft)); // une fougère à contre-jour virait au blanc
	EMISSION = base * glow * lit * eclat * eclat_local * breath * 1.5;
	if (metal > 0.05) {
		vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
		float edge = pow(1.0 - max(dot(NORMAL, VIEW), 0.0), 4.0);
		EMISSION += mix(COLOR.rgb * 1.25, vec3(1.0), edge * 0.4) * mirror(r) * metal * reflet * reflet_local;
	}
}
