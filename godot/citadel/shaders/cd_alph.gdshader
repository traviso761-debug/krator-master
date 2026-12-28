shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE RIVER, FROM WHERE IT RISES TO WHERE NOBODY SEES IT: the Long Passage is painted for all of its hundred and twenty metres, both walls and the vault, and whoever walks it from the
// garden to the Chasm walks along the Alph. It begins under pale hills in the morning; it goes by gardens, and by the town; the woods are in evening light; at the cedars it is dusk; then
// it goes into the rock, and at the end is a sea without a sun, and one can see hardly more of it than its silver.
// Here is the ground that the painters laid: sky, hills, meadow, water, rock (what stands on it, trees, beasts, people, houses, is laid over it: cd_alph.gd). The sky is azurite, and gold
// leaf has been torn small and blown on to it: over the hills there is so much that it is a sky of gold, up in the vault only a fleck here and there, and further along there comes a place
// from which one takes the flecks for stars. The hills are laid in bands, as an agate has them, with a line of ink to each; the river is silver leaf, by day under a glaze of blue.
// mode 0: the walls (x along the passage, y up). mode 1: the vault. Metres, the zone's own axes; worked out, not looked up, so that a line is a line from a hand's breadth away.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.6;
uniform vec3 wash[8];                          // the sky over the hills, from the garden end to the other
uniform vec3 pay[8];                           // and in its height
uniform vec3 hours[8];                         // the meadow
uniform float from = -61.0;
uniform float upto = 61.0;
uniform int mode = 0;
uniform float springs = 4.2;                   // where the vault begins
uniform float mid = 0.1;
uniform vec3 gold = vec3(0.60, 0.37, 0.115);
uniform vec3 silver = vec3(0.62, 0.64, 0.64);
uniform vec3 lime = vec3(0.47, 0.40, 0.31);
uniform vec2 rub = vec2(1.42, 1.64);           // where sleeves go along it
varying vec3 at;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float h0(float p) { p = fract(p * 0.1031); p *= p + 33.33; p *= p + p; return fract(p); }
float n1(float x) {
	x += 700.0;
	float i = floor(x);
	float f = x - i;
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(h0(i), h0(i + 1.0), f);
}
float n2(vec2 p) {
	p += 300.0;
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y);
}
float fb(vec2 p) { return 0.52 * n2(p) + 0.28 * n2(p * 2.03 + 17.0) + 0.20 * n2(p * 4.1 + 41.0); }
float ln_(float d, float w, float px) { return clamp((w * 0.5 - abs(d)) / px + 0.5, 0.0, min(1.0, w / px)); }

vec3 sky(float t, float up) {
	float q = clamp(t * 7.0, 0.0, 6.999);
	int i = int(floor(q));
	float f = q - float(i);
	return mix(mix(wash[i], wash[i + 1], f), mix(pay[i], pay[i + 1], f), smoothstep(-0.05, 1.0, up));
}

// how much of a place has leaf on it: torn pieces about `cell` metres wide, `cov` of them there (x); and the seams between them (y)
vec2 leafing(vec2 p, float cell, float cov, float px) {
	vec2 g = p / cell;
	vec2 i = floor(g);
	vec2 f = g - i;
	float a = 9.0;
	float b = 9.0;
	vec2 who = vec2(0.0);
	for (int v = -1; v < 2; v++) {
		for (int u = -1; u < 2; u++) {
			vec2 o = vec2(float(u), float(v));
			vec2 r = o + 0.5 + 0.86 * (vec2(h1(i + o), h1(i + o + 57.0)) - 0.5) - f;
			float d = dot(r, r);
			if (d < a) { b = a; a = d; who = i + o; } else if (d < b) { b = d; }
		}
	}
	float seam = (sqrt(b) - sqrt(a)) * cell;
	float on = step(h1(who + 91.0), cov);
	float small = smoothstep(0.30, 0.90, px / cell);
	return vec2(mix(on * clamp(seam / px * 0.5 + 0.35, 0.0, 1.0), cov, small), (1.0 - small) * clamp((0.0016 - seam) / px + 0.5, 0.0, 1.0));
}

