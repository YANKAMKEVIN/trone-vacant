shader_type spatial;
// Rayon de lune qui tombe d'une fenêtre. On dessine les faces arrière d'une boîte et, pour
// chaque pixel, on mesure l'épaisseur de rayon que traverse le regard (de l'entrée dans la
// boîte jusqu'à sa sortie ou jusqu'au premier objet opaque) : bords doux, aucun plan visible,
// et le rayon s'arrête net derrière une colonne. Un seul échantillon de profondeur par pixel.
render_mode blend_add, unshaded, cull_front, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec4 beam_color : source_color = vec4(0.62, 0.74, 1.0, 1.0);
// Lumière par mètre de rayon traversé.
uniform float intensity = 0.06;
// Distance où le rayon a disparu (0 : jamais).
uniform float reach = 0.0;
uniform vec3 half_size = vec3(1.0, 1.8, 4.0);
uniform sampler2D depth_texture : hint_depth_texture, filter_nearest;

varying vec3 camera_local;
varying vec3 back_local;

void vertex() {
	back_local = VERTEX;
	camera_local = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
}

void fragment() {
	vec3 ray = back_local - camera_local;
	float back_distance = length(ray);
	vec3 dir = ray / back_distance;
	// Entrée du regard dans la boîte (0 si la caméra est dedans).
	vec3 inv_dir = 1.0 / dir;
	vec3 t1 = (-half_size - camera_local) * inv_dir;
	vec3 t2 = (half_size - camera_local) * inv_dir;
	vec3 t_min = min(t1, t2);
	float enter = max(max(max(t_min.x, t_min.y), t_min.z), 0.0);
	// Premier objet opaque sur ce pixel.
	float depth = texture(depth_texture, SCREEN_UV).r;
	vec4 view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
	float scene_distance = length(view.xyz / view.w);
	float leave = min(back_distance, scene_distance);
	float thickness = max(leave - enter, 0.0);
	// Milieu du trajet : s'efface vers le bout du rayon et sur ses côtés.
	vec3 middle = camera_local + dir * (enter + leave) * 0.5;
	float t = clamp(0.5 - middle.z / (2.0 * half_size.z), 0.0, 1.0);
	float along = smoothstep(0.0, 0.1, t) * pow(1.0 - t, 1.4);
	vec2 side = abs(middle.xy / half_size.xy);
	float soft = (1.0 - smoothstep(0.35, 1.0, side.x)) * (1.0 - smoothstep(0.35, 1.0, side.y));
	float drift = 0.85 + 0.15 * sin(TIME * 0.4 + middle.y * 1.3 + middle.x * 0.7);
	float close = reach > 0.0 ? 1.0 - smoothstep(reach * 0.45, reach, enter) : 1.0;
	ALBEDO = beam_color.rgb * close * intensity * thickness * along * soft * drift;
}
