shader_type canvas_item;
// Rideau d'encre : un trait de pinceau couvre l'écran en biais, bord irrégulier et liseré de
// braise, puis s'en va dans le même sens. amount : 0 rien, 1 tout couvert ; leaving : il se retire.

uniform float amount = 0.0;
uniform bool leaving = false;
uniform vec4 ink : source_color = vec4(0.03, 0.03, 0.07, 1.0);
uniform vec4 ember : source_color = vec4(0.9, 0.42, 0.14, 1.0);
uniform float aspect = 2.2;

float hash(float n) {
	return fract(sin(n * 91.17) * 4375.5);
}

float strand(float y) {
	float i = floor(y);
	return mix(hash(i), hash(i + 1.0), smoothstep(0.0, 1.0, fract(y)));
}

void fragment() {
	float across = UV.x + (0.5 - UV.y) * 0.5 / aspect;
	// Un grand trait souple, puis les poils du pinceau : fins, courts, plus clairs au bout.
	float stroke = (strand(UV.y * 2.6 + 3.0) - 0.5) * 0.13;
	float hair = strand(UV.y * 150.0) * strand(UV.y * 31.0 + 11.0) * 0.075;
	float front = mix(-0.35, 1.35, amount);
	float gone = front - across + stroke;
	float cover = leaving ? -gone : gone;
	float body = smoothstep(0.0, 0.03, cover - hair + 0.02);
	float rim = smoothstep(0.1, 0.0, abs(cover - 0.03)) * body;
	COLOR = vec4(mix(ink.rgb, ember.rgb, rim * 0.6), body);
}
