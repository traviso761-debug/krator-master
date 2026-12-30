shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, specular_schlick_ggx;
// CLEAR GLASS: hardly there, green where one looks along it. `warm`: a flame stands in it (a lamp's glass), and it glows a little where it is thickest.
uniform vec3 tint = vec3(0.42, 0.62, 0.52);
uniform vec3 warm = vec3(0.0);
void fragment() {
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = tint * 0.4;
	ALPHA = 0.10 + 0.55 * f;
	EMISSION = warm * (0.35 + 0.65 * f);
	ROUGHNESS = 0.06;
	SPECULAR = 0.6;
}
