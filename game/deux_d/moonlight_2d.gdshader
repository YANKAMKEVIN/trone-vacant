shader_type canvas_item;
// Un intérieur peint la nuit, montré de jour : seule la lumière de lune est bleue dans la peinture
// (porte, fenêtre, reflets au sol). Elle prend la couleur du jour, le feu et le bois ne changent pas.

uniform vec3 daylight = vec3(1.0);
uniform float power = 0.0;
// Ouverture sur le dehors (UV : x, y, largeur, hauteur) : la lune s'y fond dans un ciel clair.
uniform vec4 opening = vec4(0.0);
uniform vec4 opening_b = vec4(0.0);

float inside(vec2 uv, vec4 box) {
	vec2 d = abs(uv - box.xy - box.zw * 0.5) - box.zw * 0.5;
	return box.z <= 0.0 ? 0.0 : 1.0 - smoothstep(-0.004, 0.004, max(d.x, d.y));
}

void fragment() {
	vec3 c = COLOR.rgb;
	float blue = smoothstep(0.05, 0.2, c.b - c.r) * power;
	float outside = max(inside(UV, opening), inside(UV, opening_b)) * power;
	float light = dot(c, vec3(0.25, 0.45, 0.3));
	vec3 floor_day = daylight * pow(light, 0.85) * 1.25;
	// Le lointain sombre (sapins, montagnes) garde un vert bleuté, le ciel prend la couleur du jour.
	vec3 sky_day = mix(daylight * vec3(0.2, 0.3, 0.29), daylight, smoothstep(0.03, 0.5, light));
	COLOR.rgb = mix(mix(c, floor_day, blue), mix(c, sky_day, blue), outside);
}
