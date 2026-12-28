shader_type spatial;
// Tache de lune d'une fenêtre sur le sol ([LightShafts], `tache`) : baie en arc à croisillons, bord net au
// pied de la fenêtre et plus doux au loin. Additif, sans image ni lecture de l'écran.
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;

uniform vec4 couleur : source_color = vec4(0.56, 0.66, 1.0, 1.0);
uniform float force = 0.4;

void fragment() {
	// UV.y : 0 au loin (le haut de la baie), 1 au pied de la fenêtre.
	vec2 p = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y);
	float flou = mix(0.03, 0.12, p.y);
	float arc = p.y < 0.68 ? abs(p.x) : length(vec2(p.x, (p.y - 0.68) / 0.32));
	float baie = 1.0 - smoothstep(0.96 - flou * 2.0, 0.96, arc);
	baie *= smoothstep(0.0, flou, p.y);
	float montant = smoothstep(0.03, 0.03 + flou, abs(fract(p.x * 1.5) - 0.5));
	float traverse = smoothstep(0.03, 0.03 + flou, abs(fract(p.y * 4.0) - 0.5));
	ALBEDO = couleur.rgb * force * baie * mix(0.35, 1.0, montant * traverse);
}
