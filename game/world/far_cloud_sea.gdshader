// Nappe lointaine : bord fondu dans le panorama, plutôt qu'un disque coupé à l'horizon.
shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, shadows_disabled, blend_mix;

uniform float opaque_until = 900.0;
uniform float outer_radius = 1400.0;
varying float cloud_radius;

void vertex() {
	cloud_radius = length(VERTEX.xz);
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ALPHA = 1.0 - smoothstep(opaque_until, outer_radius, cloud_radius);
}
