shader_type canvas_item;
// Un corps peint à l'arrêt vit : la poitrine se gonfle, les épaules et la tête montent et
// redescendent, les pieds ne bougent pas, et les paupières se ferment (peau prise sous l'œil).
// Tout se calcule dans la case montrée de la planche ; le mouvement ne fait que descendre la tête
// depuis la pose peinte, pour ne jamais la couper au bord de la case.

uniform vec2 grid = vec2(4.0, 4.0);
uniform vec2 cell = vec2(300.0, 480.0);
// Expiration : 0 = pose peinte (poumons pleins), 1 = au plus bas ; descente en px de la planche.
uniform float exhale = 0.0;
uniform float depth = 4.0;
// Report du poids : -1 à 1, et son amplitude en px de la planche ; les pieds restent posés.
uniform float sway = 0.0;
uniform float sway_px = 0.0;
// Paupières : 0 ouvertes, 1 fermées ; yeux (x, y, demi-largeur, demi-hauteur) en px de la case.
uniform float lids = 0.0;
uniform vec4 eye_a = vec4(0.0);
uniform vec4 eye_b = vec4(0.0);

// Teinte posée par le jeu (torches, cachette) : sans elle, le shader l'effacerait.
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

// Peau prise sous l'œil, pour peindre la paupière.
vec2 cheek(vec2 origin, vec2 p, vec4 eye) {
	return (origin + vec2(p.x, eye.y + eye.w * 1.75)) / (grid * cell);
}

vec3 lid(vec3 color, vec3 skin, vec2 p, vec4 eye) {
	vec2 d = (p - eye.xy) / max(eye.zw, vec2(0.01));
	float edge = mix(-1.3, 0.75, lids);
	float inside = 1.0 - smoothstep(0.85, 1.2, length(d * vec2(0.92, 0.86)));
	inside *= step(d.y, edge + 0.3) * step(0.01, eye.z);
	float lash = smoothstep(0.5, 0.05, abs(d.y - edge));
	return mix(color, mix(skin * 0.93, skin * 0.28, lash), inside);
}

void fragment() {
	vec2 at = UV * grid;
	vec2 origin = floor(at) * cell;
	vec2 p = fract(at) * cell;
	float h = 1.0 - p.y / cell.y;
	p.y = max(0.5, p.y - exhale * depth * smoothstep(0.36, 0.66, h));
	p.x -= sway * sway_px * smoothstep(0.12, 0.92, h);
	float chest = smoothstep(0.42, 0.62, h) * (1.0 - smoothstep(0.66, 0.78, h));
	p.x = clamp(cell.x * 0.5 + (p.x - cell.x * 0.5) * (1.0 + 0.014 * exhale * chest), 0.5, cell.x - 0.5);
	vec4 color = texture(TEXTURE, (origin + p) / (grid * cell));
	if (lids > 0.0) {
		color.rgb = lid(color.rgb, texture(TEXTURE, cheek(origin, p, eye_a)).rgb, p, eye_a);
		color.rgb = lid(color.rgb, texture(TEXTURE, cheek(origin, p, eye_b)).rgb, p, eye_b);
	}
	COLOR = color * tint;
}
