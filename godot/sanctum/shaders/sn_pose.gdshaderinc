// THE POSE OF A ROBE: how the same threads lie on one who stands, sits, kneels, walks or bows. Shared by the figure one sees (sn_robe) and by
// the shadow it throws (sn_shade), which are two shapes. `how` is the figure's INSTANCE_CUSTOM (x: how much one walks, y: where in the stride,
// radians, z: how deep the bow, w: 1 sat, -1 knelt); v and n go in as one who stands; then the place and the normal of the same thread, sat
// and knelt.
vec2 turn(vec2 q, float a) {
	float c = cos(a);
	float s = sin(a);
	return vec2(c * q.x - s * q.y, s * q.x + c * q.y);
}

void pose(inout vec3 v, inout vec3 n, vec4 how, vec3 v_sat, vec3 v_knelt, vec3 n_sat, vec3 n_knelt) {
	float walk = how.x;
	float stride = how.y;
	float bow = how.z;
	float sit = max(how.w, 0.0);
	float kneel = max(-how.w, 0.0);
	float h0 = v.y;
	float x0 = v.x;
	if (sit > 0.0) {
		// down and back onto the seat: the knees go first, the back after them
		float k = smoothstep(0.0, 1.0, clamp(sit * 1.25 - 0.25 * smoothstep(0.2, 1.4, h0), 0.0, 1.0));
		v = mix(v, v_sat, k);
		n = mix(n, n_sat, k);
	}
	if (kneel > 0.0) {
		float k = smoothstep(0.0, 1.0, kneel);
		v = mix(v, v_knelt, k);
		n = mix(n, n_knelt, k);
	}
	// the walk: a knee pushes the front of the robe, the other leg lets it fall back; the shoulders answer the hips
	float low = smoothstep(0.98, 0.05, h0) * walk;
	float side = clamp(x0 / 0.17, -1.0, 1.0);
	float leg = sin(stride) * side;
	v.z += low * (leg * 0.155 - 0.035);
	v.y += low * 0.030 * max(0.0, leg) * smoothstep(-0.1, 0.25, v.z);
	v.x *= 1.0 - 0.10 * low * (1.0 - abs(sin(stride)));
	float tw = walk * 0.075 * sin(stride) * smoothstep(0.85, 1.25, h0);
	v.zx = turn(v.zx, -tw);
	n.zx = turn(n.zx, -tw);
	v.x += walk * 0.014 * cos(stride);
	v.y += walk * (0.016 * abs(cos(stride)) - 0.012);
	// the bow: the back from the hips, the neck after it
	float hip = mix(mix(0.95, 0.54, sit), 0.24, kneel);
	float lean = bow * 0.62 * smoothstep(hip - 0.04, hip + 0.40, v.y) + walk * 0.045 * smoothstep(0.2, 1.4, h0);
	vec2 q = turn(vec2(v.y - hip, v.z), lean);
	v.y = hip + q.x;
	v.z = q.y;
	n.yz = turn(n.yz, lean);
}
