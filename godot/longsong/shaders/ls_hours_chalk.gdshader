shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE SLATE ROUND THE OBSERVATORY (ls_z_hours.gd): a black band on the wall above the deck, and in chalk on it what was thought of last. Along its upper edge, in white paint, the degrees
// by which the roof is turned. Then the ways of the point that wanders, a dot to a night, with the loops in them; a fan of circles for the sky round the pole; the giant, and the sun's way
// behind it. It has been wiped with a sleeve more often than with a cloth. UV in metres: along the wall, and up from the ledge.
uniform float high = 1.30;
uniform float degree = 0.07658;      // so far apart are two degrees
uniform float first = 42.0;          // the azimuth at which UV.x is 0

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}
float seg(vec2 p, vec2 a, vec2 b) {
	vec2 d = b - a;
	float t = clamp(dot(p - a, d) / max(dot(d, d), 1e-9), 0.0, 1.0);
	return length(p - a - d * t);
}
// a line w broad (half), drawn as fine as this pixel can
float pen(float d, float w, float px) {
	float e = max(w, 0.5 * px);
	return (1.0 - smoothstep(e - 0.5 * px, e + 0.5 * px, d)) * min(1.0, w / e);
}

// where the wanderer stood in the n-th night of the k-th year that is drawn here
vec2 way(float n, float k) {
	float a = 6.2831853 / 62.0;
	float f = 1.7 + k * 2.1;
	float x = 0.0153 * n + 0.300 * sin(a * n + f);
	float y = 0.090 * sin(a * n + f + 1.15) + (0.00075 - 0.00050 * k) * n + 0.070 * sin(n * 0.011 + k);
	return vec2(x, y);
}

vec2 path(vec2 p, vec2 at, float k, float nights, float px) {
	vec2 q = p - at;
	if (q.x < -0.42 || q.x > nights * 0.0153 + 0.42 || abs(q.y) > 0.50) { return vec2(0.0); }
	float n0 = floor(q.x / 0.0153);
	float line = 9.0;
	float dot_ = 9.0;
	for (int j = -23; j <= 23; j++) {
		float n = n0 + float(j);
		if (n >= 0.0 && n < nights) {
			vec2 a = way(n, k);
			line = min(line, seg(q, a, way(n + 1.0, k)));
			float r = 0.0046 + 0.0030 * h1(vec2(n, k));
			dot_ = min(dot_, length(q - a) - r);
		}
	}
	return vec2(pen(line, 0.0013, px) * 0.55, 1.0 - smoothstep(-0.5 * px, 0.5 * px, dot_));
}

