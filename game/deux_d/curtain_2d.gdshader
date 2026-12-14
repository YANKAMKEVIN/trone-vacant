shader_type canvas_item;
// Rideau d'encre : un trait de pinceau couvre l'écran en biais, bord irrégulier et liseré de
// braise, puis s'en va dans le même sens. amount : 0 rien, 1 tout couvert ; leaving : il se retire.

uniform float amount = 0.0;
uniform bool leaving = false;
uniform vec4 ink : source_color = vec4(0.03, 0.03, 0.07, 1.0);
uniform vec4 ember : source_color = vec4(0.9, 0.42, 0.14, 1.0);
uniform float aspect = 2.2;
uniform sampler2D blot : repeat_enable, filter_linear;

void fragment() {
	vec2 p = vec2(UV.x * aspect, UV.y);
	float across = UV.x + (0.5 - UV.y) * 0.5 / aspect;
	// Encre qui boit le papier : grandes coulées, puis grain fin du bord.
	float flow = texture(blot, p * 0.55 + vec2(0.0, amount * 0.12)).r - 0.5;
	float grain = texture(blot, p * 2.6).r - 0.5;
	float gone = mix(-0.5, 1.5, amount) - across + flow * 0.26 + grain * 0.05;
	float cover = leaving ? -gone : gone;
	float body = smoothstep(0.0, 0.012, cover);
	// L'encre est plus légère au bord, avec un mince fil de braise.
	float wash = mix(0.82, 1.0, smoothstep(0.0, 0.09, cover));
	float thread = smoothstep(0.0, 0.006, cover) * smoothstep(0.022, 0.006, cover);
	COLOR = vec4(mix(ink.rgb, ember.rgb, thread * 0.85), body * max(wash, thread));
}