vec3 earth(float w) {      // the colours of rock, in a ring: lapis, turquoise, malachite, ochre, coral, rose, violet
	float q = fract(w) * 7.0;
	int i = int(floor(q));
	vec3 c[8] = { vec3(0.030, 0.090, 0.330), vec3(0.030, 0.230, 0.300), vec3(0.040, 0.190, 0.110), vec3(0.420, 0.230, 0.070), vec3(0.500, 0.150, 0.080), vec3(0.420, 0.110, 0.170), vec3(0.150, 0.060, 0.260), vec3(0.030, 0.090, 0.330) };
	return mix(c[i], c[i + 1], smoothstep(0.25, 0.75, q - float(i)));
}

// the crest of the k-th row of hills: rock that has grown like coral, in lobes
float crest(float x, float k, float s) {
	float a = 3.30 - 0.30 * k - (0.86 - 0.22 * k) * smoothstep(47.0, 53.0, x);      // (at the end the land lies low, and one sees who stands on it)
	float big = (n1(x * (0.17 + 0.05 * k) + 31.0 * k + s) - 0.5) * (0.95 - 0.13 * k);
	float w = x * (1.25 + 0.42 * k) + 3.2 * n1(x * 0.55 + 9.0 * k + s);
	return a + big + (0.23 - 0.025 * k) * pow(abs(sin(w)), 0.60) + 0.085 * pow(abs(sin(w * 2.7 + 1.0)), 0.66) + 0.030 * pow(abs(sin(w * 6.1 + 2.0)), 0.7);
}

float river(float x, float s) { return 1.90 + 0.22 * sin(x * 0.27 + s) + 0.12 * sin(x * 0.71 + s * 2.3) + 0.05 * sin(x * 1.63 + 1.0); }      // (cd_alph.gd has the same)

void vertex() { at = VERTEX; }

