shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A WALL OF SMALL NICHES, AND AN OPAL IN EACH. The wall is flat; behind every arch the eye's own ray is followed a hand's breadth into the lacquer, to the velvet, the stone on its
// cushion and the pin-prick of light over it (so eleven hundred of them cost one wall, and as one walks by each is seen from its own side). UV: x niches along the row (its whole
// part the niche's number), y rows, 0 at the foot and less upward.
// The stones are black opal for the most part, some of them milk, a few honey. What burns in them is only the lamp, sent back by grains that each answer to one place of the eye:
// at any moment more than half the wall is dark, and with a step other stones light.
uniform vec2 cell = vec2(0.34, 0.345);
uniform float half_w = 0.104;                // of the arch
uniform float foot = 0.050;
uniform float straight = 0.098;              // as far up its sides are upright
uniform float deep = 0.165;
uniform float glow = 1.0;
uniform vec3 lacquer = vec3(0.0105, 0.0085, 0.0100);
uniform vec3 cloth = vec3(0.006, 0.020, 0.030);       // what the niches are lined with
uniform vec3 gold = vec3(0.86, 0.55, 0.20);
uniform vec3 flame = vec3(1.0, 0.86, 0.66);
varying vec3 wp;
varying vec3 wn;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

vec3 h3(vec3 p) {
	uvec3 q = uvec3(ivec3(p) + 32768);
	q = q * 1664525u + 1013904223u;
	q.x += q.y * q.z; q.y += q.z * q.x; q.z += q.x * q.y;
	q ^= q >> uvec3(16u);
	q.x += q.y * q.z; q.y += q.z * q.x; q.z += q.x * q.y;
	return vec3(q & uvec3(0xffffu)) / 65535.0;
}
vec3 spectrum(float t) {                      // 0 red ... 1 violet, linear
	vec3 c = clamp(vec3(1.7 - abs(t - 0.02) * 4.6, 1.35 - abs(t - 0.42) * 3.8, 1.5 - abs(t - 0.78) * 3.9), 0.0, 1.0);
	c.r += smoothstep(0.78, 1.0, t) * 0.55;
	return c * c;
}
// to the edge of the arch, less than nothing inside
float arch(vec2 p) {
	float R = half_w * 1.35;
	float x = abs(p.x);
	float s = foot + straight;
	float d = p.y > s ? length(vec2(x + R - half_w, p.y - s)) - R : x - half_w;
	return max(d, foot - p.y);
}
// where a ray leaves a disc
float leave(vec2 o, vec2 d, vec2 c, float R) {
	vec2 q = o - c;
	float a = dot(d, d) + 1e-9;
	float b = dot(q, d);
	float k = b * b - a * (dot(q, q) - R * R);
	return k < 0.0 ? 1e5 : (-b + sqrt(k)) / a;
}
// ... and where it meets a ball (r its three half axes); w: how surely, for a soft edge
float meet(vec3 o, vec3 d, vec3 c, vec3 r, out float w) {
	vec3 q = (o - c) / r;
	vec3 e = d / r;
	float a = dot(e, e);
	float b = dot(q, e);
	float k = b * b - a * (dot(q, q) - 1.0);
	float near = sqrt(max(0.0, dot(q, q) - b * b / a));      // (how near the middle it goes by: 1 at the edge)
	float px = fwidth(near) + 1e-4;
	w = clamp((1.0 - near) / px + 0.5, 0.0, 1.0);
	return (-b - sqrt(max(k, 0.0))) / a;
}
float grains(vec3 p, out vec3 id) {
	vec3 b = floor(p);
	float d1 = 9.0;
	float d2 = 9.0;
	for (int i = -1; i <= 1; i++) for (int j = -1; j <= 1; j++) for (int k = -1; k <= 1; k++) {
		vec3 c = b + vec3(float(i), float(j), float(k));
		vec3 o = c + h3(c) * 0.9 + 0.05 - p;
		float d = dot(o, o);
		if (d < d1) { d2 = d1; d1 = d; id = c; } else if (d < d2) { d2 = d; }
	}
	return sqrt(d2) - sqrt(d1);
}

