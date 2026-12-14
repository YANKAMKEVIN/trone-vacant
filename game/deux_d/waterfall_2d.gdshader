shader_type canvas_item;
// Cascade d'un décor peint et son bassin. L'eau peinte est relue en descendant (deux phases
// fondues l'une dans l'autre : sans couture), des filets clairs filent, l'écume bouillonne et les
// ondes partent du pied. Les ondes s'arrêtent sous l'écume (sinon des cercles nets s'y dessinent).
// Positions en px de la peinture ; `s` ramène à l'essai validé (colonne de 62 px).

uniform vec3 top;     // y, x gauche, x droite
uniform vec3 bottom;  // y, x gauche, x droite
uniform vec4 pool;    // centre, rayons

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
	return noise(p) * 0.55 + noise(p * 2.1 + 7.0) * 0.3 + noise(p * 4.3 + 19.0) * 0.15;
}

void fragment() {
	vec2 px = 1.0 / TEXTURE_PIXEL_SIZE;
	float s = (top.z - top.y) / 62.0;
	vec2 p = UV * px / s;
	float t = TIME;
	float y0 = top.x / s;
	float y1 = bottom.x / s;
	vec3 c = texture(TEXTURE, UV).rgb;
	// Colonne d'eau
	float k = clamp((p.y - y0) / (y1 - y0), 0.0, 1.0);
	float l = mix(top.y, bottom.y, k) / s;
	float r = mix(top.z, bottom.z, k) / s;
	float fall = smoothstep(l - 1.0, l + 8.0, p.x) * smoothstep(r + 1.0, r - 8.0, p.x) * smoothstep(y1, y1 - 30.0, p.y);
	if (fall > 0.001) {
		float a = fract(t * 1.5);
		float b = fract(t * 1.5 + 0.5);
		float wob = (noise(vec2(p.x * 0.2, p.y * 0.02 - t * 2.0)) - 0.5) * 3.0;
		vec2 pa = vec2(p.x + wob, y0 + min(abs(p.y - y0 - (a - 0.5) * 110.0), y1 - y0 - 14.0));
		vec2 pb = vec2(p.x, y0 + min(abs(p.y - y0 - (b - 0.5) * 110.0), y1 - y0 - 14.0));
		vec3 w = mix(texture(TEXTURE, pa * s / px).rgb, texture(TEXTURE, pb * s / px).rgb, abs(a * 2.0 - 1.0));
		float streak = smoothstep(0.56, 0.86, noise(vec2(p.x * 0.34, p.y * 0.022 - t * 4.6)) * 0.65
			+ noise(vec2(p.x * 0.7, p.y * 0.045 - t * 7.0)) * 0.35);
		c = mix(c, w + vec3(0.75, 0.9, 1.0) * streak * 0.34, fall);
	}
	// Bassin
	vec2 foot = vec2((bottom.y + bottom.z) * 0.5 / s, y1);
	vec2 q = (p - pool.xy / s) / (pool.zw / s);
	float basin = smoothstep(1.0, 0.82, length(q)) * (1.0 - fall);
	vec2 e = (p - foot) / vec2(1.0, 0.5);
	float dist = length(e);
	if (basin > 0.001) {
		float far = smoothstep(44.0, 66.0, dist);
		float wave = sin(dist * 0.36 - t * 5.2 + fbm(p * 0.05) * 5.0);
		vec3 w = texture(TEXTURE, (p + normalize(e + 0.001) * wave * vec2(2.2, 1.1) * far) * s / px).rgb;
		w += vec3(0.7, 0.9, 1.0) * smoothstep(0.35, 1.0, wave) * 0.10 * far * smoothstep(118.0, 70.0, dist);
		c = mix(c, w, basin);
	}
	// Écume, puis embruns
	float foam = smoothstep(1.1, 0.2, length((p - foot + vec2(0.0, 2.0)) / vec2(50.0, 24.0)));
	float boil = smoothstep(0.42, 0.78, fbm(vec2(p.x * 0.11, p.y * 0.11 + t * 2.3)) + 0.16 * sin(t * 6.0 + p.x * 0.3));
	c = mix(c, vec3(0.95, 0.98, 1.0), foam * boil * 0.75);
	float spray = smoothstep(1.0, 0.1, length((p - foot + vec2(0.0, 31.0)) / vec2(70.0, 46.0)));
	c = mix(c, vec3(0.93, 0.95, 0.98), spray * fbm(vec2(p.x * 0.03, p.y * 0.03 + t * 0.5)) * 0.28);
	COLOR = vec4(c, 1.0);
}
