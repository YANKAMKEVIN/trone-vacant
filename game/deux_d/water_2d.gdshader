shader_type canvas_item;
// Eau d'un décor peint : on relit la peinture elle-même en la faisant onduler doucement, et on y
// pose des éclats qui passent. Les UV sont ceux de la peinture (Polygon2D texturé).

uniform float amplitude = 0.0016;
uniform float speed = 1.0;
uniform float sparkle = 0.5;
uniform vec4 ripple = vec4(0.0);  // centre (px de la peinture), âge (s), force : anneau d'un coup
uniform vec4 tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	float t = TIME * speed;
	vec2 uv = UV;
	uv.x += sin(uv.y * 150.0 + t * 1.7) * amplitude + sin(uv.y * 63.0 - t * 1.1) * amplitude * 0.6;
	uv.y += sin(uv.x * 130.0 + t * 1.3) * amplitude * 0.7;
	float crest = 0.0;
	if (ripple.w > 0.0) {
		vec2 gap = (UV / TEXTURE_PIXEL_SIZE - ripple.xy) * vec2(1.0, 2.2);
		float far = length(gap);
		float ring = far - ripple.z * 520.0;
		crest = sin(ring * 0.09) * exp(-ring * ring * 0.00012) * ripple.w;
		uv += normalize(gap + vec2(0.001)) * crest * 5.0 * TEXTURE_PIXEL_SIZE;
	}
	vec4 c = texture(TEXTURE, uv);
	c.rgb *= 1.0 + crest * 0.22;
	// Éclats : de petits traits horizontaux et doux qui s'allument et s'éteignent à tour de rôle.
	vec2 grid = uv * vec2(190.0, 150.0);
	vec2 cell = floor(grid);
	float seed = hash(cell);
	vec2 local = fract(grid) - vec2(0.3 + 0.4 * hash(cell + 7.3), 0.3 + 0.4 * hash(cell + 3.1));
	float shape = smoothstep(0.32, 0.0, length(local * vec2(0.45, 1.6)));
	float blink = pow(max(0.0, sin(t * (1.0 + seed * 1.8) + seed * 40.0)), 10.0);
	float glint = step(0.8, seed) * blink * shape * sparkle;
	c.rgb = c.rgb * tint.rgb + vec3(glint) * vec3(0.75, 0.92, 1.0);
	COLOR = c;
}
