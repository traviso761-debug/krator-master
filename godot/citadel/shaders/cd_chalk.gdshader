shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, specular_disabled, shadows_disabled;
// CHALK on a wall or on paving. The picture is drawn on black (tools/make_fine.py chalk): how bright a point is, is how much of it lies there. UV 0..1.
uniform sampler2D pic : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float much = 0.92;
uniform float light = 0.86;
void fragment() {
	vec3 c = texture(pic, UV).rgb;
	float a = max(c.r, max(c.g, c.b));
	ALBEDO = c / max(a, 0.03) * light;
	ALPHA = smoothstep(0.015, 0.42, a) * much;
	ROUGHNESS = 1.0;
}
