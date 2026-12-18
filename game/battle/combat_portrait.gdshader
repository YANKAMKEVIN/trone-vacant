shader_type canvas_item;
// Un disque fin et un recadrage d’affichage, partagé par les portraits du combat 3D.
uniform float crop_scale = 0.76;
uniform float center_y = 0.4;
uniform vec4 rim_color : source_color;

varying vec4 portrait_modulate;

void vertex() {
	portrait_modulate = COLOR;
}

void fragment() {
	vec2 crop_uv = (UV - vec2(0.5)) * crop_scale + vec2(0.5, center_y);
	vec4 portrait = texture(TEXTURE, crop_uv);
	float radius = distance(UV, vec2(0.5));
	float edge = max(fwidth(radius), 0.001);
	float rim = smoothstep(0.48 - edge, 0.48, radius);
	portrait.rgb = mix(portrait.rgb, rim_color.rgb, rim);
	portrait.a *= 1.0 - smoothstep(0.5 - edge, 0.5, radius);
	COLOR = portrait * portrait_modulate;
}
