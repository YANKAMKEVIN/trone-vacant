shader_type spatial;
render_mode cull_disabled, specular_disabled;
// Hautes herbes et mil d'une région ([RegionGrass]) : le vent passe en vagues sur la plaine, les brins
// s'écartent devant le héros, et la touffe rentre dans le sol au bord de la portée au lieu d'apparaître.
// Rouge des sommets : du pied (0) à la pointe (1).

uniform vec4 pied : source_color = vec4(0.56, 0.42, 0.22, 1.0);
uniform vec4 pointe : source_color = vec4(0.93, 0.78, 0.47, 1.0);
uniform vec4 verte : source_color = vec4(0.66, 0.64, 0.33, 1.0);
uniform vec3 heros = vec3(0.0, -100.0, 0.0);
uniform float portee = 40.0;
uniform float souplesse = 1.0;

varying float up;
varying float hue;
varying float shade;

void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	float away = distance(root.xz, CAMERA_POSITION_WORLD.xz);
	VERTEX *= 1.0 - smoothstep(portee * 0.72, portee * 0.98, away);
	up = COLOR.r;
	hue = 0.5 + 0.5 * sin(root.x * 0.11 + 1.9 * sin(root.z * 0.07)) * sin(root.z * 0.13);
	shade = 0.80 + 0.36 * fract(sin(dot(root.xz, vec2(12.99, 78.23))) * 437.5);
	vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float bend = up * up * souplesse;
	float gust = sin(TIME * 1.15 - root.x * 0.16 - root.z * 0.07) * 0.6 + sin(TIME * 2.7 + root.x * 0.9 + root.z * 0.5) * 0.22;
	float swell = 0.55 + 0.45 * sin(TIME * 0.37 - root.x * 0.045 + root.z * 0.03);
	world.xz += vec2(0.92, 0.38) * bend * (0.10 + 0.20 * gust * swell);
	vec2 off = root.xz - heros.xz;
	float push = 1.0 - smoothstep(0.25, 1.25, length(off));
	push *= 1.0 - smoothstep(1.0, 2.5, abs(root.y - heros.y));
	world.xz += normalize(off + vec2(0.001)) * push * up * 0.55;
	world.y -= push * (0.25 + 0.45 * up);
	// Une touffe n'est que tournée et agrandie : ses axes restent d'équerre, la matrice s'inverse sans calcul
	// (`inverse()`, deux fois par sommet, était le plus cher de l'herbe).
	mat3 frame = mat3(MODEL_MATRIX);
	vec3 size = vec3(dot(frame[0], frame[0]), dot(frame[1], frame[1]), dot(frame[2], frame[2]));
	VERTEX = (world - root) * frame / size;
	NORMAL = vec3(0.0, 1.0, 0.0);
}

void fragment() {
	vec3 tip = mix(pointe.rgb, verte.rgb, hue * 0.55);
	ALBEDO = mix(pied.rgb, tip, up) * shade;
	// À contre-jour, la pointe laisse passer un peu de soleil.
	BACKLIGHT = tip * up * 0.35;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
