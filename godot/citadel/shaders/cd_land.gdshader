shader_type spatial;
render_mode cull_back;
// THE LAND ROUND THE CITADEL (standalone scene only; the open world has its own ground). A high dry valley: tussock steppe, cushion plants where water stays,
// grass in the bottoms, shingle by the lake; and on the steep the Vale's three stones in the order they lie: slate, over it red sandstone, white limestone on top,
// streaked by what has run down it. (Until 2026-12-26 the beds were drawn by a formula, and from the lake the whole hill was grained like a plank.)
// Round the town the hill is terraced and sown (2026-12-26, the owner: "Xanadu is meant to be extravagant and colorful"): quinoa in its five reds and yellows, rape, flax, saffron,
// buckwheat, barley, red earth lying fallow, every plot between two dry walls; and the public gardens are laid out in beds.
// COLOR.r: trodden ground, COLOR.g: ground built on, COLOR.b: sown, 1 - COLOR.a: a garden's beds.
uniform sampler2D grass_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D shingle_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D puna_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D puna_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D turf_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D lime_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D lime_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D red_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D red_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D slate_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D slate_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D yard_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D leaf_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;       // what grows on the banks: leaves, bushes from across the valley, petals
uniform sampler2D bush_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D petal_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D step_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D step_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float lake = -170.0;
uniform float far_land = 0.0;
// the town's gardens (cd_quarters.gd lays their stone and plants them by the same reckoning, `lot` there and `quarters` here):
uniform int gardens = 0;
uniform vec4 gard_a[8];      // the middle, half as long, half as deep
uniform vec4 gard_b[8];      // lots along, lots across, the basin, the first of its plantings
uniform vec4 gard_c[8];      // where the first lot begins, how large it is
uniform int beds = 0;
uniform vec4 beside[8];      // beside the canal: from z, to z, the middle of the walk, what is planted
uniform vec3 planting[8];
uniform vec3 strip = vec3(0.0, 0.0, -1.0);
varying vec3 wp;
varying vec3 wn;

float h3(ivec3 p) {
	uvec3 q = uvec3(p) * uvec3(1597334673u, 3812015801u, 2798796415u);
	uint n = (q.x ^ q.y ^ q.z) * 1597334673u;
	return float(n >> 8u) / 16777215.0;
}
float vn(vec3 p) {
	vec3 f = floor(p);
	vec3 t = p - f;
	t = t * t * t * (t * (t * 6.0 - 15.0) + 10.0);
	ivec3 i = ivec3(f);
	return mix(mix(mix(h3(i), h3(i + ivec3(1, 0, 0)), t.x), mix(h3(i + ivec3(0, 1, 0)), h3(i + ivec3(1, 1, 0)), t.x), t.y),
		mix(mix(h3(i + ivec3(0, 0, 1)), h3(i + ivec3(1, 0, 1)), t.x), mix(h3(i + ivec3(0, 1, 1)), h3(i + ivec3(1, 1, 1)), t.x), t.y), t.z);
}

// the same with its slope: (the slope, the value)
vec4 vd(vec3 p) {
	vec3 f = floor(p);
	vec3 t = p - f;
	vec3 u = t * t * t * (t * (t * 6.0 - 15.0) + 10.0);
	vec3 du = 30.0 * t * t * (t * (t - 2.0) + 1.0);
	ivec3 i = ivec3(f);
	float a = h3(i), b = h3(i + ivec3(1, 0, 0)), c = h3(i + ivec3(0, 1, 0)), d = h3(i + ivec3(1, 1, 0));
	float e = h3(i + ivec3(0, 0, 1)), g = h3(i + ivec3(1, 0, 1)), h = h3(i + ivec3(0, 1, 1)), k = h3(i + ivec3(1, 1, 1));
	float k1 = b - a, k2 = c - a, k3 = e - a, k4 = a - b - c + d, k5 = a - c - e + h, k6 = a - b - e + g, k7 = -a + b + c - d + e - g - h + k;
	return vec4(du * vec3(k1 + k4 * u.y + k6 * u.z + k7 * u.y * u.z, k2 + k5 * u.z + k4 * u.x + k7 * u.z * u.x, k3 + k6 * u.x + k5 * u.y + k7 * u.x * u.y),
		a + k1 * u.x + k2 * u.y + k3 * u.z + k4 * u.x * u.y + k5 * u.y * u.z + k6 * u.z * u.x + k7 * u.x * u.y * u.z);
}