void fragment() {
	float x = at.x;
	float y = at.y;
	float t = clamp((x - from) / (upto - from), 0.0, 1.0);
	float bank = at.z < mid ? 1.0 : 5.0;       // (either wall is one bank)
	// (the vault goes on from the wall it stands on: how far up along its curve, about; there the leaf and the stars are not drawn out)
	float arc = springs + (y - springs) + 0.52 * max(0.0, 2.4 - abs(at.z - mid));
	vec2 w = vec2(x, mode == 0 ? y : arc);
	float px = max(length(dFdx(w)), length(dFdy(w))) + 1e-6;
	float fine = smoothstep(0.016, 0.005, px);
	vec2 q = vec2(x + bank * 13.0, w.y);
	float lap = clamp(dot(texture(alb, q / 2.3).rgb, vec3(0.2126, 0.7152, 0.0722)) / mean_l, 0.4, 1.5);
	float brush = 0.55 * n2(q * vec2(5.0, 34.0)) + 0.45 * n2(q * vec2(13.0, 90.0) + 7.0);
	float day = 1.0 - smoothstep(0.40, 0.92, t);
	vec3 c;
	float metal = 0.0;
	float rough = 0.78;
	if (mode == 0) {
		float up = (y - 2.7) / 3.6;
		c = sky(t, up);
		c *= mix(0.90, 1.10, n2(q * vec2(0.8, 5.0)));
		float hb = y + 0.45 * (n2(vec2(q.x * 0.55, y * 1.2)) - 0.5);
		float blown = mix(1.10, 0.05, 1.0 - pow(1.0 - smoothstep(3.0, 6.4, hb), 2.2)) * (1.0 - smoothstep(0.30, 0.54, t));
		vec2 lf = max(leafing(q, 0.062, blown, px), leafing(q + 31.0, 0.024, blown * 0.42, px) * vec2(1.0, 0.0));
		c = mix(c, gold * mix(0.78, 1.10, n2(q * 9.0)) * (1.0 - 0.45 * lf.y), lf.x);
		metal = lf.x * 0.90;
		vec3 night = mix(vec3(1.0), vec3(0.34, 0.20, 0.36), smoothstep(0.36, 0.66, t));
		night = mix(night, vec3(0.030, 0.018, 0.040), smoothstep(0.60, 0.90, t));
		// hills, the farthest first
		for (float k = 0.0; k < 3.5; k += 1.0) {
			float s = bank * 7.0;
			float h = crest(x, k, s);
			float slope = (crest(x + 0.02, k, s) - h) / 0.02;
			float d = (h - y) / sqrt(1.0 + slope * slope);      // metres under its edge
			float in_ = clamp(d / px + 0.5, 0.0, 1.0);
			float who = x * 0.030 + 0.55 * n1(x * 0.11 + k * 23.0 + bank * 5.0) + k * 0.29 + bank * 0.13;
			vec3 hue = earth(who);
						// (laid in bands, one inside the other, each paler than the one before it: so the painters of the south do rock)
			float dd = d + 0.030 * (n2(vec2(x * 3.6, y * 5.0) + k * 9.0) - 0.5);
			float bw = (0.050 + 0.030 * k) * (0.8 + 0.5 * n1(x * 0.6 + k * 3.0));
			float st = floor(dd / bw);
			float fr = dd / bw - st;
			vec3 hc = mix(hue, mix(earth(who + 0.016 * st + 0.07 * h0(st + 3.0 * k)), vec3(0.62, 0.44, 0.30), 0.26), smoothstep(-0.6, 7.5, st + 0.45 * fr)) * (0.84 + 0.32 * h0(st + 13.0 * k + 5.0)) * mix(0.82, 1.14, brush);
			hc = mix(hc, hue * 0.40, ln_((fr - 0.02) * bw, 0.0046, px) * 0.72 * step(0.5, st) * smoothstep(9.0, 4.0, st));
			// the lobes' own shadows, brushed down from between them
			float w2 = x * (1.25 + 0.42 * k) + 3.2 * n1(x * 0.55 + 9.0 * k + s);
			float cleft = pow(1.0 - abs(sin(w2)), 5.0);
			hc *= mix(1.0, 0.58, cleft * smoothstep(0.55, 0.02, d));
			vec3 ink = hue * 0.22;
			float l = ln_(d - 0.002, 0.0055, px);
			l = max(l, 0.55 * ln_(d - 0.016 - 0.008 * n1(x * 6.0), 0.0028, px));
			hc = mix(hc, ink, l * step(0.0, d + px));
			c = mix(c, hc * night, in_);
			metal *= 1.0 - in_;
		}
		// the meadow, and in it tufts and flowers, set as one sets a table
		float edge = 2.58 + 0.10 * (n1(x * 0.5 + bank) - 0.5) + 0.03 * sin(x * 2.2);
		float mq = clamp(t * 7.0, 0.0, 6.999);
		int mi = int(floor(mq));
		vec3 grass = mix(hours[mi], hours[mi + 1], mq - float(mi));
		vec3 g = grass * mix(0.80, 1.16, n2(q * vec2(1.1, 3.0) + 20.0)) * mix(0.90, 1.10, brush);
		g = mix(g, g * 0.70, smoothstep(edge - 0.35, edge, y) * 0.6);
		if (px < 0.02) {
			vec2 cell = vec2(0.205, 0.155);
			vec2 u = vec2(x, y) / cell;
			u.x += 0.5 * mod(floor(u.y), 2.0);
			vec2 id = floor(u) + bank * 400.0;
			vec2 f = (u - floor(u) - 0.5 + (vec2(h1(id), h1(id + 9.0)) - 0.5) * 0.34) * cell;
			float kind = h1(id + 31.0);
			float leaves = 0.0;
			for (float b = -2.0; b < 2.5; b += 1.0) {
				float a = b * 0.42 + (kind - 0.5) * 0.3;
				vec2 dir = vec2(sin(a), cos(a));
				float along = dot(f + vec2(0.0, 0.048), dir);
				float across = abs(dot(f + vec2(0.0, 0.048), vec2(dir.y, -dir.x)) - along * along * b * 1.1);
				float wide = 0.0064 * (1.0 - smoothstep(0.014, 0.060, along)) * step(0.0, along);
				leaves = max(leaves, clamp((wide - across) / px + 0.5, 0.0, 1.0) * step(0.0005, wide));
			}
			float has = step(0.16, h1(id + 71.0)) * fine * (1.0 - smoothstep(0.56, 0.72, t));
			g = mix(g, mix(grass * vec3(1.9, 2.6, 1.7) + vec3(0.02, 0.05, 0.01), grass * vec3(0.34, 0.52, 0.40), smoothstep(0.30, 0.42, t)), leaves * has * 0.85);
			vec2 fc = f - vec2((kind - 0.5) * 0.018, 0.022);
			float r = length(fc);
			float an = atan(fc.y, fc.x);
			float petals = clamp((0.0165 * (0.72 + 0.28 * cos(an * 5.0 + kind * 9.0)) - r) / px + 0.5, 0.0, 1.0);
			vec3 bloom = kind < 0.28 ? vec3(0.62, 0.060, 0.050) : (kind < 0.48 ? vec3(0.080, 0.120, 0.520) : (kind < 0.68 ? vec3(0.80, 0.74, 0.62) : (kind < 0.84 ? vec3(0.72, 0.30, 0.38) : vec3(0.74, 0.44, 0.060))));
			g = mix(g, bloom, petals * has);
			g = mix(g, gold, clamp((0.0042 - r) / px + 0.5, 0.0, 1.0) * has);
		}
		float land = clamp((edge - y) / px * 0.8 + 0.5, 0.0, 1.0);
		vec3 shore = grass * 0.24;
		g = mix(g, shore, ln_(edge - y - 0.003, 0.005, px));
		c = mix(c, g, land);
		metal *= 1.0 - land;
		// what is under the earth: rock in bands, as an agate has them
		float cave = smoothstep(0.690, 0.725, t + 0.020 * (n2(vec2(x * 1.3, y * 2.6) + bank) - 0.5)) * (1.0 - smoothstep(0.868, 0.900, t + 0.014 * (n2(vec2(x, y * 2.0) + 60.0) - 0.5)));
		float yr = river(x, bank * 1.9);
		float vein = 0.0;
		if (cave > 0.001) {
			float f = fb(vec2(x * 0.42, y * 1.05) + bank * 31.0) * 11.0 + 0.7 * n2(vec2(x * 3.0, y * 5.0));
			f += 2.2 * exp(-pow((y - yr - 0.55) / 0.62, 2.0));
			float df = length(vec2(dFdx(f), dFdy(f))) + 1e-5;
			float b = floor(f);
			float e = min(fract(f), 1.0 - fract(f));
			float who = h0(b * 7.0 + 3.0);
			vec3 r0 = who < 0.36 ? vec3(0.120, 0.018, 0.020) : (who < 0.62 ? vec3(0.052, 0.016, 0.046) : (who < 0.82 ? vec3(0.014, 0.013, 0.030) : vec3(0.170, 0.052, 0.020)));
			r0 *= mix(0.70, 1.25, fract(f)) * mix(0.8, 1.2, brush);
			vein = clamp((0.030 * (0.5 + h0(b + 50.0)) - e) / df + 0.5, 0.0, min(1.0, 0.06 / df)) * step(0.45, h0(b * 3.0 + 1.0));
			vec3 rock = mix(r0, gold, vein * 0.85);
			vein *= cave;
			rock *= 1.0 - 0.75 * exp(-pow((y - yr) / 0.36, 2.0));
			c = mix(c, rock * mix(1.0, 0.45, smoothstep(0.76, 0.88, t)), cave);
			metal *= 1.0 - cave;
		}
		// the river
		float grow = smoothstep(0.02, 0.62, t);
		float broad = mix(0.050, 0.165, grow) * (0.80 + 0.40 * n1(x * 0.7 + bank * 3.0)) * smoothstep(0.012, 0.030, t);
		float slope = (river(x + 0.02, bank * 1.9) - yr) / 0.02;
		float dr = abs(y - yr) / sqrt(1.0 + slope * slope);
		float y2 = yr + (0.30 + 0.16 * sin(x * 0.43 + bank)) * sin(x * 0.37 + bank * 2.0);      // (an arm of it, which goes off and comes back: what lies between is an island)
		float d2 = abs(y - y2) / sqrt(1.0 + slope * slope);
		float b2 = broad * 0.48 * smoothstep(0.16, 0.26, t) * (1.0 - smoothstep(0.55, 0.64, t));
		float dw = min(dr - broad, d2 - b2);
		float wet = clamp(0.5 - dw / px, 0.0, 1.0);
		float sea = smoothstep(0.878, 0.905, t + 0.010 * (n2(vec2(x * 2.0, y * 4.0)) - 0.5)) * clamp((2.52 - y) / px + 0.5, 0.0, 1.0);
		vec3 bankc = grass * 0.30;
		c = mix(c, mix(bankc, vec3(0.012), cave), ln_(dw - 0.004, 0.009, px) * (1.0 - sea));
		c = mix(c, gold * mix(0.8, 1.1, brush), ln_(dw - 0.013, 0.0035, px) * (1.0 - sea) * (1.0 - cave * 0.6));
		// silver, gone dark in its hollows, and the lines of the current: they part before whatever stands in it
		float run = (dr < d2 || b2 < 0.001 ? (y - yr) / max(broad, 0.01) : (y - y2) / max(b2, 0.01));
		float wide_ = max(dr < d2 || b2 < 0.001 ? broad : b2, 0.01);
		float tiers = max(2.0, floor(wide_ / 0.022));      // (small waves in rows, each like a brow, each row half a wave on: white lead with the point of the brush)
		float wr = run * tiers + 0.5 * n2(vec2(x * 1.1, 4.0));
		float row = floor(wr);
		float wx = (x + 0.35 * n1(x * 0.9 + row)) / (0.150 + 0.05 * h0(row + 60.0)) + 0.5 * row;
		float fx = fract(wx) - 0.5;
		float arc = 0.30 + 0.52 * sqrt(max(0.0, 1.0 - fx * fx * 4.4));
		float each = wide_ / tiers;      // metres from row to row
		float cur = ln_((fract(wr) - arc) * each, 0.0034, px) * smoothstep(0.46, 0.40, abs(fx)) * step(0.22, h1(vec2(floor(wx), row + 40.0)));
		cur = max(cur, 0.8 * ln_((fract(wr) - arc + 0.24) * each, 0.0024, px) * smoothstep(0.30, 0.24, abs(fx)) * step(0.45, h1(vec2(floor(wx), row + 90.0))));
		float tarn = smoothstep(0.35, 0.85, fb(vec2(x * 1.4, y * 6.0) + 5.0));
		float bared = smoothstep(0.50, 0.70, t);      // the leaf has a glaze of blue over it by day, and none where there is none
		vec3 sv = silver * mix(1.0, 0.42, tarn) * mix(vec3(1.0), vec3(1.0, 0.86, 0.66), tarn);
		vec3 blue = mix(vec3(0.115, 0.330, 0.450), vec3(0.040, 0.130, 0.330), smoothstep(0.1, 0.55, t)) * mix(1.12, 0.62, tarn) * mix(1.15, 0.80, smoothstep(0.2, 1.0, abs(run)));
		sv = mix(blue, sv, bared);
		sv = mix(sv, mix(vec3(0.72, 0.78, 0.76), vec3(0.035, 0.055, 0.090), bared), cur * 0.88);
		float wm = mix(0.42, 0.88, bared) * (1.0 - cur * 0.8);
		c = mix(c, sv, wet * (1.0 - sea));
		metal = mix(metal, wm, wet * (1.0 - sea));
		if (sea > 0.0) {
			float row = (2.52 - y) / 0.086;
			float rr = floor(row);
			float wv = 0.0;
			for (float o = 0.0; o < 1.5; o += 1.0) {
				float r1 = rr + o;
				float lift = 0.17 * sin(x * (5.6 - 0.10 * r1) + r1 * 2.4) + 0.11 * sin(x * 11.0 + r1 * 1.3) * n1(x * 0.8 + r1);
				float dd = (row - r1 - lift) * 0.086;
				wv = max(wv, ln_(dd, 0.0032, px) * smoothstep(0.30, 0.52, n1(x * 0.62 + r1 * 3.7)) * (0.35 + 0.65 * n1(x * 9.0 + r1)));
			}
			vec3 deep = mix(vec3(0.0070, 0.0085, 0.0140), vec3(0.0025, 0.0030, 0.0050), smoothstep(0.0, 1.2, 2.52 - y));
			deep = mix(deep, silver * 0.72, wv);
			c = mix(c, deep, sea);
			metal = mix(metal, wv * 0.9, sea);
		}
		metal = max(metal, vein * 0.8);
	} else {
		// overhead: the same sky, in its height; after the middle there are stars, and the ring that stands over the vale goes across
		float across = (at.z - mid) / 2.4;
		float up = clamp((y - 2.7) / 3.6, 0.0, 1.0);
		c = sky(t, up);
		c *= mix(0.90, 1.10, n2(q * vec2(0.6, 1.7))) * mix(0.94, 1.06, brush);
		vec2 cell = vec2(0.21);
		vec2 id = floor(w / cell);
		vec2 f = w - (id + 0.5 + (vec2(h1(id), h1(id + 9.0)) - 0.5) * 0.72) * cell;
		float has = step(h1(id + 41.0), 0.62 * smoothstep(0.46, 0.80, t));
		float big = 0.0045 + 0.0150 * pow(h1(id + 5.0), 3.0);
		float r = length(f);
		float an = atan(f.y, f.x) + h1(id + 3.0) * 3.0;
		float pts = big * mix(0.42, 1.0, pow(abs(cos(an * 3.0)), 3.0));
		float star = clamp((pts - r) / px + 0.5, 0.0, 1.0) * min(1.0, big * 2.0 / px) * has;
		float hb = arc + 0.45 * (n2(vec2(q.x * 0.55, arc * 1.2)) - 0.5);
		float blown = mix(1.10, 0.05, 1.0 - pow(1.0 - smoothstep(3.0, 6.4, hb), 2.2)) * (1.0 - smoothstep(0.30, 0.54, t));
		star = max(star, max(leafing(q, 0.062, blown, px).x, leafing(q + 31.0, 0.024, blown * 0.42, px).x));
		vec2 rc = vec2((x - 27.0) * 0.52, across * 2.4 + 7.4);
		float rr = length(rc) - 8.05;
		float ring = 0.0;
		for (float o = 0.0; o < 6.5; o += 1.0) {
			ring = max(ring, ln_(rr - (o * 0.105 - 0.32 + 0.03 * sin(o * 5.0)), 0.007 + 0.012 * h0(o + 4.0), px) * (0.45 + 0.55 * h0(o + 9.0)));
		}
		ring *= smoothstep(0.56, 0.62, t) * (1.0 - smoothstep(0.84, 0.92, t)) * (0.55 + 0.45 * n2(w * 6.0));
		float leaf = max(star, ring);
		c = mix(c, gold * mix(0.80, 1.10, n2(q * 9.0)), leaf);
		metal = leaf * 0.88;
	}
	// it is old: the lime comes through in flakes, and along a sleeve's height it is thin; and at the dark end lamps have smoked under it since there were lamps
	float flake = 0.60 * n2(q * 1.45 + 60.0) + 0.28 * n2(q * 5.1 + 8.0) + 0.12 * n2(q * 17.0 + 2.0);
	flake = max(flake, 0.90 - 0.62 * length((vec2(x, y) - vec2(-26.62, 2.86)) * vec2(1.0, 1.25)) - 0.30 * n2(q * 6.0 + 3.0) - 0.10 * n2(q * 17.0) - (at.z > mid && mode == 0 ? 0.0 : 9.0));      // (over a certain house by the harbour steps: spine/town)
	float hold = 0.754 + 0.044 * smoothstep(0.55, 0.85, t) + (mode == 1 ? 0.050 : 0.0);
	float brim = 0.0035 + fwidth(flake) * 0.7;
	float gone = smoothstep(hold - brim, hold + brim, flake) * 0.90;
	float rim = smoothstep(hold - 0.016 - brim, hold - 0.008, flake) * (1.0 - smoothstep(hold - brim, hold + brim, flake)) * (1.0 - smoothstep(0.45, 0.80, t));      // (its broken edge is white)
	float worn = mode == 0 ? smoothstep(rub.y + 0.28, rub.y - 0.10, y) * (0.20 + 0.80 * n2(q * vec2(1.3, 3.0) + 33.0)) * 0.30 : 0.0;
	worn *= smoothstep(0.30, 0.62, n2(q * vec2(30.0, 44.0)) + worn);
	float bare = clamp(gone + worn, 0.0, 1.0);
	c = mix(c, lime * mix(vec3(1.0), vec3(0.16, 0.10, 0.085), smoothstep(0.40, 0.95, t)) * mix(0.80, 1.08, n2(q * 3.0)), bare);
	c = mix(c, vec3(0.70, 0.66, 0.56), rim * 0.75);
	metal *= (1.0 - bare) * (1.0 - rim);
	c *= mix(0.80, 1.10, lap);
	ALBEDO = c;
	METALLIC = metal;
	ROUGHNESS = mix(rough, 0.40, metal);
	SPECULAR = 0.28;
	NORMAL_MAP = texture(nrm, q / 2.3).xyz;
	NORMAL_MAP_DEPTH = mix(0.42, 0.16, metal);
}
