shader_type spatial;
// Grands arbres d'un lieu de près ([PlaceOutside], `ecorce`) : couleurs dans les sommets et feuilles
// au vent comme wind_kit.gdshader, plus l'écorce peinte et son relief sur le bois. Projection sur
// deux plans verticaux : quatre lectures de texture par pixel, sur le bois seulement.
render_mode specular_schlick_ggx, cull_disabled;

uniform sampler2D ecorce : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D relief : hint_normal, repeat_enable, filter_linear_mipmap;
uniform float echelle = 0.3;   // tuiles par mètre du modèle
uniform float force = 1.3;     // creux du relief
uniform float contraste = 2.6; // sillons peints : 1 = tels quels

varying vec3 at;
varying vec3 along_x;
varying vec3 along_z;
varying vec3 up;
varying float soft;

void vertex() {
	at = VERTEX;
	soft = 1.0 - COLOR.a;
	along_x = normalize((MODELVIEW_MATRIX * vec4(1.0, 0.0, 0.0, 0.0)).xyz);
	along_z = normalize((MODELVIEW_MATRIX * vec4(0.0, 0.0, 1.0, 0.0)).xyz);
	up = normalize((MODELVIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	if (soft > 0.02) {
		vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		VERTEX.xz += vec2(sin(TIME * 1.1 + w.x * 0.45 + w.y * 0.3), cos(TIME * 0.9 + w.z * 0.5))
			* soft * min(VERTEX.y * 0.03, 0.24);
	}
}

void fragment() {
	ROUGHNESS = 0.93;
	SPECULAR = 0.15;
	if (soft > 0.02) {
		if (!FRONT_FACING) {
			NORMAL = -NORMAL;
		}
		ALBEDO = COLOR.rgb;
		SPECULAR = 0.0;
	} else {
		// Orientation de la facette elle-même : une normale lissée étirait l'écorce sur les racines.
		vec3 facing = abs(normalize(cross(dFdx(at), dFdy(at)) + vec3(1e-9)));
		float side = smoothstep(0.35, 0.65, facing.x / max(facing.x + facing.z, 0.001));
		vec2 uv_x = at.xy * echelle;
		vec2 uv_z = at.zy * echelle;
		if (facing.y > max(facing.x, facing.z)) {
			uv_x = at.xz * echelle; // dessus des racines : sans cela, l'écorce s'y étire
			uv_z = uv_x;
		}
		vec3 bark = mix(texture(ecorce, uv_x).rgb, texture(ecorce, uv_z).rgb, side);
		vec2 bump = mix(texture(relief, uv_x).xy, texture(relief, uv_z).xy, side) * 2.0 - 1.0;
		vec3 across = mix(along_x, along_z, side);
		NORMAL = normalize(NORMAL + (across * bump.x + up * bump.y) * force);
		float tone = clamp(0.5 + (dot(bark, vec3(0.333)) - 0.3) * contraste, 0.15, 1.6);
		vec3 hue = bark / max(dot(bark, vec3(0.333)), 0.05);
		ALBEDO = COLOR.rgb * hue * tone * 2.6;
	}
}
