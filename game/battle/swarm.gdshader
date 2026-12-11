shader_type spatial;
// Nuée d'insectes (SwarmBody) : chaque instance porte ses graines dans INSTANCE_CUSTOM
// (a, b, phase, échelle) ; le mouvement est calculé ici, sans script par insecte.
// mode 0 : vol (nuage qui tourne et ondule) ; mode 1 : sol (tapis qui grouille en anneaux).
// Couleur du sommet : r = aile (battement), g = patte (frétillement).
render_mode cull_disabled;

uniform int mode = 0;
uniform float radius = 0.6;
uniform float h_min = 0.35;
uniform float h_max = 1.5;
uniform float pace = 1.6;
uniform vec3 body_color : source_color = vec3(0.16, 0.13, 0.11);
uniform vec3 wing_color : source_color = vec3(0.72, 0.77, 0.8);
uniform float flash = 0.0;
uniform vec3 flash_color : source_color = vec3(1.0, 0.45, 0.2);

varying float wing;

vec3 place(vec4 seed, float t, out vec3 vel) {
	float a = seed.x * 6.2832;
	if (mode == 0) {
		float r = radius * sqrt(seed.y);
		float h = mix(h_min, h_max, fract(seed.x * 7.31 + seed.y * 3.7));
		float spin = t * (0.35 + 0.5 * seed.y);
		vec3 base = vec3(cos(a + spin) * r, h, sin(a + spin) * r);
		vec3 wob = vec3(sin(t * 1.3 + seed.x * 9.0), sin(t * 2.1 + seed.y * 7.0) * 0.5,
				cos(t * 1.7 + seed.y * 5.0)) * radius * 0.22;
		vel = vec3(-sin(a + spin) * r * (0.35 + 0.5 * seed.y), 0.0, cos(a + spin) * r * (0.35 + 0.5 * seed.y))
				+ vec3(1.3 * cos(t * 1.3 + seed.x * 9.0), 1.05 * cos(t * 2.1 + seed.y * 7.0),
				-1.7 * sin(t * 1.7 + seed.y * 5.0)) * radius * 0.22;
		return base + wob;
	}
	float dir = seed.y > 0.5 ? 1.0 : -1.0;
	float w = dir * 0.45 / (0.35 + seed.y);
	float ang = a + t * w;
	float rr = radius * (0.2 + 0.8 * fract(seed.y * 5.13)) + sin(t * 3.0 + seed.x * 11.0) * 0.04;
	vel = vec3(-sin(ang), 0.0, cos(ang)) * w * rr;
	return vec3(cos(ang) * rr, h_min, sin(ang) * rr);
}

void vertex() {
	vec4 seed = INSTANCE_CUSTOM;
	float t = TIME * pace + seed.z * 6.2832;
	vec3 vel;
	vec3 pos = place(seed, t, vel);
	vec3 v = VERTEX * seed.w;
	vec3 n = NORMAL;
	wing = COLOR.r;
	if (COLOR.r > 0.5) {
		// Battement d'ailes autour de l'axe du corps (z), chaque aile de son côté.
		float flap = sin(TIME * 55.0 + seed.x * 40.0) * 0.9 * sign(v.x);
		float c = cos(flap), s = sin(flap);
		v.xy = vec2(v.x * c - v.y * s, v.x * s + v.y * c);
	}
	if (COLOR.g > 0.5) {
		v.z += sin(TIME * 22.0 + seed.y * 30.0 + v.x * 200.0) * 0.12 * seed.w;
	}
	float yaw = atan(vel.x, vel.z);
	float cy = cos(yaw), sy = sin(yaw);
	v = vec3(v.x * cy + v.z * sy, v.y, -v.x * sy + v.z * cy);
	n = vec3(n.x * cy + n.z * sy, n.y, -n.x * sy + n.z * cy);
	VERTEX = v + pos;
	NORMAL = n;
}

void fragment() {
	vec3 col = mix(body_color, wing_color, wing);
	ALBEDO = mix(col, flash_color, flash);
	EMISSION = flash_color * flash * 1.5;
	ROUGHNESS = mix(0.55, 0.3, wing);
	SPECULAR = 0.4;
}
