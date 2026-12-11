// Panorama peint d'une région (voie C, lot C1) : bande à 360° sur un cylindre qui suit la
// caméra. Teinté par la lumière du moment, fondu vers la brume en bas (il rejoint la mer de
// nuages) et vers le ciel en haut (le ciel procédural reprend la main). Sans lumière ni brouillard
// du moteur : la brume est déjà dans la peinture et dans le fondu.
shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, shadows_disabled, blend_mix;

uniform sampler2D panorama : source_color, filter_linear_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 haze : source_color = vec4(0.75, 0.8, 0.85, 1.0);
uniform float offset = 0.0;
// Parts de la hauteur fondues en bas (brume) et en haut (ciel).
uniform float haze_band = 0.28;
uniform float sky_band = 0.3;

void fragment() {
	vec2 uv = vec2(fract(UV.x + offset), UV.y);
	vec3 color = texture(panorama, uv).rgb * tint.rgb;
	float from_bottom = 1.0 - UV.y;
	color = mix(haze.rgb, color, smoothstep(0.0, haze_band, from_bottom));
	ALBEDO = color;
	ALPHA = 1.0 - smoothstep(1.0 - sky_band, 1.0, from_bottom);
}
