shader_type canvas_item;
// Un disque fin et un recadrage d’affichage, partagé par les portraits du combat 3D.
uniform float crop_scale = 0.76;
uniform float center_y = 0.4;
uniform vec4 rim_color : source_color;
uniform vec2 atlas_origin = vec2(0.0);
uniform vec2 atlas_extent = vec2(1.0);
uniform vec4 background_color : source_color = vec4(0.0);

varying vec4 portrait_modulate;

void vertex() {
	portrait_modulate = COLOR;
}

void fragment() {
	vec2 local_uv = (UV - atlas_origin) / atlas_extent;
	vec2 crop_uv = (local_uv - vec2(0.5)) * crop_scale + vec2(0.5, center_y);
	vec4 portrait = texture(TEXTURE, atlas_origin + crop_uv * atlas_extent);
	if (background_color.a > 0.0) {
		portrait.rgb = mix(background_color.rgb, portrait.rgb, portrait.a);
		portrait.a = background_color.a + (1.0 - background_color.a) * portrait.a;
	}
	float radius = distance(local_uv, vec2(0.5));
	float edge = max(fwidth(radius), 0.001);
	float rim = smoothstep(0.48 - edge, 0.48, radius);
	portrait.rgb = mix(portrait.rgb, rim_color.rgb, rim);
	portrait.a *= 1.0 - smoothstep(0.5 - edge, 0.5, radius);
	COLOR = portrait * portrait_modulate;
}