void fragment() {
	vec2 u = vec2(UV.x, -UV.y);
	vec2 id = floor(u);
	vec2 p = (u - id - vec2(0.5, 0.0)) * cell;
	float px = max(length(dFdx(u * cell)), length(dFdy(u * cell))) + 1e-6;
	vec3 N = normalize(wn);
	vec3 T = normalize(cross(vec3(0.0, 1.0, 0.0), N));
	vec3 V = normalize(wp - CAMERA_POSITION_WORLD);
	vec3 rd = vec3(dot(V, T), V.y, min(dot(V, N), -0.02));
	vec3 a = h3(vec3(id, 5.0));
	vec3 b = h3(vec3(id, 77.0));
	float e = arch(p);
	float in_ = clamp(0.5 - e / px, 0.0, 1.0);

	// ---- the front: black lacquer, a hair of gold round every arch and a second one out from it, two leaves on its shoulders
	float w1 = clamp((0.0042 - e) / px + 0.5, 0.0, 1.0);
	float w2 = clamp((0.0009 - abs(e - 0.0170)) / px + 0.5, 0.0, 1.0) * min(1.0, 0.0018 / px);
	vec2 l = vec2(abs(p.x) - cell.x * 0.405, p.y - cell.y * 0.80);
	l = mat2(vec2(0.819, -0.574), vec2(0.574, 0.819)) * l;
	float leaf = length(vec2(abs(l.x) + 0.0125, l.y)) - 0.0185;      // (two arcs)
	float w3 = clamp(0.5 - leaf / px, 0.0, 1.0);
	float g = max(max(w1, w2), w3 * 0.8);
	vec3 rub = h3(vec3(floor(u * 7.0), 3.0));
	vec3 front = mix(lacquer * (0.8 + 0.5 * rub.x), gold * (0.62 + 0.3 * a.x), g);

	// ---- behind it
	vec3 col = vec3(0.0);
	if (in_ > 0.0) {
		vec3 o = vec3(p, 0.0);
		float s = foot + straight;
		float R = half_w * 1.35;
		float t = -deep / rd.z;
		vec3 n = vec3(0.0, 0.0, 1.0);
		if (rd.y < 0.0) {
			float k = (foot - o.y) / rd.y;
			if (k < t) { t = k; n = vec3(0.0, 1.0, 0.0); }
		}
		float side = rd.x > 0.0 ? 1.0 : -1.0;
		float k = abs(rd.x) < 1e-5 ? 1e5 : (side * half_w - o.x) / rd.x;
		if (o.y + rd.y * k > s) {
			float k1 = leave(o.xy, rd.xy, vec2(-(R - half_w), s), R);
			float k2 = leave(o.xy, rd.xy, vec2(R - half_w, s), R);
			k = min(k1, k2);
			if (k < t) {
				t = k;
				n = vec3(-(o.xy + rd.xy * k - vec2(k1 < k2 ? -(R - half_w) : R - half_w, s)) / R, 0.0);
			}
		} else if (k < t) { t = k; n = vec3(-side, 0.0, 0.0); }
		vec3 q = o + rd * t;
		// the pin-prick: in the crown of the niche, a third of the way in; no two burn alike
		vec3 lamp = vec3(0.0, s + half_w * 1.02, -deep * 0.38);
		float bright = glow * (0.62 + 0.55 * a.y) * 0.0062;
		vec3 zc = vec3((a.z - 0.5) * 0.022, foot, -deep * 0.56);
		// the lining
		vec3 dl = lamp - q;
		float r2 = dot(dl, dl) + 0.0014;
		float nl = max(dot(n, dl) * inversesqrt(r2), 0.0);
		col = cloth * (0.7 + 0.6 * b.x) * flame * (0.10 + nl) * bright / r2 * (n.z > 0.5 ? 3.0 : 1.7);
		col = col / (1.0 + 3.2 * dot(col, vec3(0.33)));      // (no lining is ever as bright as what it is there for)
		col *= 1.0 - 0.55 * exp(-dot(q.xz - zc.xz, q.xz - zc.xz) / 0.0016) * step(q.y, foot + 0.02);
		// the cushion, black velvet, bright only where one sees along its nap
		float w;
		vec3 pr = vec3(0.078, 0.019, 0.060);
		vec3 pc = zc + vec3(0.0, 0.010, 0.0);
		float tp = meet(o, rd, pc, pr, w);
		if (w > 0.0) {
			vec3 h = o + rd * tp;
			vec3 m = normalize((h - pc) / (pr * pr));
			vec3 d = lamp - h;
			float rr = dot(d, d);
			float nap = pow(1.0 - max(dot(m, -rd), 0.0), 2.6);
			float under = 1.0 - 0.75 * exp(-dot(h.xz - zc.xz, h.xz - zc.xz) / 0.0009);
			col = mix(col, vec3(0.010, 0.009, 0.013) * (0.25 + 7.0 * nap) * flame * max(dot(m, d) * inversesqrt(rr), 0.05) * bright / rr * under * 2.0, w);
		}
		// the stone
		float kind = b.y;
		float size = mix(0.026, 0.057, a.x) * (kind > 0.9905 ? 0.0 : 1.0);
		if (size > 0.0) {
			vec3 sr = size * vec3(1.0 + 0.22 * b.x, 0.62 + 0.35 * a.z, 0.80 + 0.15 * b.z);
			vec3 sc = zc + vec3(0.0, 0.020 + sr.y * 0.92, 0.0);
			float ts = meet(o, rd, sc, sr, w);
			if (w > 0.0) {
				vec3 h = o + rd * ts;
				vec3 lo = h - sc;
				vec3 m = normalize(lo / (sr * sr));
				m = normalize(m + 0.16 * (sin(lo.zxy * 95.0 + a * 40.0) * 0.6 + sin(lo.yzx * 61.0 + b * 40.0)));
				vec3 d = lamp - h;
				float rr = dot(d, d);
				d *= inversesqrt(rr);
				float lit = bright / rr;
				vec3 in2 = refract(rd, m, 1.0 / 1.45);
				vec3 own = normalize(h3(vec3(id, 31.0)) * 2.0 - 1.0 + 0.001);      // which way most of its grains lie
				float gc = mix(0.0060, 0.0120, b.z) * (0.6 + size * 14.0);
				vec3 under_ = kind < 0.70 ? vec3(0.006, 0.010, 0.017) : (kind < 0.88 ? vec3(0.23, 0.29, 0.31) : (kind < 0.95 ? vec3(0.38, 0.085, 0.008) : vec3(0.060, 0.032, 0.016)));
				float hue = b.x < 0.30 ? 0.02 + 0.30 * b.x : (b.x < 0.62 ? 0.30 + 0.45 * (b.x - 0.30) : 0.56 + 0.45 * (b.x - 0.62));      // (one is mostly red, the next green, the next blue)
				vec3 c = under_ * (0.25 + max(dot(m, d), 0.0));
				float far = smoothstep(0.30, 1.1, px / gc);
				float at = abs(dot(own, -in2));
				float whole = smoothstep(0.50, 0.90, at + 0.22 * (a.y - 0.5));      // (seen from afar: the stone as one)
				for (int i = 0; i < 2; i++) {
					vec3 gi;
					float ed = grains((h + in2 * gc * (0.4 + 1.4 * float(i))) / gc * (i == 0 ? 1.0 : 0.6) + a * 50.0 + float(i) * 17.0, gi);
					vec3 r = h3(gi + 91.0);
					vec3 ax = normalize(own * 1.15 + r * 2.0 - 1.0);
					float an = abs(dot(ax, -in2));
					float on = smoothstep(0.72, 1.00, r.y * 0.60 + 0.64 * an) * smoothstep(0.0, 0.22, ed) * (i == 0 ? 1.0 : 0.6);
					c = mix(c, spectrum(clamp(hue + (r.x - 0.5) * 0.42 + (1.0 - an) * 0.55, 0.0, 1.0)) * 1.5, clamp(on, 0.0, 1.0) * (1.0 - far) * (kind < 0.88 ? 1.0 : 0.6));
				}
				c = mix(c, mix(c, spectrum(clamp(hue + (1.0 - at) * 0.55, 0.0, 1.0)) * 0.95, whole), far);
				float hl = pow(max(dot(reflect(rd, m), d), 0.0), 260.0) * 3.0 + pow(max(dot(reflect(rd, m), d), 0.0), 24.0) * 0.035;
				vec3 st = c * flame * lit * (0.40 + 0.9 * max(dot(m, d), 0.0)) * 2.9 + flame * hl * min(lit, 2.0);
				col = mix(col, st, w);
			}
		}
		// the lamp itself, a grain of light in the crown
		vec3 pl = o + rd * dot(lamp - o, rd) - lamp;
		col += flame * 1.6 * smoothstep(0.0050 + px, 0.0022, length(pl)) * step(dot(lamp - o, rd), t + 0.004) * min(1.0, 0.0050 / (px + 0.0012));
	}
	ALBEDO = front * (1.0 - in_);
	EMISSION = col * in_;
	METALLIC = g * (1.0 - in_);
	ROUGHNESS = mix(mix(0.20 + 0.10 * rub.y, 0.30, g), 1.0, in_);
	SPECULAR = 0.5 * (1.0 - in_);
}
