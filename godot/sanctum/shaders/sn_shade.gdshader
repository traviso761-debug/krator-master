shader_type spatial;
render_mode unshaded, cull_disabled;
// THE SHADOW OF SOMEBODY: never seen itself (sn_folk.gd draws it for the lamps only). It takes the pose of the one it belongs to and does not
// breathe with him: there is no clock in here, and there must not be one. A lamp keeps its shadows from frame to frame until something in its
// light changes, and a thing whose shader knows the time changes in every frame.
#include "res://sanctum/shaders/sn_pose.gdshaderinc"

void vertex() {
	vec3 v = VERTEX;
	vec3 n = vec3(0.0, 1.0, 0.0);
	pose(v, n, INSTANCE_CUSTOM, CUSTOM0.xyz, CUSTOM1.xyz, n, n);
	VERTEX = v;
}

void fragment() {
	ALBEDO = vec3(0.0);
}
