shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled, depth_draw_never, depth_test_default, blend_mix, ambient_light_disabled;
stencil_mode read, write, compare_not_equal, 77;
#include "res://krator/interact/shaders/khl.gdshaderinc"
varying float dist;

void vertex() {
	vec3 p = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 n = mat3(MODELVIEW_MATRIX) * NORMAL;
	dist = length(p);
	POSITION = khl_hull(PROJECTION_MATRIX, p, n, khl_px(dist, VIEWPORT_SIZE), VIEWPORT_SIZE);
}

void fragment() {
	vec4 c = khl_colour(dist);
	ALBEDO = c.rgb;
	ALPHA = c.a;
}
