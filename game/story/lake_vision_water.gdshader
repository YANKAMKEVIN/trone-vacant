shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled;
uniform float vision_temps = 0.0;
varying vec3 monde;
void vertex() { monde = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
 float wave = sin(monde.x * 5.0 + monde.z * 2.3 + vision_temps * 0.5)
  * sin(monde.z * 7.5 - vision_temps * 0.7);
 float gleam = pow(max(0.0, sin(monde.x * 13.0 + wave * 2.0)), 18.0);
 float path = exp(-pow(monde.x * 0.55, 2.0));
 float ripple = 0.0;
 for (int i = 0; i < 6; i++) {
  float age = vision_temps - float(i) * 0.8;
  vec2 foot = vec2((i % 2 == 0) ? -0.10 : 0.10, 1.8 - float(i) * 0.34);
  float radius = length(monde.xz - foot);
  float ring = 1.0 - smoothstep(0.012, 0.04, abs(radius - age * 0.32));
  ripple += ring * max(0.0, 1.0 - age / 3.2) * step(0.0, age);
 }
 ALBEDO = mix(vec3(0.012, 0.031, 0.055), vec3(0.09, 0.24, 0.30), path * 0.4);
 EMISSION = vec3(0.18, 0.40, 0.47) * (gleam * path * 0.055 + ripple * 0.18);
 ROUGHNESS = 0.26;
 SPECULAR = 0.35;
 NORMAL_MAP = vec3(0.5 + wave * 0.025, 0.5 + cos(monde.z * 6.0) * 0.018, 1.0);
 ALPHA = 0.67;
}