// a picture of a cliff, upright on whichever side the ground turns to one, `m` metres high
vec3 upright(sampler2D t, vec3 p, float m, vec3 b) {
	vec3 q = p / m;
	return texture(t, vec2(q.z, -q.y)).rgb * b.x + texture(t, vec2(q.x, -q.y)).rgb * b.z + texture(t, q.xz).rgb * b.y;
}
vec3 bumps(sampler2D t, vec3 p, float m, vec3 b) {
	vec3 q = p / m;
	vec2 x = texture(t, vec2(q.z, -q.y)).xy * 2.0 - 1.0;
	vec2 z = texture(t, vec2(q.x, -q.y)).xy * 2.0 - 1.0;
	return vec3(0.0, x.y, x.x) * b.x + vec3(z.x, z.y, 0.0) * b.z;
}
float lum(vec3 c) { return dot(c, vec3(0.3, 0.55, 0.15)); }

const vec3 CROP[18] = {
	vec3(0.135, 0.265, 0.028), vec3(0.080, 0.230, 0.026), vec3(0.370, 0.018, 0.036), vec3(0.560, 0.145, 0.012), vec3(0.610, 0.330, 0.016), vec3(0.720, 0.510, 0.010),
	vec3(0.330, 0.014, 0.135), vec3(0.205, 0.070, 0.420), vec3(0.095, 0.180, 0.560), vec3(0.205, 0.300, 0.105), vec3(0.060, 0.165, 0.050), vec3(0.170, 0.255, 0.022),
	vec3(0.450, 0.290, 0.085), vec3(0.036, 0.098, 0.020), vec3(0.150, 0.250, 0.030), vec3(0.090, 0.200, 0.030), vec3(0.052, 0.140, 0.062), vec3(0.480, 0.330, 0.090) };
// (what a garden is planted with: three colours, and no more, to each)
const vec3 BED[12] = { vec3(0.430, 0.010, 0.020), vec3(0.680, 0.400, 0.010), vec3(0.600, 0.560, 0.500), vec3(0.400, 0.012, 0.170), vec3(0.560, 0.500, 0.500), vec3(0.190, 0.045, 0.420),
	vec3(0.560, 0.120, 0.006), vec3(0.045, 0.085, 0.460), vec3(0.660, 0.420, 0.012), vec3(0.500, 0.110, 0.180), vec3(0.560, 0.520, 0.460), vec3(0.330, 0.010, 0.050) };

float off_(float d) { return smoothstep(120.0, 470.0, d); }

