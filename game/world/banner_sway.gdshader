shader_type spatial;
// Bannière en tissu : le haut est fixé à la tringle, le bas ondule doucement vers la salle.
// Une seule texture lue, pas de calcul de lumière particulier : bon marché sur mobile.

uniform sampler2D albedo_texture : source_color, filter_linear_mipmap_anisotropic;
uniform float amplitude = 0.05;
uniform float speed = 0.9;
uniform float roughness_value = 0.9;

void vertex() {
	// UV.y = 0 en haut, 1 en bas : l'ondulation croît vers le bas.
	float free_part = UV.y * UV.y;
	float phase = TIME * speed + NODE_POSITION_WORLD.x * 1.7 + NODE_POSITION_WORLD.z * 0.9;
	VERTEX.z += amplitude * free_part * (0.6 + 0.4 * sin(phase)) * (0.5 + 0.5 * sin(UV.y * 4.0 + phase * 1.3));
}

void fragment() {
	vec4 color = texture(albedo_texture, UV);
	ALBEDO = color.rgb;
	// Bannière détourée (pointe, franges) : découpe nette, sans tri de transparence.
	ALPHA = color.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ROUGHNESS = roughness_value;
}
