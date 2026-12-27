shader_type spatial;
// Flammes de toutes les torchères d'un lieu en un seul appel de dessin ([TorchFlames]) : la flamme peinte des
// torches ([RoomLighting]) qui naît, monte et rougit, calculée ici au lieu d'un nœud de particules par torche.
// COLOR.r : place de la langue dans le cycle ; COLOR.g = 1 : halo doux derrière le feu.
render_mode unshaded, cull_disabled, blend_premul_alpha, depth_draw_never, shadows_disabled, fog_disabled;

uniform sampler2D flamme : source_color, filter_linear_mipmap, repeat_disable;
uniform float halo = 0.1;
uniform vec3 couleur : source_color = vec3(1.0, 0.62, 0.3);
// Fondu de loin (m) ; une grande flamme se voit de plus loin.
uniform vec2 loin = vec2(55.0, 75.0);

varying float life;
varying float glow;
varying float fade;

void vertex() {
	vec3 at = MODEL_MATRIX[3].xyz;
	float size = length(MODEL_MATRIX[1].xyz);
	float seed = fract(sin(dot(at.xz, vec2(12.9898, 78.233))) * 43758.5453);
	glow = COLOR.g;
	life = fract(TIME / 0.7 + COLOR.r + seed);
	float grow = life < 0.3 ? mix(0.6, 1.0, life / 0.3) : mix(1.0, 0.1, (life - 0.3) / 0.7);
	float breath = 0.92 + 0.08 * sin(TIME * 9.0 + seed * 40.0) * sin(TIME * 5.3);
	vec2 corner = VERTEX.xy * mix(grow * (0.8 + 0.4 * fract(COLOR.r * 7.0)), breath, glow);
	float drift = sin(COLOR.r * 40.0 + seed * 6.0) * 0.07 * (1.0 - glow);
	fade = 1.0 - smoothstep(loin.x, loin.y, clamp(0.7 / size, 0.4, 1.0) * distance(CAMERA_POSITION_WORLD, at));
	at.y += size * (1.0 - glow) * (0.14 * life + 0.12 * life * life);
	vec4 seen = VIEW_MATRIX * vec4(at, 1.0);
	seen.xy += (corner + vec2(drift, 0.0)) * size * step(0.001, fade);
	MODELVIEW_MATRIX = mat4(1.0);
	VERTEX = seen.xyz;
}

void fragment() {
	if (glow > 0.5) {
		float d = clamp(1.0 - length(UV - 0.5) * 2.0, 0.0, 1.0);
		ALBEDO = couleur * d * d * halo * fade;
		ALPHA = 0.0;
	} else {
		vec4 c = texture(flamme, UV);
		float a = life < 0.15 ? mix(0.0, 0.95, life / 0.15) : life < 0.6 ? mix(0.95, 0.7, (life - 0.15) / 0.45) : mix(0.7, 0.0, (life - 0.6) / 0.4);
		a *= c.a * fade;
		ALBEDO = c.rgb * mix(vec3(1.0), vec3(1.0, 0.75, 0.5), smoothstep(0.15, 0.8, life)) * a;
		ALPHA = a;
	}
}
