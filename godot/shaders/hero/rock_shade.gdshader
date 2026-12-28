// What throws a rock's shadow: a coarser level of it than the one drawn (hero_ground.gd `_make_rocks`), pulled in by as much as
// that level may stray, so that it never stands out of the rock and darkens its lit side.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

uniform vec3 eye_pos;
uniform float px_angle = 0.0013;
uniform float coarse = 0.14;                     // the shadow's lod_bias: the level strays up to a pixel over this
uniform float most = 0.1;                        // metres of the model, at most

void vertex() {
	float size = length(MODEL_MATRIX[0].xyz);
	float dist = distance((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz, eye_pos);
	VERTEX -= NORMAL * min(dist * px_angle / (coarse * size), most);
}
