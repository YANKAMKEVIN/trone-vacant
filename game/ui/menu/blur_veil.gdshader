shader_type canvas_item;
// Monde figé derrière le menu : image floutée (mip de l'écran) et assombrie. Un seul échantillon
// par pixel par niveau de flou : léger pour le mobile (bible : pas d'effet lourd sur l'interface).
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float amount : hint_range(0.0, 1.0) = 0.0;
uniform float blur_lod = 2.5;
uniform vec4 tint : source_color = vec4(0.04, 0.03, 0.07, 0.65);

void fragment() {
	vec3 world = textureLod(screen_tex, SCREEN_UV, blur_lod * amount).rgb;
	COLOR = vec4(mix(world, tint.rgb, tint.a * amount), 1.0);
}
