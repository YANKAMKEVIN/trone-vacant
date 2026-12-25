shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled;
uniform float vision_temps = 0.0;
varying vec3 monde;
void vertex() { monde = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
 float wave = sin(dot(monde.xz, vec2(1.3, 1.9)) + vision_temps * 0.23)
  + 0.45 * sin(dot(monde.xz, vec2(-3.1, 1.7)) - vision_temps * 0.31);
 float gleam = pow(max(0.0, sin(dot(monde.xz, vec2(4.1, 6.7)) + wave)), 18.0);
 float path = exp(-pow(monde.x * 0.55, 2.0));
 float ripple = 0.0;
 for (int i = 0; i < 6; i++) {
  float step_time = 0.5 + float(i) * 0.85;
  float age = vision_temps - step_time;
  // Même trajectoire accélérée/freinée que le corps, pas une rangée de cercles à vitesse fixe.
  float stride_z = mix(1.8, -0.8, smoothstep(0.0, 5.6, step_time));
  vec2 foot = vec2((i % 2 == 0) ? -0.10 : 0.10, stride_z - 0.08);
  float radius = length(monde.xz - foot);
  float ring = 1.0 - smoothstep(0.012, 0.04, abs(radius - age * 0.32));
  ripple += ring * max(0.0, 1.0 - age / 3.2) * step(0.0, age);
 }
 ALBEDO = mix(vec3(0.012, 0.031, 0.055), vec3(0.09, 0.24, 0.30), path * 0.4);
 EMISSION = vec3(0.18, 0.40, 0.47) * (gleam * path * 0.008 + ripple * 0.18);
 ROUGHNESS = 0.65;
 SPECULAR = 0.12;
 NORMAL_MAP = vec3(0.5 + wave * 0.008, 0.5 + cos(monde.z * 1.9 + wave) * 0.008, 1.0);
 ALPHA = 0.67;
}
