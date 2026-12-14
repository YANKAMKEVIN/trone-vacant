shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
// L'air d'un lieu en plein air : lueur du moment, côté opposé au soleil plus sombre, ombres de
// nuages qui glissent sur le sol. Un seul passage : couleur ajoutée, alpha = part d'ombre.

uniform sampler2D clouds : repeat_enable, filter_linear;
uniform vec3 haze = vec3(0.0);
uniform float side = -1.0;
uniform float lean = 0.0;
uniform float cloud = 0.0;
// Taille de la carte (px) : les nuages sont posés sur le sol, pas sur l'écran.
uniform vec2 map_size = vec2(2400.0, 1800.0);
uniform float drift = 1.0;

void fragment() {
	vec2 p = UV * map_size;
	float t = TIME * drift;
	float n = texture(clouds, p / 2300.0 + vec2(t * 0.0075, t * 0.0021)).r;
	n = mix(n, texture(clouds, p / 900.0 + vec2(t * 0.011, -t * 0.003)).r, 0.28);
	float shade = smoothstep(0.5, 0.7, n) * cloud;
	float away = side < 0.0 ? UV.x : 1.0 - UV.x;
	shade += smoothstep(0.15, 1.0, away * 0.75 + UV.y * 0.25) * lean;
	COLOR = vec4(haze * (1.0 - shade), clamp(shade, 0.0, 0.7));
}
