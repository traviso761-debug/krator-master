shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled, depth_draw_never, depth_test_disabled, blend_mix, ambient_light_disabled;
stencil_mode read, compare_greater, 71;
// the world a step darker while the key is held (khighlight.gd, dusk): drawn last of all, wherever the stencil has none of the outlines' numbers (they
// begin at 71), so that what is outlined stays in its own light. A line can be read on black without it; on white marble in the sun it cannot
uniform float dusk = 0.0;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
	vec2 q = SCREEN_UV * 2.0 - 1.0;
	ALBEDO = vec3(0.0);
	ALPHA = clamp(dusk * (0.92 + 0.22 * dot(q, q)), 0.0, 1.0);
}
