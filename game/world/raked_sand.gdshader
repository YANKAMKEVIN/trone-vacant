shader_type spatial;
// Aire de sable ratissé de la Cour d'armes ([MountainYard]) : sillons concentriques calculés au
// pixel (creux sombres, crêtes claires, relief qui prend la lumière), grain de la terre du lieu.
render_mode specular_schlick_ggx;

uniform sampler2D grain : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 couleur : source_color = vec3(0.85, 0.72, 0.55);
uniform vec3 creux : source_color = vec3(0.62, 0.47, 0.33);
uniform float pas = 0.3;          // mètres entre deux sillons
uniform float relief = 0.55;
uniform float grain_tuile = 2.6;

varying vec2 at;
varying vec3 east;
varying vec3 south;

void vertex() {
	at = VERTEX.xz;
	east = (MODELVIEW_MATRIX * vec4(1.0, 0.0, 0.0, 0.0)).xyz;
	south = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 1.0, 0.0)).xyz;
}

void fragment() {
	float r = length(at);
	float a = atan(at.y, at.x);
	// Main humaine : les sillons ondulent un peu, et s'effacent par endroits sous les pas.
	float wave = smoothstep(0.0, 4.0, r) * (0.06 * sin(a * 3.0 + 1.0) + 0.03 * sin(a * 7.0 + r * 0.8));
	float line = (r + wave) / pas;
	// Trop fins à l'écran (au loin, en rasant), les sillons se fondent au lieu de scintiller.
	float fine = 1.0 - smoothstep(0.22, 0.6, fwidth(r) / pas);
	vec3 dust = texture(grain, at / grain_tuile).rgb;
	float shade = dot(dust, vec3(0.333));
	float worn = smoothstep(0.35, 0.75, texture(grain, at / 9.0 + 0.3).g + 0.12 * sin(at.x * 0.9) * sin(at.y * 1.1));
	float depth = fine * mix(0.45, 1.0, worn) * smoothstep(0.1, 0.5, r);
	float phase = fract(line) * TAU;
	float height = 0.5 + 0.5 * cos(phase);
	vec2 out_dir = at / max(r, 0.001);
	float slope = sin(phase) * relief * depth;
	NORMAL = normalize(NORMAL + (east * out_dir.x + south * out_dir.y) * slope);
	vec3 tone = mix(creux, couleur, mix(0.78, smoothstep(0.02, 0.6, height), depth));
	ALBEDO = tone * (0.72 + shade * 0.55);
	ROUGHNESS = 1.0;
	SPECULAR = 0.1;
}
