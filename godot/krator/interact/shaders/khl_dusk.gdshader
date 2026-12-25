shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled, depth_draw_never, depth_test_disabled, blend_mix, ambient_light_disabled;
// the world a step darker while the key is held: drawn over everything and under the outlines, which keep their brightness (khighlight.gd, dusk).
// A line of light can be read on black without it; on white marble in the sun it cannot
uniform float dusk = 0.0;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
	vec2 q = SCREEN_UV * 2.0 - 1.0;
	ALBEDO = vec3(0.0);
	ALPHA = clamp(dusk * (0.92 + 0.22 * dot(q, q)), 0.0, 1.0);
}
