// Pénombre : clair au centre de la vue, sombre et verdi vers les bords, des ombres lentes dedans.
shader_type canvas_item;

uniform vec4 shade : source_color;
uniform vec2 size = vec2(1920.0, 1080.0);
uniform float veil = 0.18;
uniform float inner = 0.22;
uniform float outer = 0.85;
uniform float drift = 1.0;

void fragment() {
	vec2 p = (UV - 0.5) * size / size.y;
	float t = TIME * drift;
	float sway = sin(p.x * 7.0 + t * 0.35) * sin(p.y * 9.0 - t * 0.27) * 0.05;
	float d = length(p * vec2(0.75, 1.0)) + sway;
	COLOR = vec4(shade.rgb, mix(veil, shade.a, smoothstep(inner, outer, d)));
}
