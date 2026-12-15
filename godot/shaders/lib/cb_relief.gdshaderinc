// The Twins' mountain relief offset for the catch-bowl region (`godot/krator/catch_bowl_relief.gd`): a 500 m R32F grid
// of metres added to the scale model's heights. `cb_relief_tri` is the exact twin of `KratorCatchBowlRelief.at`
// (same triangles as the terrain mesh); `cb_relief_grad` is a smooth central-difference gradient for shading normals.
uniform sampler2D cb_relief_tex : filter_nearest, repeat_disable;
uniform vec4 cb_relief_box = vec4(0.0, 0.0, 1.0, 1.0);   // x0, z0, width, depth in world metres
uniform vec2 cb_relief_dims = vec2(2.0, 2.0);
uniform bool has_relief_tex = false;

float cb_relief_fetch(ivec2 p) {
	ivec2 mx = ivec2(cb_relief_dims) - ivec2(1);
	return texelFetch(cb_relief_tex, clamp(p, ivec2(0), mx), 0).r;
}

float cb_relief_tri(vec2 wp_xz) {
	if (!has_relief_tex) {
		return 0.0;
	}
	vec2 rel = (wp_xz - cb_relief_box.xy) / max(cb_relief_box.zw, vec2(1.0));
	if (any(lessThan(rel, vec2(0.0))) || any(greaterThan(rel, vec2(1.0)))) {
		return 0.0;
	}
	vec2 g = rel * (cb_relief_dims - 1.0);
	ivec2 i0 = min(ivec2(floor(g)), ivec2(cb_relief_dims) - ivec2(2));
	vec2 f = g - vec2(i0);
	float h00 = cb_relief_fetch(i0);
	float h10 = cb_relief_fetch(i0 + ivec2(1, 0));
	float h01 = cb_relief_fetch(i0 + ivec2(0, 1));
	float h11 = cb_relief_fetch(i0 + ivec2(1, 1));
	return (f.x + f.y <= 1.0)
		? (h00 + f.x * (h10 - h00) + f.y * (h01 - h00))
		: (h11 + (1.0 - f.x) * (h01 - h11) + (1.0 - f.y) * (h10 - h11));
}

float cb_relief_bilin(vec2 wp_xz) {
	vec2 rel = (wp_xz - cb_relief_box.xy) / max(cb_relief_box.zw, vec2(1.0));
	if (any(lessThan(rel, vec2(0.0))) || any(greaterThan(rel, vec2(1.0)))) {
		return 0.0;
	}
	vec2 g = rel * (cb_relief_dims - 1.0);
	ivec2 i0 = ivec2(floor(g));
	vec2 f = g - vec2(i0);
	float a = mix(cb_relief_fetch(i0), cb_relief_fetch(i0 + ivec2(1, 0)), f.x);
	float b = mix(cb_relief_fetch(i0 + ivec2(0, 1)), cb_relief_fetch(i0 + ivec2(1, 1)), f.x);
	return mix(a, b, f.y);
}

// d(offset)/dx, d(offset)/dz in metres per metre, smoothed over one grid step
vec2 cb_relief_grad(vec2 wp_xz) {
	if (!has_relief_tex) {
		return vec2(0.0);
	}
	float s = cb_relief_box.z / max(cb_relief_dims.x - 1.0, 1.0);
	float hx = cb_relief_bilin(wp_xz + vec2(s, 0.0)) - cb_relief_bilin(wp_xz - vec2(s, 0.0));
	float hz = cb_relief_bilin(wp_xz + vec2(0.0, s)) - cb_relief_bilin(wp_xz - vec2(0.0, s));
	return vec2(hx, hz) / (2.0 * s);
}
