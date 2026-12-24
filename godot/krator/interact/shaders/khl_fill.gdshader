shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled, depth_draw_never, depth_test_default, blend_mix, ambient_light_disabled;
stencil_mode write, compare_always, 77;
// the thing itself: marked in the stencil, and washed with its colour. (77: khighlight.gd puts another number there for things that stand
// before one another, so that each keeps the whole of its own outline)
#include "res://krator/interact/shaders/khl.gdshaderinc"
uniform float wash = 0.04;
varying float dist;

void vertex() {
	vec3 p = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	dist = length(p);
	POSITION = khl_hull(PROJECTION_MATRIX, p, vec3(0.0), 0.0, VIEWPORT_SIZE);
}

void fragment() {
	vec4 c = khl_colour(dist);
	ALBEDO = c.rgb;
	ALPHA = c.a * wash * (1.0 + boost);
}
