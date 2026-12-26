shader_type spatial;
// Banc de brume d'un lieu de nuit ([PlaceOutside]) : une nappe peinte tournée vers la caméra autour
// de la verticale, qui dérive lentement et s'efface sur ses bords et tout près de l'œil. Sans
// lumière ni lecture de profondeur : une lecture de texture par pixel.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

uniform sampler2D image : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 couleur : source_color = vec4(0.4, 0.5, 0.7, 1.0);
uniform float opacite = 0.3;
uniform float derive = 1.0;
// Distance à l'œil où la nappe commence puis est pleine : elle ne passe pas devant le héros.
uniform vec2 pres = vec2(-1.0, 0.0);

varying vec3 lieu;

void vertex() {
	vec3 centre = MODEL_MATRIX[3].xyz;
	vec2 size = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz));
	centre.x += derive * sin(TIME * 0.07 + centre.z) * size.x * 0.08;
	vec3 away = CAMERA_POSITION_WORLD - centre;
	vec3 side = normalize(vec3(away.z, 0.0, -away.x));
	vec3 at = centre + side * VERTEX.x * size.x + vec3(0.0, VERTEX.y * size.y, 0.0);
	lieu = at;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(at, 1.0);
	COLOR.a = smoothstep(2.0, 9.0, length(away));
}

void fragment() {
	vec2 q = (UV - 0.5) * 2.0;
	float edge = smoothstep(1.0, 0.25, length(q));
	ALBEDO = couleur.rgb;
	ALPHA = texture(image, UV).a * edge * opacite * COLOR.a
		* smoothstep(pres.x, pres.y, distance(lieu, CAMERA_POSITION_WORLD));
}