// where one stands in a garden. (how far it is one, a walk, a bed, a hedge; in what colour the bed is)
void quarters(vec2 w, float fw, out float in_, out float walk, out float bed_, out float hedge, out vec3 hue) {
	const float GAP = 1.50;
	const float ROUND = 1.70;
	const float BED_ = 1.35;
	const float HEDGE = 0.42;
	in_ = 0.0;
	walk = 0.0;
	bed_ = 0.0;
	hedge = 0.0;
	hue = vec3(0.1);
	for (int j = 0; j < gardens; j++) {
		vec2 p = w - gard_a[j].xy;
		vec2 a = abs(p);
		vec2 o = a - gard_a[j].zw;
		float away = max(o.x, o.y);
		if (away > 7.0) continue;
		in_ = max(in_, 1.0 - smoothstep(4.0, 7.0, away));
		if (away > 0.0) continue;
		vec2 size = gard_c[j].zw;
		vec2 t = a - gard_c[j].xy;
		vec2 i = clamp(floor(t / (size + GAP)), vec2(0.0), gard_b[j].xy - 1.0);
		vec2 s = t - i * (size + GAP);
		float e = min(min(min(s.x, size.x - s.x), min(s.y, size.y - s.y)), length(p) - gard_b[j].z - ROUND);
		walk = 1.0 - smoothstep(-fw, fw, e);
		hedge = smoothstep(BED_ - fw, BED_ + fw, e) * (1.0 - smoothstep(BED_ + HEDGE - fw, BED_ + HEDGE + fw, e));
		bed_ = smoothstep(-fw, fw, e) * (1.0 - smoothstep(BED_ - fw, BED_ + fw, e));
		if (min(size.x, size.y) > 7.0) {      // (an eight-pointed star in the middle of the lawn)
			vec2 q = abs(s - size * 0.5);
			float st = min(max(q.x, q.y), (q.x + q.y) * 0.70711);
			bed_ = max(bed_, 1.0 - smoothstep(1.15 - fw, 1.15 + fw, st));
			bed_ = max(bed_, 1.0 - smoothstep(0.13 - fw, 0.13 + fw, abs(length(s - size * 0.5) - 2.75)));      // (and a wreath about it, and a quarter of a round bed in every corner: cd_quarters.gd WREATH CORNER)
			vec2 l = min(s, size - s) - (BED_ + HEDGE + 0.02);
			if (min(l.x, l.y) > 0.0 && (i.x + i.y > 0.5 || max(s.x - size.x * 0.5, s.y - size.y * 0.5) > 0.0)) bed_ = max(bed_, 1.0 - smoothstep(2.20 - fw, 2.20 + fw, length(l)));
		}
		hue = planting[int(mod(gard_b[j].w + i.x + i.y * 3.0, 8.0))];
	}
	if (abs(w.x) < strip.z && w.y < strip.x && w.y > strip.y) {
		in_ = 1.0;
		float x = abs(w.x);
		for (int j = 0; j < beds; j++) {
			if (w.y > beside[j].x || w.y < beside[j].y) continue;
			float a = beside[j].z + 0.95;
			float b = min(a + 3.0, 8.2);
			walk = 1.0 - smoothstep(a - fw, a + fw, x);
			hedge = smoothstep(b - fw, b + fw, x) * (1.0 - smoothstep(b + 0.44 - fw, b + 0.44 + fw, x));
			bed_ = smoothstep(a - fw, a + fw, x) * (1.0 - smoothstep(b - fw, b + fw, x));
			hue = planting[int(beside[j].w)];
		}
	}
}

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 n = normalize(wn);
	float d = length(CAMERA_POSITION_WORLD - wp);
	float near = 1.0 - smoothstep(40.0, 180.0, d);
	float m1 = vn(wp * 0.011);
	float m2 = vn(wp * 0.07 + 7.0);
	float m3 = vn(wp * 0.45 + 3.0);
	vec2 u = vec2(wp.x * 0.83 - wp.z * 0.56, wp.x * 0.56 + wp.z * 0.83);
	// how wet it is: the hollows, the flats, the lake's shore
	float damp = 0.60 * m1 + 0.40 * m2 - 1.1 * (1.0 - n.y) + 0.22 * smoothstep(lake + 70.0, lake + 8.0, wp.y);
	vec3 g = mix(texture(puna_a, wp.xz / 4.6).rgb, texture(puna_a, u / 17.0).rgb, 0.45) * vec3(0.92, 0.95, 1.02) * mix(0.72, 1.06, m1);
	g = mix(g, mix(texture(turf_a, u / 3.4).rgb, texture(turf_a, wp.xz / 13.0).rgb, 0.4) * vec3(1.10, 1.02, 0.86), smoothstep(0.36, 0.50, damp + (m3 - 0.5) * 0.10));
	vec3 me = mix(texture(grass_a, wp.xz / 1.65).rgb, texture(grass_a, wp.zx / 11.0).rgb, 0.45) * mix(vec3(0.66, 0.46, 0.72), vec3(1.05, 0.56, 0.95), m2);
	g = mix(g, me, smoothstep(0.52, 0.66, damp + (m3 - 0.5) * 0.08));
	vec3 nm = mix(texture(puna_n, wp.xz / 4.6).xyz, texture(grass_n, wp.xz / 1.65).xyz, smoothstep(0.52, 0.66, damp)) * 2.0 - 1.0;
	vec3 nn = normalize(n + vec3(nm.x, 0.0, -nm.y) * 0.6 * near);
	float ro = 0.95;
	// scrub, and from a mile off the woods: they are dark, and they tell one how large the hill is
	float bu = smoothstep(0.60, 0.70, vn(wp * vec3(0.30, 0.18, 0.30) + 11.0)) * smoothstep(0.40, 0.62, m1 * 0.5 + m2 * 0.5) * smoothstep(34.0, 110.0, d) * (1.0 - smoothstep(700.0, 1700.0, d));
	float wo = smoothstep(0.55, 0.66, vn(wp * vec3(0.042, 0.02, 0.042) + 20.0)) * smoothstep(0.38, 0.60, m1) * smoothstep(320.0, 900.0, d) * (1.0 - smoothstep(330.0, 460.0, wp.y));
	vec3 leaf = mix(vec3(0.030, 0.042, 0.022), vec3(0.062, 0.070, 0.030), m3);
	// high up: stones and grass, then snow
	float high = far_land * smoothstep(120.0, 520.0, wp.y + (m1 - 0.5) * 260.0);
	g = mix(g, texture(puna_a, wp.xz / 23.0).rgb * vec3(0.74, 0.86, 1.10), high * 0.8);
	// by the lake
	float sh = smoothstep(lake + 9.0, lake + 2.0, wp.y + (m2 - 0.5) * 6.0);
	g = mix(g, texture(shingle_a, wp.xz / 1.5).rgb * 0.75, sh);
	g = mix(g, leaf, max(bu * 0.86, wo * 0.80) * (1.0 - sh) * (1.0 - min(COLOR.g * 1.4, 1.0)) * (1.0 - COLOR.b));
	// where people live and walk: grit trodden hard, and wherever nobody treads the steppe comes back into it
	if (COLOR.g > 0.002) {
		vec3 tr = mix(texture(yard_a, wp.xz / 3.1).rgb, texture(yard_a, u / 8.7).rgb, 0.45) * vec3(1.50, 1.50, 1.95);
		vec3 st = mix(texture(step_a, u / 2.6).rgb, texture(step_a, wp.xz / 7.3).rgb, 0.35);
		float wild = smoothstep(0.44, 0.66, m2 * 0.55 + m3 * 0.45);
		float bi = clamp(COLOR.g * 1.15 + (m3 - 0.5) * 0.30, 0.0, 1.0);
		g = mix(g, mix(tr, st, wild) * mix(0.84, 1.10, m1), bi);
		vec3 sn = texture(step_n, u / 2.6).xyz * 2.0 - 1.0;
		vec2 off = vec2(0.83 * sn.x - 0.56 * sn.y, -0.56 * sn.x - 0.83 * sn.y);
		nn = normalize(mix(nn, normalize(n + vec3(off.x, 0.0, off.y) * mix(0.30, 0.80, wild) * near), bi));
	}
	g = mix(g, vec3(0.36, 0.27, 0.19) * (0.75 + 0.5 * m3), COLOR.r);
	float sown = smoothstep(0.30, 0.56, COLOR.b + (m3 - 0.5) * 0.22);
	float held = 0.0;      // (what is steep and planted: no rock shows through that)
	if (sown > 0.002) {
		// a plot: a stretch of the hill between two walls that follow it round
		float hh = 2.4;
		float lv = wp.y / hh + (m1 - 0.5) * 2.6 + (m2 - 0.5) * 0.55;
		float ln = floor(lv);
		float lf = lv - ln;
		vec2 q = vec2(wp.x + 0.35 * wp.z, wp.z - 0.35 * wp.x) / vec2(33.0, 23.0);
		vec2 qi = floor(q);
		float b1 = 9.0;
		float b2 = 9.0;
		ivec2 id = ivec2(0);
		for (int i = -1; i <= 1; i++) for (int j = -1; j <= 1; j++) {
			vec2 c = qi + vec2(float(i), float(j));
			ivec3 ci = ivec3(int(c.x), 7, int(c.y));
			vec2 o = c + 0.5 + 0.76 * (vec2(h3(ci), h3(ci + ivec3(0, 9, 0))) - 0.5) - q;
			float dd = dot(o, o);
			if (dd < b1) { b2 = b1; b1 = dd; id = ivec2(c); } else if (dd < b2) { b2 = dd; }
		}
		float side = sqrt(b2) - sqrt(b1);
		ivec3 plot = ivec3(id.x, int(floor(ln * 0.5)) + 300, id.y);
		float who = h3(plot);
		vec3 c = CROP[int(who * 17.99)] * 0.82;
		// rows, every plot's its own way; between the plants leaves and red earth; here and there it stands thin, and in one corner it ripens before the rest
		float ang = 6.2832 * h3(plot + 5);
		float r = dot(wp.xz, vec2(cos(ang), sin(ang))) + (m3 - 0.5) * 0.7;
		float rf = fwidth(r);
		float bd = r / 6.4;
		float bi = floor(bd);
		float bf = abs(fract(bd) - 0.5);
		float walk = smoothstep(0.462 - 0.08 * rf, 0.462 + 0.08 * rf, bf) * (1.0 - smoothstep(2.0, 5.0, rf));
		float turn_ = h3(ivec3(int(bi), plot.x + plot.z * 31, plot.y));
		float drill = 0.5 + 0.5 * cos(r * 4.4);
		float n1 = vn(wp * 0.85 + 60.0);
		float n2 = vn(wp * 0.19 + 90.0);
		float nap = lum(texture(grass_a, wp.xz / 2.3).rgb) * 3.4;
		vec3 low = mix(vec3(0.050, 0.108, 0.022), vec3(0.130, 0.086, 0.038), smoothstep(0.35, 0.65, n2 + (who - 0.5) * 0.4));
		float stand = smoothstep(0.20, 0.62, mix(0.60, drill, 1.0 - smoothstep(0.25, 0.9, rf)) * 0.55 + n1 * 0.30 + n2 * 0.35 + (nap - 1.0) * 0.10 * near);
		stand *= mix(1.0, 0.78, off_(d));
		c = mix(low, c * mix(0.66, 1.24, n2) * mix(0.74, 1.16, turn_), (0.18 + 0.74 * stand) * (1.0 - 0.82 * (1.0 - smoothstep(30.0, 120.0, d))));      // (near by one sees the earth between the plants: cd_z_land.gd _fields)
		c = mix(c, vec3(0.270, 0.170, 0.082) * mix(0.7, 1.2, m3), step(0.86, turn_) * 0.9);      // (one bed in seven is cut)
		c = mix(c, vec3(0.215, 0.110, 0.062), walk * 0.85);
		c *= mix(1.0, clamp(nap, 0.35, 1.6), 0.7 * near) * mix(0.80, 1.14, m2);
		vec3 hedge = mix(vec3(0.030, 0.060, 0.018), mix(texture(grass_a, wp.xz / 1.65).rgb, texture(grass_a, wp.zx / 7.0).rgb, 0.35) * vec3(0.62, 0.50, 0.94) * mix(0.70, 1.15, m2), near);      // (near by: turf, and bushes stand on it)
		c = mix(c, hedge, 1.0 - smoothstep(0.02, 0.055, side + (m3 - 0.5) * 0.03));      // (a hedge, or a ditch with something growing in it)
		float s = sqrt(max(0.0, 1.0 - n.y * n.y)) / max(n.y, 0.2);
		// too steep to sow: banks held by dry walls, and what hangs down over them
		float bank = smoothstep(0.36, 0.58, s + (m2 - 0.5) * 0.14);
		held = bank * sown;
		if (bank > 0.002) {
			vec3 an = abs(n);
			an = an * an * an;
			an /= an.x + an.y + an.z;
			vec3 hq = vec3(wp.x, wp.y * 0.42, wp.z);
			float t1 = vn(hq * 0.62 + 5.0);
			float t2 = vn(hq * 1.90 + 15.0);
			float t3 = vn(hq * 0.105 + 33.0);
			vec3 stony = mix(upright(red_a, wp, 7.0, an) * vec3(0.62, 0.86, 1.05), upright(lime_a, wp, 9.0, an) * vec3(0.80, 0.70, 0.58), smoothstep(0.4, 0.6, t3));
			// (hanging gardens: bushes over all of it, from olive to a green that is nearly blue, and the flowers in falls down through them. The bushes, the leaves and the petals are
			// photographs, each for the distance at which one can tell them; the colours are what grows here)
			float t4 = vn(hq * 0.31 + 52.0);
			float by = 1.0 - smoothstep(16.0, 62.0, d);
			float bushy = lum(upright(bush_a, wp + vec3(3.0, (m1 - 0.5) * 9.0, 7.0), 8.0, an)) / 0.0966;
			float leafy = lum(upright(leaf_a, wp, 1.7, an)) / 0.1266;
			vec3 gr = mix(mix(vec3(0.026, 0.072, 0.020), vec3(0.030, 0.098, 0.050), smoothstep(0.40, 0.62, t4)), mix(vec3(0.088, 0.160, 0.022), vec3(0.160, 0.205, 0.040), smoothstep(0.42, 0.60, t3)), t2);
			gr *= mix(0.80, clamp(bushy, 0.22, 2.4), 0.80) * mix(1.0, clamp(leafy, 0.25, 2.0), by) * mix(0.84, 1.14, t1);
			float kind = t3 + (t2 - 0.5) * 0.16 + (t1 - 0.5) * 0.14 + (vn(hq * 6.1 + 3.0) - 0.5) * 0.10;      // (where two kinds meet they grow into one another)
			vec3 fl = kind < 0.40 ? vec3(0.430, 0.012, 0.150) : kind < 0.52 ? vec3(0.560, 0.270, 0.012) : kind < 0.62 ? vec3(0.560, 0.500, 0.440) : vec3(0.200, 0.055, 0.420);
			vec3 h = mix(stony, gr, smoothstep(0.20, 0.32, t1 * 0.7 + t2 * 0.3 + (bushy - 1.0) * 0.05));
			vec3 fall = vec3(wp.x, wp.y * 0.16, wp.z);
			// (one bush seeds the next: from across the valley they are swathes of one colour, ten and twenty metres of it, and not flecks)
			float drift = vn(fall * 0.15 + 71.0) * 0.42 + vn(fall * 0.55 + 12.0) * 0.26 + vn(fall * 1.9 + 40.0) * 0.16 + vn(hq * 0.05 + 23.0) * 0.16;
			float bloom = lum(upright(petal_a, wp, 0.80, an)) / 0.3331;
			drift += (clamp(bushy, 0.2, 2.0) - 1.0) * 0.060 + by * (clamp(leafy, 0.2, 2.0) - 1.0) * 0.050;
			h = mix(h, fl * mix(0.72, 1.12, t2) * mix(1.0, clamp(bushy, 0.45, 1.5), 0.55) * mix(1.0, clamp(bloom, 0.35, 1.45), by), smoothstep(0.558, 0.622, drift) * mix(0.94, 0.30, by));      // (near by the bushes themselves are in flower: cd_z_land.gd `_banks`)
			c = mix(c, h, bank);
		}
		float wall = (1.0 - smoothstep(0.26, 0.32, lf)) * smoothstep(0.10, 0.20, s) * (1.0 - bank * 0.96);
		float w2 = fwidth(lv);
		wall = mix(wall, 0.29 * smoothstep(0.10, 0.20, s), smoothstep(0.25, 0.9, w2));
		vec3 st = upright(red_a, wp * 3.1, 11.0, abs(n)) * vec3(0.70, 0.80, 0.84);
		c = mix(c, mix(st, vec3(0.200, 0.120, 0.085), off_(d)), wall);
		c *= mix(1.0, 0.66, (1.0 - smoothstep(0.0, 0.10, abs(lf - 0.33))) * smoothstep(0.10, 0.20, s) * (1.0 - smoothstep(0.3, 0.8, w2)));
		g = mix(g, c, sown);
		vec3 lay = normalize(mix(vec3(0.0, 1.0, 0.0), normalize(vec3(n.x, 0.12, n.z) + vec3(1e-5)), wall));
		nn = normalize(mix(nn, lay, sown * 0.75 * smoothstep(0.08, 0.18, s) * (1.0 - bank * 0.8)));
		nn = normalize(nn + vec3(m3 - 0.5, 0.0, n1 - 0.5) * 0.5 * sown);
	}
	float bed = smoothstep(0.35, 0.65, 1.0 - COLOR.a);
	if (bed > 0.002) {      // a garden of four quarters, twenty-four metres each way: a channel down either walk, a basin where they cross, borders in flower along them, grass within
		vec2 a = abs(fract(wp.xz / 24.0) - 0.5) * 24.0;
		float x = min(a.x, a.y);
		float e = 12.0 - max(a.x, a.y);
		float fw = max(fwidth(wp.x), fwidth(wp.z)) * 0.7;
		int set = int(h3(ivec3(int(floor(wp.x / 118.0)), 3, int(floor(wp.z / 92.0)))) * 3.99) * 3;
		float petal = smoothstep(0.30, 0.54, mix(0.52, vn(vec3(wp.x * 5.0, 1.0, wp.z * 5.0)) * 0.7 + m3 * 0.3, 1.0 - smoothstep(50.0, 200.0, d)));
		vec3 leafy = vec3(0.036, 0.080, 0.018);
		vec3 lawn = mix(texture(grass_a, wp.xz / 1.65).rgb, texture(grass_a, wp.zx / 7.0).rgb, 0.4) * vec3(0.76, 0.60, 1.20) * mix(0.80, 1.10, m2);
		vec3 stone_ = texture(yard_a, wp.xz / 2.3).rgb * vec3(1.45, 1.05, 0.98);
		float grown = smoothstep(45.0, 165.0, d);
		vec3 soil = mix(vec3(0.060, 0.040, 0.024), vec3(0.030, 0.066, 0.018), smoothstep(0.35, 0.60, vn(wp * 2.7 + 5.0))) * mix(0.75, 1.2, m3);
		vec3 b0 = mix(soil, mix(leafy, BED[set], petal * 0.86), grown);
		vec3 b12 = mix(soil, mix(leafy, fract(a.x / 6.0) > 0.5 ? BED[set + 1] : BED[set + 2], petal * 0.86), grown);
		vec3 c = lawn;
		c = mix(leafy * 0.7, c, smoothstep(3.95 - fw, 3.95 + fw, x));
		c = mix(b0, c, smoothstep(3.55 - fw, 3.55 + fw, x));
		c = mix(leafy * 0.7, c, smoothstep(2.90 - fw, 2.90 + fw, e));
		c = mix(b12, c, smoothstep(2.50 - fw, 2.50 + fw, e));
		c = mix(stone_, c, smoothstep(1.90 - fw, 1.90 + fw, x) * smoothstep(0.95 - fw, 0.95 + fw, e));
		float pool = length(a);
		c = mix(stone_, c, smoothstep(5.0 - fw, 5.0 + fw, pool));
		c = mix(vec3(0.46, 0.40, 0.31), c, smoothstep(0.62 - fw, 0.62 + fw, x) * smoothstep(3.3 - fw, 3.3 + fw, pool));
		float water = 1.0 - smoothstep(0.36 - fw, 0.36 + fw, x) * smoothstep(2.9 - fw, 2.9 + fw, pool);
		c = mix(c, vec3(0.010, 0.085, 0.095), water);
		float ours = step(abs(wp.x), 175.0) * step(-430.0, wp.z) * step(wp.z, -96.0);      // (within a few streets of the road the gardens are really there, below: of these there is only the lawn)
		c = mix(c, lawn, ours);
		water *= 1.0 - ours;
		ro = mix(ro, 0.12, water * bed);
		g = mix(g, c * mix(0.88, 1.08, m2), bed);
	}
	if (gardens > 0) {      // the gardens by the lake and on the shelf under the wall
		float in_, walk, bed_, hedge;
		vec3 hue;
		float fw = max(fwidth(wp.x), fwidth(wp.z)) * 0.7;
		quarters(wp.xz, fw, in_, walk, bed_, hedge, hue);
		vec3 lawn = mix(texture(grass_a, wp.xz / 1.65).rgb, texture(grass_a, wp.zx / 7.0).rgb, 0.4) * vec3(0.76, 0.60, 1.20) * mix(0.80, 1.10, m2);
		lawn *= mix(1.0, 0.90 + 0.20 * step(0.5, fract(wp.z / 2.2)), 0.8 * (1.0 - smoothstep(30.0, 90.0, d)));      // (it is cut in stripes)
		vec3 gravel = texture(shingle_a, wp.xz / 1.7).rgb * vec3(1.32, 1.12, 0.86) * mix(0.86, 1.08, m3);
		float bloom = lum(texture(petal_a, wp.xz / 0.9).rgb) / 0.3331;
		float grown = smoothstep(45.0, 170.0, d);      // (as far as one can tell a bush from paint, bushes stand there: here is what lies under them)
		vec3 soil = mix(vec3(0.060, 0.040, 0.024), vec3(0.030, 0.066, 0.018), smoothstep(0.35, 0.60, vn(wp * 2.7 + 5.0))) * mix(0.75, 1.2, m3);
		vec3 c = mix(lawn, gravel, walk);
		c = mix(c, mix(soil, mix(vec3(0.036, 0.080, 0.018), hue * mix(1.0, clamp(bloom, 0.4, 1.5), 0.6), 0.30 + 0.58 * grown), grown), bed_);
		c = mix(c, vec3(0.034, 0.078, 0.020), hedge);
		in_ *= 1.0 - smoothstep(0.55, 0.75, 1.0 - n.y);
		g = mix(g, c, in_);
		bed = max(bed, in_);
		ro = mix(ro, 0.92, in_ * walk);
	}
	// from a mile off no picture serves any more (a hundred of them side by side are a grain in the hill): crags, and the light on them
	float off = off_(d) * (1.0 - 0.85 * sown) * (1.0 - bed);
	vec3 crag = vec3(0.0);
	float gully = 1.0;
	if (off > 0.0) {      // (creases: the noise folded at its middle; each finer than the last, and gone before it is finer than the picture)
		vec3 q = wp + vec3(37.0, 0.0, 11.0) * (m1 - 0.5);
		vec4 a = vd(q * vec3(0.0095, 0.0050, 0.0095) + 5.0);
		vec4 b = vd(vec3(q.x * 0.0258 + q.z * 0.0082, q.y * 0.0120, q.z * 0.0258 - q.x * 0.0082) + 31.0);
		vec4 e = vd(vec3(q.x * 0.0520 - q.z * 0.0440, q.y * 0.0310, q.z * 0.0520 + q.x * 0.0440) + 77.0);
		float fe = 1.0 - smoothstep(1500.0, 4200.0, d);
		vec3 h = abs(vec3(a.w, b.w, e.w) * 2.0 - 1.0);
		crag = a.xyz * sign(a.w - 0.5) + b.xyz * sign(b.w - 0.5) * 0.60 + e.xyz * sign(e.w - 0.5) * 0.34 * fe;
		gully = smoothstep(0.0, 0.42, h.x) * 0.40 + smoothstep(0.0, 0.40, h.y) * 0.36 + mix(0.6, smoothstep(0.0, 0.45, h.z), fe) * 0.24;
		nn = normalize(mix(nn, normalize(n - vec3(crag.x, crag.y * 0.35, crag.z) * mix(0.10, 0.80, smoothstep(0.96, 0.72, n.y))), off));
		g *= mix(1.0, mix(0.72, 1.08, gully), off);
	}
	// the stone
	float rw = (1.0 - 0.55 * sown) * (1.0 - held) * smoothstep(0.80, 0.63, n.y + (m2 - 0.5) * 0.30 + (m3 - 0.5) * 0.12 + 0.24 * min(COLOR.g * 1.6, 1.0) - 0.05 * far_land);      // (a bank between two rows of houses is earth)
	if (near > 0.0 && rw > 0.0 && rw < 1.0) {      // (close to, turf does not melt into earth: it is torn, and stands over it with a ragged edge)
		float tooth = (vn(wp * 5.3) - 0.5) * 0.62 + (vn(wp * 17.0 + 9.0) - 0.5) * 0.46 + (vn(wp * 47.0 + 3.0) - 0.5) * 0.30;
		rw = mix(rw, smoothstep(0.43, 0.57, rw + tooth), near);
	}
	if (rw > 0.001) {
		vec3 b = abs(n);
		b = b * b * b * b;
		b /= b.x + b.y + b.z;
		float s = wp.y + (m1 - 0.5) * 16.0 + wp.x * 0.018 + (m2 - 0.5) * 4.0 + (m3 - 0.5) * 1.2;
		float wl = smoothstep(-31.0, -26.5, s);
		float ws = 1.0 - smoothstep(-106.0, -99.0, s);
		float wr = max(0.0, 1.0 - wl - ws);
		vec3 c = vec3(0.0);
		vec3 o = vec3(0.0);
		if (wl > 0.0) {
			vec3 a = upright(lime_a, wp, 17.0, b);
			c += wl * mix(vec3(lum(a)), a, 1.05) * vec3(0.93, 0.90, 0.88);
			o += wl * bumps(lime_n, wp, 17.0, b);
		}
		if (wr > 0.0) {
			// (two sizes of it at once, and both out of the level: one picture above the other gave the hill as many white seams as bacon has)
			vec3 p1 = wp + vec3(0.0, (m1 - 0.5) * 9.0 + (vn(wp * 0.027 + 50.0) - 0.5) * 8.0, 0.0);
			vec3 a = mix(upright(red_a, p1, 11.0, b), upright(red_a, p1 + vec3(13.0, 5.0, 29.0), 31.0, b), 0.55);
			c += wr * mix(vec3(lum(a)), a, 0.60) * vec3(0.88, 0.74, 0.76);
			o += wr * bumps(red_n, p1, 11.0, b) * 0.7;
		}
		if (ws > 0.0) {
			vec3 a = upright(slate_a, wp + vec3(0.0, (m1 - 0.5) * 9.0, 0.0), 9.0, b);
			c += ws * mix(vec3(lum(a)), a, 0.8) * vec3(0.60, 0.58, 0.70);
			o += ws * bumps(slate_n, wp + vec3(0.0, (m1 - 0.5) * 9.0, 0.0), 9.0, b);
		}
		c *= mix(1.0, 0.45 + 2.0 * lum(upright(lime_a, wp + 40.0, 3.7, b)), 0.55 * near);      // close to, the same again and smaller
		if (off > 0.0) {      // (the three stones' own colours, and the gullies dark)
			vec3 far = wl * vec3(0.275, 0.225, 0.165) + wr * vec3(0.205, 0.088, 0.066) + ws * vec3(0.092, 0.080, 0.105);
			// (and in the mountains what the ores have done to them: red and ochre, lilac, a green that is copper)
			float ore = vn(vec3(wp.x * 0.0013 + wp.y * 0.0021, 3.0, wp.z * 0.0013 - wp.y * 0.0017)) + (m1 - 0.5) * 0.14;
			vec3 vein = mix(mix(vec3(0.310, 0.100, 0.060), vec3(0.330, 0.200, 0.075), smoothstep(0.24, 0.42, ore)), mix(vec3(0.200, 0.140, 0.190), vec3(0.120, 0.190, 0.140), smoothstep(0.62, 0.80, ore)), smoothstep(0.46, 0.62, ore));
			far = mix(far, vein, 0.62 * far_land);
			c = mix(c, far * mix(0.42, 1.24, gully) * mix(0.84, 1.14, m2), off);
		}
		c = mix(c, vec3(lum(c)) * vec3(1.02, 0.94, 0.84), 0.22 * max(far_land, smoothstep(40.0, 190.0, wp.y)));
		float ledge = smoothstep(0.52, 0.72, n.y + (m3 - 0.5) * 0.30);
		c = mix(c, leaf * 1.6, ledge * smoothstep(0.50, 0.66, m2) * 0.75);
		g = mix(g, c, rw);
		nn = normalize(mix(nn, normalize(n + o * 1.1 * (1.0 - smoothstep(140.0, 700.0, d))), rw));
		ro = mix(ro, 0.84, rw);
	}
	float snow = far_land * smoothstep(620.0, 980.0, wp.y + (m1 - 0.5) * 420.0) * smoothstep(0.50, 0.72, n.y);
	g = mix(g, vec3(0.78, 0.82, 0.88), snow);
	float wet = smoothstep(lake + 1.6, lake + 0.2, wp.y);
	ALBEDO = g * mix(1.0, 0.45, wet);
	ROUGHNESS = mix(ro, 0.35, wet);
	SPECULAR = 0.22;
	NORMAL = normalize((VIEW_MATRIX * vec4(nn, 0.0)).xyz);
}
