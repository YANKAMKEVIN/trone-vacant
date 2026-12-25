shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap;
varying float profondeur;
void vertex() { profondeur = -(MODEL_MATRIX * vec4(VERTEX, 1.0)).y; }
void fragment() {
 vec4 col = texture(albedo_texture, UV);
 if (col.a < 0.15) { discard; }
 ALBEDO = col.rgb * vec3(0.18, 0.32, 0.42);
 ALPHA = col.a * 0.42 * (1.0 - smoothstep(0.7, 2.0, profondeur));
}
