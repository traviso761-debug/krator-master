shader_type spatial;
render_mode cull_back, blend_mix, depth_draw_never, diffuse_burley, specular_schlick_ggx, shadows_disabled;
// THE HAND ON THE POST (ls_z_red.gd): the left one, its four fingers round the edge. It is long dry: it has gone into the wood along the grain, is darkest at its rim, where it was
// thickest, and is hardly there in the hollow of the palm. UV: one picture folded round the edge, `size` in metres; `edge` from its left side to the fold, `foot` from its foot to the palm.
uniform vec2 size = vec2(0.23, 0.34);
uniform float edge = 0.07;
uniform float foot = 0.23;
uniform vec3 col = vec3(0.036, 0.0115, 0.0070);

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}
float cap(vec2 p, vec2 a, vec2 b, float ra, float rb) {
	vec2 pa = p - a;
	vec2 ba = b - a;
	float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
	return length(pa - ba * h) - mix(ra, rb, h);
}
float ell(vec2 p, vec2 c, vec2 r, float t) {
	p -= c;
	p = vec2(p.x * cos(t) + p.y * sin(t), -p.x * sin(t) + p.y * cos(t));
	return (length(p / r) - 1.0) * min(r.x, r.y);
}
float both(float a, float b, float k) { float h = max(k - abs(a - b), 0.0) / k; return min(a, b) - h * h * k * 0.25; }
// a run: from a, down by l, never quite straight, with a drop at the end of it
float run(vec2 p, vec2 a, float l, float r) {
	float t = clamp((a.y - p.y) / l, 0.0, 1.0);
	float x = a.x + 0.0016 * sin(t * 7.0 + a.x * 400.0) * t;
	return length(vec2(p.x - x, p.y - (a.y - l * t))) - r * (0.75 + 0.75 * smoothstep(0.90, 1.0, t));
}

void fragment() {
	vec2 p = vec2(fract(UV.x) * size.x - edge, (1.0 - UV.y) * size.y - foot);
	// the pads under the fingers, the ball of the thumb, the heel
	float d = ell(p, vec2(0.056, 0.001), vec2(0.0125, 0.038), 0.10);
	d = both(d, ell(p, vec2(0.092, 0.021), vec2(0.025, 0.0165), -0.55), 0.012);
	d = both(d, ell(p, vec2(0.096, -0.021), vec2(0.027, 0.0170), 0.22), 0.010);
	// the fingers: round the edge, and beyond the last joint the tips
	d = both(d, cap(p, vec2(0.043, 0.029), vec2(-0.020, 0.036), 0.0080, 0.0074), 0.005);
	d = both(d, cap(p, vec2(0.044, 0.010), vec2(-0.024, 0.0135), 0.0084, 0.0078), 0.005);
	d = both(d, cap(p, vec2(0.043, -0.010), vec2(-0.022, -0.0100), 0.0080, 0.0074), 0.005);
	d = both(d, cap(p, vec2(0.041, -0.028), vec2(-0.012, -0.0330), 0.0068, 0.0062), 0.005);
	d = min(d, cap(p, vec2(-0.032, 0.0375), vec2(-0.047, 0.0390), 0.0080, 0.0072));
	d = min(d, cap(p, vec2(-0.037, 0.0145), vec2(-0.054, 0.0150), 0.0084, 0.0074));
	d = min(d, cap(p, vec2(-0.034, -0.0100), vec2(-0.049, -0.0105), 0.0080, 0.0070));
	d = min(d, cap(p, vec2(-0.022, -0.0340), vec2(-0.033, -0.0355), 0.0066, 0.0058));
	// the thumb
	d = both(d, cap(p, vec2(0.088, 0.034), vec2(0.072, 0.063), 0.0098, 0.0084), 0.008);
	d = min(d, cap(p, vec2(0.066, 0.075), vec2(0.060, 0.088), 0.0092, 0.0080));
	float print_ = d;
	// what ran from it
	d = min(d, run(p, vec2(0.099, -0.032), 0.172, 0.0019));
	d = min(d, run(p, vec2(0.070, -0.030), 0.071, 0.0016));
	d = min(d, run(p, vec2(0.004, -0.034), 0.128, 0.0021));
	// along the grain, a hair's breadth farther than the hand did
	float g = 0.62 * vn(vec2(p.x * 820.0, p.y * 52.0)) + 0.38 * vn(vec2(p.x * 330.0 + 9.0, p.y * 27.0));
	d += (g - 0.52) * 0.0058;
	float blot = 0.6 * vn(p * 88.0 + 3.0) + 0.4 * vn(p * 240.0 + 11.0);
	float w = max(0.0011, fwidth(d));
	float body = smoothstep(w, -w, d);
	float rim = exp(-pow((d + 0.0019) / 0.0015, 2.0));
	float thin = smoothstep(0.030, 0.008, length((p - vec2(0.078, -0.002)) * vec2(1.0, 1.15))) * step(print_, 0.02);      // (the hollow)
	float a = body * (0.84 + 0.14 * rim + 0.70 * (blot - 0.5) + 0.25 * (g - 0.5));
	a *= 1.0 - 0.50 * thin * (1.0 - 0.7 * rim);
	a = max(a, 0.20 * thin * smoothstep(0.42, 0.60, blot));
	ALBEDO = col * (0.75 + 0.5 * g);
	ROUGHNESS = 0.60;
	SPECULAR = 0.30;
	ALPHA = clamp(a, 0.0, 0.93);
}
