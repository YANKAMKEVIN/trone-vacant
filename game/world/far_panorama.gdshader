// Panorama peint d'une région (voie C, lot C1) : bande à 360° sur un cylindre qui suit la
// caméra. Teinté par la lumière du moment, fondu vers la brume en bas (il rejoint la mer de
// nuages) et vers le ciel en haut (le ciel procédural reprend la main). Sans lumière ni brouillard
// du moteur : la brume est déjà dans la peinture et dans le fondu.
shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, shadows_disabled, blend_mix;

// La bande peut venir en trois morceaux côte à côte (chaque image reste sous 2048 px).
uniform sampler2D panorama : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D panorama_2 : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D panorama_3 : source_color, filter_linear_mipmap, repeat_enable;
uniform int parts = 1;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 haze : source_color = vec4(0.75, 0.8, 0.85, 1.0);
uniform float offset = 0.0;
// Parts de la hauteur fondues en bas (brume) et en haut (ciel).
uniform float haze_band = 0.28;
uniform float sky_band = 0.3;
// Hauteur où la bande a fini de céder au ciel peint et à la lune (1 : tout en haut).
uniform float sky_end = 1.0;
// Le flanc d'un cylindre de Godot ne couvre que la moitié haute de ses UV : à 1, on ne voit que le haut de la
// peinture ; à 2, la peinture entière, contreforts et mer de nuages compris.
uniform float etendue = 1.0;

void fragment() {
	float down = UV.y * etendue;
	float around = fract(UV.x + offset) * float(parts);
	vec2 uv = vec2(fract(around), down);
	// Dérivées prises sur la bande entière : pas de couture de mipmap entre deux morceaux.
	vec2 dx = dFdx(vec2(UV.x * float(parts), down));
	vec2 dy = dFdy(vec2(UV.x * float(parts), down));
	vec3 color;
	if (around < 1.0) {
		color = textureGrad(panorama, uv, dx, dy).rgb;
	} else if (around < 2.0) {
		color = textureGrad(panorama_2, uv, dx, dy).rgb;
	} else {
		color = textureGrad(panorama_3, uv, dx, dy).rgb;
	}
	color *= tint.rgb;
	float from_bottom = 1.0 - down;
	color = mix(haze.rgb, color, smoothstep(0.0, haze_band, from_bottom));
	ALBEDO = color;
	ALPHA = 1.0 - smoothstep(sky_end - sky_band, sky_end, from_bottom);
}
