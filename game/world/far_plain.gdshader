shader_type spatial;
render_mode fog_disabled, cull_disabled;
// Plaine, tables rocheuses et arbres du lointain ([FarPlain]) : couleur des sommets éclairée par le
// soleil du lieu, puis voilée par la brume. Le voile part comme le brouillard du moteur au pied du
// village, mais plafonne : au loin, les silhouettes restent lisibles.

uniform vec4 haze : source_color = vec4(0.8, 0.7, 0.6, 1.0);
// Couleur de la brume au fond : plus sombre que celle du pied, elle détache les reliefs du ciel.
uniform vec4 haze_far : source_color = vec4(0.8, 0.7, 0.6, 1.0);
// Teinte du moment : la nuit, la plaine bleuit et s'éteint avec le village.
uniform vec4 tone : source_color = vec4(1.0);
uniform float haze_density = 0.008;
uniform float haze_max = 0.7;
uniform sampler2D detail_texture : source_color, filter_linear_mipmap, repeat_enable, hint_default_white;
uniform float detail_scale = 0.12;
uniform float detail = 0.0;
// Bancs de roche sur les falaises (alpha des sommets : part de falaise).
uniform float strata = 0.0;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float away = distance(world_pos, CAMERA_POSITION_WORLD);
	float veil = haze_max * (1.0 - exp(-away * haze_density / haze_max));
	vec3 grain = texture(detail_texture, world_pos.xz * detail_scale).rgb;
	float light_grain = mix(1.0, 0.45 + dot(grain, vec3(0.37)) * 1.1, detail * exp(-away * 0.012));
	float cliff = COLOR.a * strata;
	float band = 0.88 + 0.08 * sin(world_pos.y * 0.21 + sin(world_pos.x * 0.02) * 2.0)
		+ 0.04 * sin(world_pos.y * 0.47 + world_pos.z * 0.01);
	ALBEDO = COLOR.rgb * tone.rgb * light_grain * mix(1.0, band, cliff) * (1.0 - veil);
	EMISSION = mix(haze.rgb, haze_far.rgb, smoothstep(40.0, 420.0, away)) * veil;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
