shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, specular_schlick_ggx;
// CLEAR GLASS: hardly there, green where one looks along it.
uniform vec3 tint = vec3(0.42, 0.62, 0.52);
void fragment() {
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = tint * 0.4;
	ALPHA = 0.10 + 0.55 * f;
	ROUGHNESS = 0.06;
	SPECULAR = 0.6;
}
