shader_type spatial;
render_mode blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// WHAT COLOURED GLASS GIVES BACK: laid over sn_tint, which only takes. Without it a pane before a dark floor is not there at all. The lamps and
// the windows lie in it as they do in any polish, and a little of its own colour with them; more along its edge than square on.
uniform vec3 tint = vec3(0.95, 0.62, 0.18);
uniform float body = 0.30;
void fragment() {
	float c = abs(dot(normalize(NORMAL), normalize(VIEW)));
	ALBEDO = tint * body * mix(1.0, 2.2, pow(max(1.0 - c, 0.0), 3.0));
	ROUGHNESS = 0.08;
	SPECULAR = 0.8;
	ALPHA = 1.0;
}
