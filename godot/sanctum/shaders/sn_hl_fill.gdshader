shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled, depth_draw_never, depth_test_default, blend_mix, ambient_light_disabled;
stencil_mode write, compare_always, 77;
// somebody, as krator/interact/shaders/khl_fill.gdshader does a thing: posed as sn_robe.gdshader poses them, or the outline stands beside the one it is of
#include "res://krator/interact/shaders/khl.gdshaderinc"
#include "res://sanctum/shaders/sn_pose.gdshaderinc"
uniform float hem = 0.012;
uniform float wash = 0.10;
varying float dist;

void vertex() {
	vec3 v = VERTEX;
	vec3 n = NORMAL;
	pose(v, n, INSTANCE_CUSTOM, CUSTOM0.xyz, CUSTOM1.xyz, CUSTOM2.xyz, CUSTOM3.xyz);
	sway(v, VERTEX, MODEL_MATRIX[3].xyz, INSTANCE_CUSTOM.x, hem, TIME);
	vec3 p = (MODELVIEW_MATRIX * vec4(v, 1.0)).xyz;
	dist = length(p);
	POSITION = khl_hull(PROJECTION_MATRIX, p, vec3(0.0), 0.0, VIEWPORT_SIZE);
}

void fragment() {
	vec4 c = khl_colour(dist);
	ALBEDO = c.rgb;
	ALPHA = c.a * wash * (1.0 + boost);
}
