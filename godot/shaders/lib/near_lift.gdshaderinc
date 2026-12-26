// WHAT STANDS ON THE LAND STANDS ON ITS HUMMOCKS TOO (krator/near_ground.gd). Within some fifty metres of the eye the ground is drawn with lumps, banks and
// tussock feet that the land's own height has not got, up to a hand and a half high; a plant laid out by that height sank in them, or stood in the air over
// the lane between two. near_lift(w, d): how high they stand at a place of the local frame, d metres from the eye; 0 where no near ground is drawn.
global uniform sampler2D k_lift : filter_linear, repeat_enable;      // the near ground's wide map (near/near_lie), 128 m a side: .r is its relief
global uniform vec4 k_lift_at;      // the local frame's zero in it (metres, x and z), how far from the eye it is good, and 1 where it stands at all

float near_lift(vec2 w, float d) {
	// (as ng_stands in lib/near_ground has it: it dies away before the map ends)
	float k = k_lift_at.w * (1.0 - smoothstep(0.42 * k_lift_at.z, 0.96 * k_lift_at.z + 1.0e-3, d));
	return k > 0.0 ? textureLod(k_lift, (w + k_lift_at.xy) / 128.0, 0.0).r * k : 0.0;
}

// the same, for a vertex still in its own instance's frame (m its MODEL_MATRIX, turned and stretched along its own axes)
vec3 near_lift_in(mat4 m, float d) {
	float h = near_lift(m[3].xz, d);
	return h == 0.0 ? vec3(0.0) : h * vec3(m[0].y / dot(m[0].xyz, m[0].xyz), m[1].y / dot(m[1].xyz, m[1].xyz), m[2].y / dot(m[2].xyz, m[2].xyz));
}
