shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// A HORIZON, FOLDED (ls_z_restore.gd, _long_book): one strip of paper in seventy-two leaves, stood up on a bench. Whoever walks down along it has before their eyes only the leaves that look
// north, and on those are the mountains as they were seen, in ink. Whoever comes back has the others: as they were said to be, painted, gilded, higher, and one more of them. One leaf is new,
// and on that there are only dots, where the ridge must run. UV.x: the leaf's number and how far across it; UV.y: metres up from its foot. Every range is reckoned once and drawn three ways.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float wide = 0.20;
uniform float high = 0.42;
uniform float fresh = 26.0;                      // the new leaf
uniform float more = 3.90;                       // where the mountain stands that nobody has seen (metres along the picture)
varying flat float id;
varying flat vec3 on;
varying vec2 at;

float h1(float n) { return fract(sin(n * 12.9898 + 4.1) * 43758.5453); }
float h2(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
float v1(float x) { float i = floor(x); float f = fract(x); f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0); return mix(h1(i), h1(i + 1.0), f); }

float peaks(float x, float sd) {
	float a = 0.0;
	float w = 0.54;
	float f = 1.0;
	for (int i = 0; i < 5; i++) {
		a += w * (1.0 - abs(2.0 * v1(x * f + sd + float(i) * 19.7) - 1.0));
		w *= 0.47;
		f *= 2.17;
	}
	return a;
}
float far_(float s) { return 0.178 + 0.158 * peaks(s * 1.9, 3.0); }
float near_(float s) { return 0.062 + 0.112 * peaks(s * 3.1, 41.0); }
float told(float s) {      // the far range, as it is told
	float t = max(0.0, 1.0 - abs(s - more) / 0.36);
	return max(0.016 + far_(s) * 1.03, 0.160 + 0.206 * pow(t, 0.80) + 0.012 * peaks(s * 11.0, 7.0) * step(0.001, t));
}
// a cloud as it is painted: four lobes on a flat foot, and a tail to either side (less than nothing: inside it)
float cloud_(vec2 p, float w) {
	float d = 1.0;
	for (int i = 0; i < 4; i++) {
		float f = float(i);
		vec2 c = vec2((f - 1.5) * 0.52 * w, 0.20 * w * h1(f * 3.1 + w * 91.0));
		d = min(d, length((p - c) * vec2(1.0, 1.2)) - w * (0.27 + 0.17 * h1(f * 7.7 + w * 57.0)));
	}
	d = max(d, -p.y - 0.12 * w);
	float tail = max(abs(p.y + 0.06 * w) - 0.055 * w * (1.0 - abs(p.x) / (2.1 * w)), abs(p.x) - 2.1 * w);
	return min(d, tail);
}
float ln(float d, float t, float px) { float w = max(t, px * 0.55); return (1.0 - smoothstep(w - px * 0.5, w + px * 0.5, abs(d))) * min(1.0, t / w + 0.12); }
float under(float y, float r, float px) { return 1.0 - smoothstep(-0.5 * px, 0.5 * px, y - r); }

void vertex() {
	id = floor(UV.x + 1e-4);
	at = vec2(UV.x - id, UV.y);
	on = NORMAL;
}

