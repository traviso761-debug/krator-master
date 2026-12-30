shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A PEARL: white, a little warm from within, and two faint colours on it that go round with the eye.
uniform vec3 body = vec3(0.94, 0.90, 0.85);
uniform vec3 within = vec3(1.0, 0.56, 0.36);
uniform float warm = 0.16;
void fragment() {
	float f = 1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	vec3 round_ = 0.5 + 0.5 * cos(6.2831853 * (f * 1.10 + vec3(0.02, 0.36, 0.66)) + 0.5);
	ALBEDO = body * mix(vec3(1.0), round_ * 1.3, 0.08 + 0.42 * f * f);
	EMISSION = within * warm * (1.0 - 0.7 * f);
	ROUGHNESS = 0.20;
	SPECULAR = 0.65;
}
