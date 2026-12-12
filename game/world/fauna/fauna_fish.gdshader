shader_type spatial;
// Poissons vus sous la surface : des ombres sombres à demi transparentes, juste au-dessus du plan
// de l'eau, dont la queue (z > 0) ondule. INSTANCE_CUSTOM.x : phase, .y : vitesse de nage
// (la queue bat plus vite quand le poisson file), .z : opacité (1 hors de l'eau, en plein saut).
render_mode blend_mix, cull_disabled, depth_draw_never, unshaded, shadows_disabled;

uniform float opacity : hint_range(0.0, 1.0) = 0.55;

varying float alpha;
varying vec3 tint;

void vertex() {
	tint = COLOR.rgb;
	alpha = mix(opacity, 1.0, INSTANCE_CUSTOM.z);
	float tail = max(VERTEX.z, 0.0);
	VERTEX.x += sin(TIME * (5.0 + INSTANCE_CUSTOM.y * 9.0) + INSTANCE_CUSTOM.x * 6.2831) * tail * 0.6;
}

void fragment() {
	ALBEDO = tint;
	ALPHA = alpha;
}
