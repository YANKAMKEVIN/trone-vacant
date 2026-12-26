shader_type spatial;
// Pin des Monts ([PineMesh]) en un seul appel de dessin : COLOR.a = 1 sur le bois (écorce peinte
// et son relief, déroulée le long du tronc), 0 sur les aiguilles (découpe nette, sans tri).
render_mode cull_disabled, diffuse_lambert_wrap, specular_schlick_ggx;

uniform sampler2D ecorce : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D relief : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D aiguilles : source_color, repeat_disable, filter_linear_mipmap_anisotropic;
uniform vec3 teinte_bois : source_color = vec3(1.0);
uniform vec3 teinte_aiguilles : source_color = vec3(1.0);
uniform float eclat = 1.0;         // clarté des aiguilles
uniform float force_relief = 1.0;
uniform float vent = 1.0;          // 0 : mouvements réduits
uniform float taille_px = 512.0;   // côté de l'image des aiguilles

void vertex() {
	if (COLOR.a < 0.5) {
		vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		// La nappe se balance d'un bloc ; le bout du rameau (UV.y = 0) frémit un peu plus.
		float sway = sin(TIME * 0.9 + w.x * 0.35 + w.z * 0.3) + 0.35 * sin(TIME * 2.3 + w.x * 1.7 + w.y);
		VERTEX.xz += vec2(0.8, 0.5) * vent * sway * (0.022 + 0.022 * (1.0 - UV.y));
	}
}

void fragment() {
	// Une seule sortie pour les deux matières : le bois est opaque, sa découpe toujours pleine.
	float cut = 1.0;
	if (COLOR.a > 0.5) {
		ALBEDO = texture(ecorce, UV).rgb * teinte_bois * COLOR.rgb;
		NORMAL_MAP = texture(relief, UV).rgb;
		NORMAL_MAP_DEPTH = force_relief;
		ROUGHNESS = 0.95;
		SPECULAR = 0.15;
	} else {
		vec4 texel = texture(aiguilles, UV);
		// De loin, les mipmaps amincissent les aiguilles : la découpe est relevée d'autant.
		vec2 dx = dFdx(UV) * taille_px;
		vec2 dy = dFdy(UV) * taille_px;
		float lod = max(0.0, 0.5 * log2(max(dot(dx, dx), dot(dy, dy)) + 0.0001));
		cut = texel.a * (1.0 + lod * 0.35);
		ALBEDO = texel.rgb * teinte_aiguilles * COLOR.rgb * eclat;
		NORMAL_MAP = vec3(0.5, 0.5, 1.0);
		// Normale de la nappe entière, la même des deux côtés du rameau (le moteur la retourne au dos).
		if (!FRONT_FACING) {
			NORMAL = -NORMAL;
		}
		ROUGHNESS = 0.9;
		SPECULAR = 0.08;
	}
	ALPHA = cut;
	ALPHA_SCISSOR_THRESHOLD = 0.4;
}
