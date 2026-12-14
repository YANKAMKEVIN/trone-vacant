shader_type canvas_item;
// L'herbe peinte s'écarte autour des pieds : un carré suit le marcheur et relit la peinture en
// poussant vers l'extérieur les seuls pixels de végétation. Terre, dalles et murs ne bougent pas.

uniform vec2 feet;  // px de la peinture
uniform float radius = 70.0;
uniform float strength = 0.0;  // 0 à l'arrêt, 1 en marche

float green(vec3 c) {
	return smoothstep(0.02, 0.09, c.g - max(c.r * 0.96, c.b));
}

void fragment() {
	vec2 p = UV / TEXTURE_PIXEL_SIZE;
	vec2 d = (p - feet) * vec2(1.0, 1.7);
	float k = length(d) / radius;
	vec3 c = texture(TEXTURE, UV).rgb;
	float push = smoothstep(1.0, 0.45, k) * smoothstep(0.0, 0.3, k) * strength;
	vec2 away = normalize(d + vec2(0.001)) * vec2(1.0, 0.6);
	float tremble = 1.0 + 0.25 * sin(TIME * 11.0 + p.x * 0.15);
	vec3 bent = texture(TEXTURE, (p - away * push * 9.0 * tremble) * TEXTURE_PIXEL_SIZE).rgb;
	float blades = min(1.0, green(c) + green(bent) * 0.5) * green(bent);
	COLOR = vec4(mix(c, bent, blades), smoothstep(1.0, 0.85, k));
}