void fragment() {
	bool seen = on.z * (FRONT_FACING ? 1.0 : -1.0) < 0.0;
	float j = floor(id * 0.5 + 0.01);
	float s = (j + at.x) * wide;                 // along the picture: it runs on from leaf to every second leaf
	float y = at.y;
	float px = max(length(vec2(dFdx(at.y), dFdy(at.y))), 1e-5);
	float pw = max(length(vec2(dFdx(at.x), dFdy(at.x))) * wide, 1e-5);
	float neu = 1.0 - step(0.5, abs(id - fresh));
	float old = 1.0 - neu;
	// the paper
	vec3 col = mix(mix(vec3(0.585, 0.455, 0.275), vec3(0.690, 0.575, 0.380), h1(id * 3.7)), vec3(0.845, 0.825, 0.765), neu);
	float l = dot(texture(alb, vec2(s * 1.6 + id * 0.13, y * 1.6)).rgb, vec3(0.3333));
	col *= mix(0.86, 1.10, smoothstep(0.25, 0.85, l));
	float cloud = vn(vec2(s, y) * 11.0 + id * 5.0);
	col *= mix(1.0, 0.84 + 0.24 * cloud, old);
	float e = min(at.x, 1.0 - at.x) * wide;
	col *= 1.0 - (0.10 + 0.26 * old) * (1.0 - smoothstep(0.0, 0.007, e));
	col *= 1.0 - 0.20 * old * (1.0 - smoothstep(0.0, 0.045, high - y));
	float tide = 0.036 + 0.052 * v1(s * 2.7 + 9.0);      // water stood in the box once
	col = mix(col, col * vec3(0.70, 0.57, 0.42), old * 0.55 * (1.0 - smoothstep(0.0, 0.0035 + px, abs(y - tide))));
	col *= mix(1.0, 0.92, old * step(y, tide));
	vec3 paper = col;
	float gold = 0.0;
	float f0 = far_(s);
	float n0 = near_(s);
	float sf = sqrt(1.0 + pow((far_(s + 0.002) - f0) / 0.002, 2.0));
	float sn = sqrt(1.0 + pow((near_(s + 0.002) - n0) / 0.002, 2.0));
	if (neu > 0.5) {
		float q = (fract(s / 0.0115) - 0.5) * 0.0115;
		float d = min(length(vec2(q, y - f0)), length(vec2(q, y - n0)));
		col = mix(col, vec3(0.20, 0.19, 0.19), 0.85 * (1.0 - smoothstep(0.0013, 0.0013 + px, d)));
	} else if (seen) {
		vec3 ink = vec3(0.026, 0.023, 0.027);
		float wet = 0.62 + 0.55 * vn(vec2(s * 21.0, y * 34.0));
		float a = under(y, f0, px) * exp(-max(f0 - y, 0.0) / 0.034) * 0.50 * wet;
		a = max(a, 0.72 * ln((y - f0) / sf, 0.0009, px));
		float b = under(y, n0, px);
		float stroke = smoothstep(0.52, 0.90, vn(vec2(s * 210.0 + 5.0 * vn(vec2(s * 30.0, y * 14.0)), y * 26.0)));
		float c = exp(-max(n0 - y, 0.0) / 0.050) * (0.62 * wet + 0.55 * stroke);
		a = mix(a, c, b);
		a = max(a, ln((y - n0) / sn, 0.0015, px));
		a = max(a, 0.7 * ln(length(vec2(s - 4.95, y - 0.366)) - 0.0145, 0.0007, px));      // the sun, as large as it is
		col = mix(col, ink, clamp(a, 0.0, 0.95));
	} else {
		vec3 red = vec3(0.400, 0.036, 0.018);
		f0 = told(s);
		n0 = n0 * 1.24 + 0.010;
		sf = sqrt(1.0 + pow((told(s + 0.002) - f0) / 0.002, 2.0));
		// each range in bands that follow its ridge, the darkest on top, and each with its line
		float bf = max(f0 - y, 0.0) / 0.026;
		float bn = max(n0 - y, 0.0) / 0.021;
		vec3 cf = mix(vec3(0.075, 0.165, 0.092), paper, clamp(floor(bf) * 0.27, 0.0, 0.90));
		vec3 cn = mix(vec3(0.430, 0.200, 0.050), paper, clamp(floor(bn) * 0.24, 0.0, 0.90));
		float ins = under(y, f0, px);
		float inn = under(y, n0, px);
		// a sun one could not look at, and clouds, in leaf
		vec2 su = vec2(s - 4.95, y - 0.352);
		float rr = length(su);
		float ray = abs(fract(atan(su.y, su.x) * 16.0 / 6.2832) - 0.5);
		gold = 1.0 - smoothstep(0.038, 0.038 + px, rr);
		gold = max(gold, step(0.0435, rr) * (1.0 - smoothstep(0.056, 0.056 + px, rr)) * (1.0 - smoothstep(0.20, 0.24, ray)));
		float dc = 1.0;
		for (int i = -1; i <= 1; i++) {
			float n = floor(s / 0.23) + float(i);
			if (h1(n * 5.3 + 2.0) > 0.30) {
				dc = min(dc, cloud_(vec2(s - (n + 0.5 + 0.40 * (h1(n * 2.9) - 0.5)) * 0.23, y - 0.342 - 0.030 * (h1(n * 8.1) - 0.5)), 0.034 + 0.020 * h1(n * 4.7)));
			}
		}
		float puff = 1.0 - smoothstep(-0.5 * px, 0.5 * px, dc);
		gold = max(gold, puff);
		gold *= 1.0 - ins;
		float curl = max(ln(dc, 0.0007, px), ln(dc + 0.0062, 0.0004, px)) * (1.0 - ins);
		col = mix(col, cf, ins * 0.92);
		col = mix(col, red, ins * 0.75 * step(0.5, bf) * step(bf, 3.5) * ln((fract(bf + 0.5) - 0.5) * 0.026 / sf, 0.0006, px));
		col = mix(col, red, 0.95 * ln((y - f0) / sf, 0.0014, px));
		col = mix(col, cn, inn);
		col = mix(col, red, inn * 0.75 * step(0.5, bn) * step(bn, 3.5) * ln((fract(bn + 0.5) - 0.5) * 0.021 / sn, 0.0006, px));
		col = mix(col, red, 0.95 * ln((y - n0) / sn, 0.0016, px));
		// on the mountain nobody has seen stands a house nobody has seen
		vec2 h = vec2(s - more, y - told(more));
		float house = step(abs(h.x), 0.0080) * step(0.0, h.y) * step(h.y, 0.0125);
		float roof = step(abs(h.x), 0.0140 - (h.y - 0.0125) * 1.5) * step(0.0125, h.y) * step(h.y, 0.0210);
		col = mix(col, red, house);
		gold = max(gold, roof);
		// what was gilded has been touched
		gold *= 0.60 + 0.40 * smoothstep(0.22, 0.60, vn(mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * vec2(s, y) * 64.0));
		gold *= 1.0 - 0.9 * curl;
		col = mix(col, red, 0.8 * curl);
	}
	// names, written downward, over what they name: seen from far a grey smear
	float a0 = 0.24 + 0.52 * h1(id * 1.31);
	float x0 = (j + a0) * wide;
	float top = (seen ? far_(x0) : told(x0)) + 0.012;
	float long_ = 4.0 + floor(3.0 * h1(id * 2.3));
	float g = (y - top) / 0.0085;
	if (old > 0.5 && h1(id + 0.5) > 0.42 && g > 0.0 && g < long_ && y < high - 0.02) {
		vec2 c = vec2(s - x0, (fract(g) - 0.5) * 0.0085);
		float k = floor(g) + id * 7.0;
		float w = 0.0022 + 0.0020 * h1(k);
		float m = max(ln(c.y - 0.0016, 0.00055, px) * step(abs(c.x), w), ln(c.x - w * (h1(k + 3.0) - 0.5), 0.00055, pw) * step(abs(c.y), 0.0032));
		m = max(m, ln(c.y + 0.0020, 0.00050, px) * step(abs(c.x + 0.0006), w * 0.7) * step(0.4, h1(k + 5.0)));
		col = mix(col, seen ? vec3(0.03, 0.025, 0.028) : vec3(0.400, 0.036, 0.018), 0.9 * m);
		gold *= 1.0 - m;
	}
	// what was ruled first: two lines at the foot, one at the head, and a stroke for every degree
	vec3 rule = vec3(0.330, 0.060, 0.035);
	float r = max(ln(y - 0.0200, 0.0008, px), ln(y - 0.0240, 0.0004, px));
	r = max(r, ln(y - high + 0.014, 0.0006, px));
	float deg = (fract(s / 0.02 + 0.5) - 0.5) * 0.02;
	float five = 1.0 - step(0.5, abs(mod(floor(s / 0.02 + 0.5), 5.0)));
	r = max(r, ln(deg, 0.0004, pw) * step(0.0240, y) * step(y, 0.0290 + 0.0055 * five));
	col = mix(col, rule, 0.85 * r);
	gold *= 1.0 - r;
	col = mix(col, vec3(0.86, 0.60, 0.22), gold);
	ALBEDO = col;
	METALLIC = 0.55 * gold;
	ROUGHNESS = mix(0.92, 0.34, gold);
	SPECULAR = mix(0.18, 0.5, gold);
	BACKLIGHT = col * 0.30 * (1.0 - gold);
}
