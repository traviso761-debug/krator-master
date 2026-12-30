shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled, depth_draw_never, depth_test_default, blend_mix, ambient_light_disabled;
stencil_mode read, write, compare_not_equal, 77;
// somebody's outline (krator/interact/shaders/khl_fill.gdshader does it for a thing; it is where they are): posed as cd_folk.gdshader poses them
#include "res://krator/interact/shaders/khl.gdshaderinc"
#include "res://citadel/shaders/cd_folk_pose.gdshaderinc"
instance uniform vec4 now : instance_index(2) = vec4(0.0);
varying float dist;

void vertex() {
	vec3 v = VERTEX;
	vec3 n = NORMAL;
	posed(v, n, now, CUSTOM0, CUSTOM1, CUSTOM2, CUSTOM3);
	vec3 p = (MODELVIEW_MATRIX * vec4(v, 1.0)).xyz;
	dist = length(p);
	POSITION = khl_hull(PROJECTION_MATRIX, p, vec3(0.0), 0.0, VIEWPORT_SIZE);
}

void fragment() {
	vec4 c = khl_over(dist);
	ALBEDO = c.rgb;
	ALPHA = c.a;
}
