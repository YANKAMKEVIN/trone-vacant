// Crue : une nappe d'eau limoneuse dont le bord ondule, avec son liseré d'écume et ses rides.
shader_type canvas_item;

uniform vec4 water : source_color;
uniform vec4 foam : source_color;
uniform vec2 size = vec2(1000.0, 300.0);
// 0 : le bas de la nappe touche le bas de l'écran (combat) ; 1 : deux bords.
uniform float both_edges = 1.0;
uniform float drift = 1.0;

void fragment() {
	vec2 p = UV * size;
	float t = TIME * drift;
	float wob = sin(p.x / 67.0 + t * 0.6) * 9.0 + sin(p.x / 23.0 - t * 0.9) * 4.0;
	float top = p.y - 16.0 - wob;
	float low = size.y - p.y - 16.0 + wob;
	float depth = mix(top, min(top, low), both_edges);
	float body = smoothstep(0.0, 28.0, depth);
	// Écume et rides en lambeaux : continues, elles faisaient un ruban.
	float broken = smoothstep(-0.2, 0.9, sin(p.x / 31.0 + t * 0.7) + sin(p.x / 87.0 - t * 0.5));
	float edge = smoothstep(14.0, 2.0, abs(depth - 8.0)) * broken;
	float ripple = smoothstep(0.93, 1.0, sin(p.y / 9.0 + sin(p.x / 41.0 + t * 0.8) * 2.2 + t * 1.3));
	ripple *= smoothstep(0.55, 0.95, sin(p.x / 71.0 + p.y / 29.0 - t * 0.4));
	vec3 rgb = mix(water.rgb, foam.rgb, max(edge * 0.7, ripple * 0.35));
	COLOR = vec4(rgb, max(body * water.a, edge * 0.55 * step(0.0, depth)));
}
