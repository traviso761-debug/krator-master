shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE RIVER, FROM WHERE IT RISES TO WHERE NOBODY SEES IT: the Long Passage is painted for all of its hundred and twenty metres, both walls and the vault, and whoever walks it from the
// garden to the Chasm walks along the Alph. It begins under pale hills in the morning; it goes by gardens, and by the town; the woods are in evening light; at the cedars it is dusk; then
// it goes into the rock, and at the end is a sea without a sun, and one can see hardly more of it than its silver.
// Here is the ground that the painters laid: sky, hills, meadow, water, rock (what stands on it, trees, beasts, people, houses, is laid over it: cd_alph.gd). The sky is azurite, and gold
// leaf has been torn small and blown on to it: over the hills there is so much that it is a sky of gold, up in the vault only a fleck here and there, and further along there comes a place
// from which one takes the flecks for stars. The hills are heaped lobe before lobe, as every painter of rocks has done it since the first, dark behind and pale on the back;
// the river is silver leaf, by day under a glaze of blue, and where hands go along it the blue is gone.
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

// the colours of rock: in every stretch of the way only two, and what lies between them (a light one and a deep one: verdigris and rose earth, azurite and smoke, red ochre and
// yellow, violet and indigo, madder black and umber)
vec3 earth(float t, float which) {
	vec3 a[6] = { vec3(0.110, 0.250, 0.215), vec3(0.050, 0.130, 0.290), vec3(0.300, 0.080, 0.045), vec3(0.120, 0.060, 0.170), vec3(0.085, 0.022, 0.026), vec3(0.050, 0.018, 0.018) };
	vec3 b[6] = { vec3(0.340, 0.170, 0.130), vec3(0.190, 0.170, 0.200), vec3(0.330, 0.185, 0.060), vec3(0.055, 0.075, 0.190), vec3(0.120, 0.060, 0.034), vec3(0.070, 0.035, 0.024) };
	float q = clamp(t * 6.2 - 0.15, 0.0, 4.999);
	int i = int(floor(q));
	float f = smoothstep(0.30, 0.70, q - float(i));
	return mix(mix(a[i], a[i + 1], f), mix(b[i], b[i + 1], f), which);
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
		// hills, the farthest first. Rock as the painters of the south have it: it has grown like coral, one lobe before another, every lobe laid in by itself, pale along its head
		// and deep where the next one stands before it, and gone over with the point of the brush
		for (float k = 0.0; k < 3.5; k += 1.0) {
			float s = bank * 7.0;
			float h = crest(x, k, s);
			if (y > h + 0.02) { continue; }
			float at_ = h;
			float tier = 0.0;
			float phase = x * (1.25 + 0.42 * k) + 3.2 * n1(x * 0.55 + 9.0 * k + s);
			for (float j = 1.0; j < 6.5; j += 1.0) {
				float f = (3.1 + 0.5 * k) * (0.86 + 0.28 * h0(j + 5.0 * k + s));
				float ph = x * f + j * 1.9 + 2.6 * n1(x * 0.8 + 11.0 * j + s + k);
				float yj = h - j * (0.150 + 0.022 * k) - 0.10 * (n1(x * 0.9 + 3.0 * j + k) - 0.5) + 0.105 * pow(abs(sin(ph)), 0.58) + 0.030 * pow(abs(sin(ph * 2.7 + 1.0)), 0.7);
				if (y < yj) { at_ = min(at_, yj); tier = j; phase = ph; }
			}
			float d = at_ - y;
			float id = floor(phase / PI) + 17.0 * tier + 41.0 * k;
			float side = abs(fract(phase / PI) - 0.5) * 2.0;      // (1 in the cleft between two of them)
			float who = h0(id + bank * 9.0);
			vec3 hue = earth(clamp(t + 0.012 * (who - 0.5) - 0.030 * (3.0 - k), 0.0, 1.0), smoothstep(0.30, 0.62, fract(who * 3.7 + 0.31 * k)));
			hue *= mix(0.72, 1.24, h0(id + 3.0));
			hue = mix(hue, vec3(0.135, 0.165, 0.200) * mix(1.0, 0.4, smoothstep(0.3, 0.6, t)), 0.42 * (1.0 - k / 3.0));      // (what is far off stands in smoke)
			float low = smoothstep(0.0, 0.17 + 0.04 * k, d);
			vec3 pale = mix(hue, vec3(0.56, 0.45, 0.32), 0.30 * (1.0 - smoothstep(0.35, 0.60, t)));
			vec3 hc = mix(pale, hue * 0.24, pow(low, 0.75));
			hc *= mix(1.0, 0.52, pow(side, 3.0) * smoothstep(0.0, 0.05, d));
			hc *= mix(0.80, 1.16, brush) * mix(0.86, 1.10, n2(q * vec2(7.0, 9.0) + id));
			float hair = n1((x + 0.10 * cos(phase) * d) * 260.0 + id * 3.0);      // (strokes, down from the head)
			hc *= 1.0 - 0.42 * smoothstep(0.48, 0.80, hair) * smoothstep(0.004, 0.02, d) * (1.0 - smoothstep(0.05, 0.13, d)) * fine;
			float thin = 0.0016 + 0.0036 * n1(x * 7.0 + id);
			hc = mix(hc, hue * 0.14, clamp((thin - d) / px + 0.5, 0.0, 1.0) * 0.85);
			hc = mix(hc, pale * 1.35 + 0.02, 0.40 * ln_(d - 0.013 - 0.006 * n1(x * 9.0 + id), 0.0024, px) * smoothstep(0.30, 0.60, n1(x * 4.0 + id)));
			float in_ = clamp((h - y) / px + 0.5, 0.0, 1.0);
			c = mix(c, hc * night, in_);
			metal *= 1.0 - in_;
		}
		// the meadow: a dark ground, as weavers have it, in swells one before the other, and sown with small things: blades, and on thin stalks dabs of white lead, of vermilion, of
		// azurite and orpiment. What grows together stands together, and there are places where hardly anything does
		float edge = 2.58 + 0.10 * (n1(x * 0.5 + bank) - 0.5) + 0.03 * sin(x * 2.2);
		float mq = clamp(t * 7.0, 0.0, 6.999);
		int mi = int(floor(mq));
		vec3 grass = mix(hours[mi], hours[mi + 1], mq - float(mi));
		float swell = edge;
		float sn = 0.0;
		for (float j = 1.0; j < 6.5; j += 1.0) {
			float yj = edge - 0.19 * j + 0.085 * sin(x * (0.62 + 0.13 * j) + 2.3 * j + bank) + 0.035 * sin(x * 2.1 + 5.0 * j);
			if (y < yj) { swell = yj; sn = j; }
		}
		float under = swell - y;
		vec3 g = grass * mix(1.42, 0.62, smoothstep(0.0, 0.20, under)) * mix(0.82, 1.14, n2(q * vec2(1.4, 3.6) + 20.0)) * mix(0.88, 1.10, brush);
		g = mix(g, g * vec3(1.75, 0.92, 0.52), 0.60 * smoothstep(0.52, 0.80, fb(q * vec2(0.8, 1.7) + 3.0)));      // (copper green goes brown with the years)
		g = mix(g, grass * 0.30, 0.75 * ln_(under - 0.002, 0.0044, px) * smoothstep(0.25, 0.55, n1(x * 2.6 + sn * 5.0)));
		if (px < 0.012) {
			float near_ = smoothstep(0.012, 0.006, px) * (1.0 - smoothstep(0.58, 0.74, t));
			for (float l = 0.0; l < 2.5; l += 1.0) {      // blades
				vec2 cell = vec2(0.026, 0.060) * (1.0 + 0.45 * l);
				vec2 u = vec2(x, y) / cell + vec2(0.0, l * 0.37);
				u.x += 0.5 * mod(floor(u.y), 2.0);
				vec2 id = floor(u) + bank * 400.0 + l * 77.0;
				vec2 f = fract(u);
				float lean = (h1(id) - 0.5) * 0.55 * f.y * f.y;
				float a = abs(f.x - 0.5 - lean) * cell.x;
				float tip = 0.55 + 0.40 * h1(id + 7.0);
				float on = clamp((0.0013 * (1.0 - f.y / tip) - a) / px + 0.5, 0.0, 1.0) * step(f.y, tip) * step(h1(id + 3.0), 0.35 + 0.6 * n2(q * 2.3 + 9.0));
				g = mix(g, mix(grass * 0.36, grass * vec3(2.3, 2.5, 1.7) + vec3(0.016, 0.022, 0.004), f.y) , on * near_ * 0.72);
			}
			for (float l = 0.0; l < 1.5; l += 1.0) {      // and what blooms
				vec2 cell = l < 0.5 ? vec2(0.094, 0.118) : vec2(0.061, 0.083);
				vec2 u = vec2(x, y) / cell + l * vec2(0.31, 0.47);
				u.x += 0.5 * mod(floor(u.y), 2.0);
				vec2 id = floor(u) + bank * 400.0 + l * 131.0;
				vec2 f = (fract(u) - vec2(0.5, 0.0) - vec2((h1(id) - 0.5) * 0.26, 0.05 + 0.10 * h1(id + 9.0))) * cell;
				vec2 mid_ = floor(u) * cell;
				float kin = fb(mid_ * vec2(1.5, 2.6) + bank * 13.0 + l * 5.0);      // (whose patch it is)
				float has = step(h1(id + 71.0), 0.92 * smoothstep(0.34, 0.58, n2(mid_ * vec2(2.2, 3.4) + 50.0 + l * 7.0))) * near_;
				if (has < 0.01) { continue; }
				float tall = cell.y * (0.52 + 0.24 * h1(id + 5.0));
				float bow = (h1(id + 15.0) - 0.5) * 0.030;
				float v = clamp(f.y / tall, 0.0, 1.0);
				float stalk = clamp((0.0010 - abs(f.x - bow * v * v)) / px + 0.5, 0.0, 1.0) * step(0.0, f.y) * step(f.y, tall);
				g = mix(g, grass * vec3(1.7, 2.2, 1.4) + vec3(0.010, 0.016, 0.002), stalk * has * 0.85);
				for (float e = -1.0; e < 1.5; e += 2.0) {      // (two leaves to a stalk)
					vec2 z = f - vec2(bow * 0.05, tall * (0.20 + 0.14 * h1(id + 20.0 + e)));
					vec2 dir = normalize(vec2(e, 0.75));
					float along = dot(z, dir) / 0.024;
					float wide = 0.0038 * sin(PI * clamp(along, 0.0, 1.0));
					g = mix(g, grass * vec3(1.35, 1.8, 1.25) + vec3(0.004, 0.012, 0.004), clamp((wide - abs(dot(z, vec2(dir.y, -dir.x)))) / px + 0.5, 0.0, 1.0) * step(0.0005, wide) * has);
				}
				float kind = fract(kin * 7.3);
				vec3 bloom = kind < 0.24 ? vec3(0.56, 0.060, 0.036) : (kind < 0.44 ? vec3(0.66, 0.60, 0.48) : (kind < 0.60 ? vec3(0.070, 0.110, 0.420) : (kind < 0.80 ? vec3(0.60, 0.330, 0.050) : vec3(0.42, 0.120, 0.200))));
				bloom *= mix(0.66, 1.18, h1(id + 44.0));
				float how = floor(fract(kin * 23.0) * 3.0);      // a star of dabs, a spike, an umbel
				float many = how < 0.5 ? 5.0 : (how < 1.5 ? 7.0 : 6.0);
				for (float m = 0.0; m < many; m += 1.0) {
					float r1 = h1(id + 100.0 + m);
					vec2 o;
					float r = 0.0036;
					if (how < 0.5) { float a = TAU * (m + 0.35 * r1) / many + r1; o = vec2(cos(a), sin(a) * 0.62) * 0.0066; r = 0.0040; }
					else if (how < 1.5) { o = vec2((r1 - 0.5) * 0.0075, -m * 0.0052); r = 0.0021 + 0.0004 * m; }
					else { float a = (m / (many - 1.0) - 0.5) * 2.2; o = vec2(sin(a) * 0.0165, cos(a) * 0.0105 - 0.004); r = 0.0025; }
					vec2 z = f - vec2(bow, tall) - o;
					float dab = clamp((r * (0.8 + 0.4 * r1) - length(z * vec2(1.0, 1.0 + 0.35 * r1))) / px + 0.5, 0.0, 1.0) * min(1.0, r / px);
					g = mix(g, bloom * mix(0.62, 1.12, r1) * mix(0.7, 1.15, smoothstep(-r, r, z.y)), dab * has);
				}
				if (how < 0.5) { g = mix(g, gold, clamp((0.0021 - length(f - vec2(bow, tall))) / px + 0.5, 0.0, 1.0) * has); }
			}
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
		float tiers = max(3.0, wide_ / 0.0125);      // (the current: long lines with the point of the brush, that part and come together again)
		float wr = run * tiers + 1.9 * (n2(vec2(x * 1.9, run * 1.6) + 40.0) - 0.5) + 0.8 * (n2(vec2(x * 5.0, run * 3.0) + 7.0) - 0.5);
		float each = wide_ / tiers;      // metres from line to line
		float cur = ln_((abs(fract(wr) - 0.5)) * each, 0.0017 + 0.0014 * n1(x * 5.0 + floor(wr) * 9.0), px) * smoothstep(0.34, 0.56, n1(x * 2.2 + floor(wr) * 13.0)) * (1.0 - smoothstep(0.80, 1.0, abs(run)));
		float tarn = smoothstep(0.35, 0.85, fb(vec2(x * 1.4, y * 6.0) + 5.0));
		float bared = smoothstep(0.50, 0.70, t);      // the leaf has a glaze of blue over it by day, and none where there is none
		vec3 sv = silver * mix(1.0, 0.42, tarn) * mix(vec3(1.0), vec3(1.0, 0.86, 0.66), tarn);
		vec3 blue = mix(vec3(0.070, 0.215, 0.310), vec3(0.030, 0.090, 0.240), smoothstep(0.1, 0.55, t)) * mix(1.12, 0.55, tarn) * mix(0.90, 1.10, brush);
		float hand = exp(-pow((run + 0.10 * (n1(x * 1.3) - 0.5)) / 0.52, 2.0)) * smoothstep(0.04, 0.10, t);      // (where thumbs and hands have gone along it, for as long as there has been a passage, the blue is off: spine/river)
		hand = clamp(hand * 1.25 + 0.55 * (fb(vec2(x * 2.4, y * 13.0)) - 0.5), 0.0, 1.0);
		sv = mix(blue, sv * mix(0.72, 1.0, hand), max(bared, smoothstep(0.30, 0.62, hand)));
		sv = mix(sv, vec3(0.030, 0.050, 0.080), cur * mix(0.80, 0.55, hand));
		float wm = mix(0.30, 0.88, max(bared, hand)) * (1.0 - cur * 0.8);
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
	// it is old. Where the day comes in it has taken most of the colour in a hundred years, and left the line and the gold; further along paint has gone in scales, and under them is lime,
	// and under the lime clay; at the height of a sleeve it is thin; and at the dark end lamps have smoked under it since there were lamps
	float l_ = dot(c, vec3(0.2126, 0.7152, 0.0722));
	float gone_by = (1.0 - smoothstep(0.015, 0.26, t)) * mix(0.86, 0.55, smoothstep(0.02, 0.10, l_) * smoothstep(0.55, 0.20, l_)) * (1.0 - 0.75 * metal) * smoothstep(0.004, 0.040, l_);
	gone_by *= mix(0.80, 1.08, n2(q * vec2(0.7, 1.1) + 90.0));
	c = mix(c, vec3(0.50, 0.44, 0.35) * (0.50 + 1.15 * sqrt(l_)), gone_by);
	c = mix(c, c * vec3(1.02, 0.94, 0.80), 0.55);      // (and over all of it lies what candles leave)
	float flake = 0.60 * n2(q * 1.45 + 60.0) + 0.28 * n2(q * 5.1 + 8.0) + 0.12 * n2(q * 17.0 + 2.0);
	flake = max(flake, 0.90 - 0.62 * length((vec2(x, y) - vec2(-26.62, 2.86)) * vec2(1.0, 1.25)) - 0.30 * n2(q * 6.0 + 3.0) - 0.10 * n2(q * 17.0) - (at.z > mid && mode == 0 ? 0.0 : 9.0));      // (over a certain house by the harbour steps: spine/town)
	float hold = 0.772 + 0.040 * smoothstep(0.55, 0.85, t) + (mode == 1 ? 0.044 : 0.0);
	float gone = leafing(q + 0.010 * vec2(n2(q * 40.0), n2(q * 40.0 + 9.0)), 0.021, smoothstep(hold - 0.075, hold + 0.004, flake), px).x;
	gone = max(gone, leafing(q + 5.0, 0.0072, 0.55 * smoothstep(hold - 0.13, hold - 0.02, flake), px).x * fine);
	float clay = leafing(q + 11.0, 0.034, smoothstep(hold + 0.010, hold + 0.060, flake), px).x;
	float worn = mode == 0 ? smoothstep(rub.y + 0.28, rub.y - 0.10, y) * (0.20 + 0.80 * n2(q * vec2(1.3, 3.0) + 33.0)) * 0.40 : 0.0;
	worn *= smoothstep(0.42, 0.80, 0.5 * n2(q * vec2(9.0, 120.0)) + 0.5 * n2(q * vec2(60.0, 260.0)) + 0.8 * worn);      // (sleeves go along it, not across)
	float bare = clamp(gone * 0.94 + worn, 0.0, 1.0);
	vec3 under_ = mix(lime * mix(0.74, 1.04, n2(q * vec2(3.0, 5.0))), vec3(0.150, 0.092, 0.055) * mix(0.8, 1.2, n2(q * 30.0)), clay);
	c = mix(c, under_ * mix(vec3(1.0), vec3(0.16, 0.10, 0.085), smoothstep(0.40, 0.95, t)), bare);
	metal *= 1.0 - bare;
	c *= mix(0.80, 1.10, lap);
	ALBEDO = c;
	METALLIC = metal;
	ROUGHNESS = mix(rough, 0.40, metal);
	SPECULAR = 0.28;
	NORMAL_MAP = texture(nrm, q / 2.3).xyz;
	NORMAL_MAP_DEPTH = mix(0.42, 0.16, metal);
}
