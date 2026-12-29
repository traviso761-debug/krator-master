shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, diffuse_burley, specular_disabled;
// THE LAND ROUND THE EASTERN WATCH (ls_z_hours.gd): over the eight windows, in ink on the plaster, what is to be seen in them, all the way round. Whoever first sat here drew it, so that
// the next would know at once if anything was different. In one place something was: there the ridge has been crossed out, and drawn again lower. UV in metres: round the room, and up.
uniform float round_ = 26.94;        // once round
uniform float high = 1.20;
uniform vec4 fell = vec4(5.42, 0.62, 0.155, 0.0);      // where the ridge came down: along, half how broad, how far

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}
// heights at n places round the room, and straight from each to the next: mountains as one draws them
float saw(float t, float n, float s) {
	float x = t * n;
	float i = floor(x);
	float a = h1(vec2(mod(i, n), s));
	float b = h1(vec2(mod(i + 1.0, n), s));
	return mix(a, b, x - i);
}
float ridge(float u) {
	float t = fract(u / round_);
	return 0.36 + 0.30 * saw(t, 17.0, 3.0) + 0.155 * saw(t + 0.013, 43.0, 9.0) + 0.060 * saw(t, 118.0, 21.0) + 0.022 * saw(t, 331.0, 5.0);
}
float near_(float u) {
	float t = fract(u / round_);
	return 0.10 + 0.17 * saw(t + 0.021, 11.0, 31.0) + 0.050 * saw(t, 37.0, 47.0) + 0.014 * saw(t, 190.0, 13.0);
}
float pen(float d, float w, float px) {
	float e = max(w, 0.5 * px);
	return (1.0 - smoothstep(e - 0.5 * px, e + 0.5 * px, d)) * min(1.0, w / e);
}

void fragment() {
	float u = UV.x;
	float y = UV.y;
	float px = max(max(length(vec2(dFdx(UV.x), dFdy(UV.x))), length(vec2(dFdx(UV.y), dFdy(UV.y)))), 1e-5);
	float hu = u + 0.002 * (vn(vec2(u * 60.0, y * 60.0)) - 0.5);
	float e = 0.004;
	float was = ridge(hu);
	float gone = fell.z * smoothstep(1.0, 0.25, abs(u - fell.x) / fell.y) * (0.8 + 0.4 * vn(vec2(u * 9.0, 4.0)));
	float H = was - gone;
	float Hs = (ridge(hu + e) - ridge(hu - e)) / (2.0 * e);
	float N = near_(hu);
	float Ns = (near_(hu + e) - near_(hu - e)) / (2.0 * e);
	float press = 0.65 + 0.7 * vn(vec2(u * 3.1, 2.0));
	float ink = 0.0;
	// the far ridge, and in front of it a nearer one
	ink = max(ink, pen(abs(y - H) / sqrt(1.0 + Hs * Hs), 0.0046 * press, px));
	ink = max(ink, pen(abs(y - N) / sqrt(1.0 + Ns * Ns), 0.0036 * press, px) * 0.9);
	// the side of each that lies in the shade
	float under = H - y;
	if (under > 0.0 && y > N) {
		float s = (hu * 0.62 + y * 0.78) / 0.0165;
		float on = smoothstep(0.25, 1.1, -Hs) + 0.45 * smoothstep(0.62, 0.75, vn(vec2(u * 5.0, y * 9.0)));
		float len = 0.055 + 0.17 * h1(vec2(floor(s), 3.0));
		ink = max(ink, pen(abs(fract(s) - 0.5) * 0.0165, 0.0015, px) * clamp(on, 0.0, 1.0) * (1.0 - smoothstep(len * 0.6, len, under)) * 0.85);
	}
	float under2 = N - y;
	if (under2 > 0.0) {
		float s = (hu * 0.80 - y * 0.60) / 0.0205;
		float len = 0.03 + 0.10 * h1(vec2(floor(s), 8.0));
		ink = max(ink, pen(abs(fract(s) - 0.5) * 0.0205, 0.0014, px) * smoothstep(0.1, 0.7, Ns) * (1.0 - smoothstep(len * 0.6, len, under2)) * 0.8);
	}
	// from every peak that has a name a thread goes up to a sign
	float n = 17.0;
	float t = fract(u / round_) * n;
	float i = floor(t + 0.5);
	float a = h1(vec2(mod(i, n), 3.0));
	if (a > h1(vec2(mod(i + 1.0, n), 3.0)) && a > h1(vec2(mod(i + n - 1.0, n), 3.0))) {
		float dx = (t - i) / n * round_ + 0.03 * (h1(vec2(i, 77.0)) - 0.5);
		float top = 0.98 + 0.05 * h1(vec2(i, 51.0));
		if (y > H + 0.020 && y < top - 0.024) { ink = max(ink, pen(abs(dx), 0.0013, px) * step(0.35, fract(y / 0.016)) * 0.8); }
		vec2 q = vec2(dx, y - top);
		float sort = floor(h1(vec2(i, 91.0)) * 4.0);
		ink = max(ink, pen(abs(length(q) - 0.021), 0.0017, px));
		if (sort < 0.5) { ink = max(ink, 1.0 - smoothstep(0.0055, 0.0055 + px, length(q))); }
		else if (sort < 1.5) { ink = max(ink, pen(min(abs(q.x), abs(q.y)), 0.0013, px) * step(length(q), 0.021)); }
		else if (sort < 2.5) { ink = max(ink, pen(abs(length(q) - 0.0115), 0.0012, px)); }
		else { ink = max(ink, pen(abs(q.y), 0.0014, px) * step(abs(q.x), 0.032)); }
	}
	// where the land lies flat there is only a line, and birds were let be
	ink = max(ink, pen(abs(y - 0.030), 0.0012, px) * 0.7);
	// what came down: the old line is there still, and strokes through it
	float old = 0.0;
	if (gone > 0.012) {
		old = pen(abs(y - was) / sqrt(1.0 + Hs * Hs), 0.0032, px) * 0.62;
		float s = (hu * 0.88 + y * 0.47) / 0.046;
		float m = was - gone * 0.42;
		old = max(old, pen(abs(fract(s) - 0.5) * 0.046, 0.0019, px) * (1.0 - smoothstep(0.045, 0.055, abs(y - m))));
	}
	// eight hundred years: it is brown, it has gone where the damp was, and has been gone over once with a finer pen
	float lost = smoothstep(0.55, 0.80, vn(vec2(u * 0.9 + 3.0, y * 2.3)) * 0.65 + vn(vec2(u * 4.3, y * 6.0)) * 0.35);
	ink *= mix(1.0, 0.34, lost) * (0.72 + 0.28 * vn(vec2(u, y) * 160.0));
	float stain = 0.055 * smoothstep(0.35, 0.8, vn(vec2(u * 1.7, y * 1.2 + 9.0)));
	ALBEDO = mix(vec3(0.060, 0.034, 0.020), vec3(0.230, 0.040, 0.020), clamp(old * 2.0 - ink, 0.0, 1.0));
	float in_ = smoothstep(0.0, 0.06, y) * smoothstep(high, high - 0.06, y);
	ALPHA = clamp(max(ink * 0.86, old * 0.9) + stain * in_, 0.0, 0.94);
	ROUGHNESS = 0.95;
}
