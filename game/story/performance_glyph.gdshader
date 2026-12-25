shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform vec4 teinte : source_color = vec4(0.1, 0.9, 0.8, 1.0);
uniform float energie = 1.8;
uniform float revelation : hint_range(0.0, 1.0) = 0.0;
void fragment() {
 ALBEDO = teinte.rgb;
 EMISSION = teinte.rgb * energie;
 ALPHA = teinte.a * revelation;
}