void fragment() {
	vec2 p = UV;
	float px = max(max(length(vec2(dFdx(UV.x), dFdy(UV.x))), length(vec2(dFdx(UV.y), dFdy(UV.y)))), 1e-5);
	vec2 hand = p + 0.0016 * vec2(vn(p * 31.0) - 0.5, vn(p * 29.0 + 7.0) - 0.5);      // (no line is quite straight)
	float ink = 0.0;
	// four ways of the wanderer, each begun where there was room
	vec2 c = path(hand, vec2(5.45, 0.80), 0.0, 165.0, px);
	c = max(c, path(hand, vec2(12.55, 0.72), 1.0, 220.0, px));
	c = max(c, path(hand, vec2(0.40, 0.50), 2.0, 110.0, px) * 0.75);
	c = max(c, path(hand, vec2(16.55, 0.62), 3.0, 270.0, px) * 0.9);
	ink = max(ink, max(c.x, c.y));
	// the sky about the pole: circles and rays, and the stars that have to be passed on the way
	vec2 f = hand - vec2(10.55, -1.45);
	float r = length(f);
	float an = atan(f.x, f.y);
	if (abs(an) < 0.66 && r > 1.62 && r < 2.66) {
		float ring = abs(fract((r - 1.64) / 0.20 + 0.5) - 0.5) * 0.20;
		float ray = abs(fract(an / 0.1309 + 0.5) - 0.5) * 0.1309 * r;
		float in_ = smoothstep(0.0, 0.01, 0.655 - abs(an));
		ink = max(ink, pen(ring, 0.0017, px) * 0.62 * in_);
		ink = max(ink, pen(ray, 0.0014, px) * 0.50 * in_);
		vec2 g = vec2(an * 9.0, r * 5.2);
		vec2 gi = floor(g);
		for (int i = -1; i <= 1; i++) {
			for (int j = -1; j <= 1; j++) {
				vec2 q = gi + vec2(float(i), float(j));
				float s = h1(q + 3.0);
				if (s > 0.38) {
					vec2 at = (q + 0.15 + 0.7 * vec2(h1(q + 11.0), h1(q + 23.0))) / vec2(9.0, 5.2);
					vec2 w = vec2(sin(at.x), cos(at.x)) * at.y;
					float m = mix(0.0042, 0.0130, pow(fract(s * 17.0), 3.0));
					float d = length(f - w);
					ink = max(ink, 1.0 - smoothstep(m - 0.5 * px, m + 0.5 * px, d));
					if (m > 0.0085) { ink = max(ink, pen(abs(d - m - 0.010), 0.0014, px) * 0.8); }
				}
			}
		}
	}
	// the giant, its belts, and behind it the way of the sun: a dot to a minute
	vec2 g = hand - vec2(4.06, 0.66);
	float R = 0.47;
	float d = length(g);
	ink = max(ink, pen(abs(d - R), 0.0030, px));
	ink = max(ink, pen(abs(d - R - 0.012), 0.0013, px) * 0.6);
	if (d < R) {
		vec2 t = vec2(g.x * 0.966 + g.y * 0.259, -g.x * 0.259 + g.y * 0.966);
		float b = t.y / R + 0.035 * (t.x / R) * (t.x / R);
		float belt = abs(fract(b * 4.0 + 0.5) - 0.5) / 4.0 * R;
		ink = max(ink, pen(belt, 0.0014, px) * 0.75);
		float k = floor(b * 4.0);
		float hatch = abs(fract((t.x * 0.8 + t.y) / 0.017) - 0.5) * 0.017 / 1.28;
		if (mod(k, 2.0) == 0.0 && b > -0.8 && b < 0.8) { ink = max(ink, pen(hatch, 0.0007, px) * 0.42 * smoothstep(R, R * 0.7, d)); }
	}
	float sx = g.x / 0.0145;
	float sy = 0.21 - 0.10 * g.x - 0.16 * g.x * g.x;
	if (abs(g.x) < 0.90) {
		vec2 q = vec2((sx - floor(sx + 0.5)) * 0.0145, g.y - sy);
		float seen = abs(g.x) > 0.83 ? 0.0 : (d < R ? 0.40 : 1.0);
		ink = max(ink, (1.0 - smoothstep(0.0042 - 0.5 * px, 0.0042 + 0.5 * px, length(q))) * seen);
		if (abs(abs(sx) - 59.0) < 3.0) { ink = max(ink, pen(abs(length(vec2(abs(g.x) - 0.855, g.y - (0.21 - 0.10 * sign(g.x) * 0.855 - 0.1170))) - 0.020), 0.0012, px)); }
	}
	// a few long lines that were wanted for something, and strokes in eights
	ink = max(ink, pen(seg(hand, vec2(5.15, 0.08), vec2(8.35, 1.10)), 0.0013, px) * 0.6);
	ink = max(ink, pen(seg(hand, vec2(12.10, 1.06), vec2(15.20, 0.16)), 0.0013, px) * 0.6);
	ink = max(ink, pen(seg(hand, vec2(12.35, 0.12), vec2(15.05, 1.14)), 0.0013, px) * 0.45);
	vec2 z = hand - vec2(7.55, 0.13);
	if (z.x > 0.0 && z.x < 1.02 && z.y > 0.0 && z.y < 0.27) {
		vec2 q = vec2(mod(z.x, 0.128), mod(z.y, 0.09));
		float i = floor(q.x / 0.0135);
		if (i < 7.0) { ink = max(ink, pen(abs(q.x - (i + 0.5) * 0.0135 - 0.05 * (q.y - 0.03)), 0.0012, px) * step(q.y, 0.062) * step(0.004, q.y) * 0.9); }
		ink = max(ink, pen(seg(q, vec2(0.002, 0.016), vec2(0.093, 0.050)), 0.0013, px) * 0.9);
	}
	// chalk takes on the high places only; and what was wiped is still there, a little
	float grain = 0.45 + 0.75 * vn(p * vec2(330.0, 310.0)) * (0.5 + 0.5 * vn(p * 90.0));
	grain = mix(grain, 0.72, smoothstep(0.0015, 0.0060, px));
	float wiped = smoothstep(0.60, 0.74, vn(p * vec2(1.15, 1.9) + 5.0) * 0.7 + vn(p * vec2(3.7, 5.0)) * 0.3);
	ink *= grain * mix(1.0, 0.16, wiped);
	float haze = 0.030 + 0.075 * vn(p * vec2(1.6, 3.3) + 2.0) * vn(p * vec2(9.0, 4.0)) + 0.115 * wiped * (0.35 + 0.65 * vn(vec2(p.x * 7.0 + p.y * 16.0, p.y * 3.0 - p.x * 1.4)));
	// the degrees, in paint
	float az = p.x / degree + first;
	float i = floor(az + 0.5);
	float off = abs(az - i) * degree;
	float up = high - p.y;
	bool five = mod(i, 5.0) < 0.5;
	bool big = mod(i, 15.0) < 0.5;
	float l = big ? 0.085 : five ? 0.052 : 0.027;
	float paint = pen(off, big ? 0.0030 : 0.0016, px) * step(up, l) * step(0.010, up);
	paint = max(paint, pen(abs(up - 0.010), 0.0014, px));
	if (big) { paint = max(paint, 1.0 - smoothstep(0.0085 - 0.5 * px, 0.0085 + 0.5 * px, length(vec2((az - i) * degree, up - 0.108)))); }
	paint *= 0.62 + 0.38 * smoothstep(0.25, 0.6, vn(p * vec2(14.0, 60.0)));
	// the slate: paint on plaster, thin where sleeves have gone along it
	float edge = smoothstep(0.0, 0.006, p.y - 0.004 * vn(vec2(p.x * 40.0, 1.0))) * smoothstep(0.0, 0.004, up);
	float thin = 0.30 * smoothstep(0.55, 0.85, vn(p * vec2(2.1, 6.0) + 40.0));
	vec3 slate = mix(vec3(0.021, 0.025, 0.028), vec3(0.060, 0.062, 0.060), thin) * (0.82 + 0.36 * vn(p * 55.0));
	vec3 col = mix(slate, vec3(0.60, 0.59, 0.55), clamp(max(ink * 0.95, haze * 0.55), 0.0, 1.0));
	col = mix(col, vec3(0.66, 0.63, 0.55), clamp(paint, 0.0, 1.0) * 0.9);
	ALBEDO = mix(vec3(0.33, 0.31, 0.27), col, edge);
	ROUGHNESS = 0.88;
	SPECULAR = 0.25;
}
