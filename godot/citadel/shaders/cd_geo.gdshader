shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// A WALL PAINTED BY THOSE WHO LIVE BEHIND IT: clay smoothed by hand, fields scored into it with the edge of a pebble while it was damp, and filled with black, white and red earth by
// means of a hen's feather. No panel is like the one beside it and no line is quite straight; the white has gone on in streaks, the black has been rubbed with a stone until it shines,
// and here and there the red is only fingers drawn through it. UV in metres: along the wall, and down it (up is minus); from `foot` up to `head`.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.3;
uniform float tile = 2.6;
uniform float foot = 0.40;
uniform float head = 1.98;
uniform float finer = 1.0;              // 2: everything half as large
uniform vec3 black = vec3(0.030, 0.026, 0.023);      // the three paints and what is under them; somewhere else they have others
uniform vec3 white = vec3(0.52, 0.46, 0.365);
uniform vec3 red = vec3(0.168, 0.047, 0.031);
uniform vec3 clay_ = vec3(0.150, 0.086, 0.052);

float hash(vec2 p) {
	p = mod(p, 4096.0);
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	vec2 w = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), w.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), w.x), w.y);
}

// torn, not square: four turned octaves
float torn(vec2 p) {
	float s = 0.0;
	float a = 0.5;
	for (int j = 0; j < 4; j++) {
		s += a * vn(p);
		p = mat2(vec2(0.80, 0.60), vec2(-0.60, 0.80)) * p * 2.17 + 7.3;
		a *= 0.55;
	}
	return s * 1.09;
}

float edge_of(float i) {      // where one panel ends and the next begins
	return (i + 0.42 * (hash(vec2(i, 5.0)) - 0.5)) * 1.18;
}

// which earth (0 black, 1 white, 2 red), how far to the next score in metres, and how high the clay stands between two fingers
vec3 field(vec2 p, out vec2 at) {
	float i = floor(p.x / 1.18);
	if (p.x < edge_of(i)) {
		i -= 1.0;
	} else if (p.x >= edge_of(i + 1.0)) {
		i += 1.0;
	}
	float x0 = edge_of(i);
	float x1 = edge_of(i + 1.0);
	float H = (head - foot) * finer;
	float how = hash(vec2(i, 11.0));
	float y0 = 0.0;
	float y1 = H;
	float reg = 0.0;
	if (how > 0.72) {
		float a = H * 0.29;
		float b = H * 0.72;
		reg = p.y < a ? 0.0 : (p.y < b ? 1.0 : 2.0);
		y0 = reg < 0.5 ? 0.0 : (reg < 1.5 ? a : b);
		y1 = reg < 0.5 ? a : (reg < 1.5 ? b : H);
	} else if (how > 0.30) {
		float a = H * (how > 0.52 ? 0.36 : 0.63);
		reg = p.y < a ? 0.0 : 1.0;
		y0 = reg < 0.5 ? 0.0 : a;
		y1 = reg < 0.5 ? a : H;
	}
	at = vec2(i, reg);
	float e = min(min(p.x - x0, x1 - p.x), min(p.y - y0, y1 - p.y));
	if (e < 0.036) {      // round every field a black line and a white one
		return vec3(e < 0.017 ? 0.0 : 1.0, min(abs(e - 0.017), 0.036 - e), 0.0);
	}
	vec2 s = vec2(x1 - x0, y1 - y0) - 0.072;
	vec2 q = p - vec2(x0, y0) - 0.036;
	float d = e - 0.036;
	float kind = floor(mod(hash(at + 23.0) * 6.0 + reg * 2.0 + mod(i, 2.0) * 3.0, 6.0));
	float big = mix(0.85, 1.25, hash(at + 41.0));
	if (kind < 0.5) {      // triangles, row on row
		vec2 c = s / max(vec2(1.0), floor(s / (vec2(0.24, 0.21) * big) + 0.5));
		vec2 g = q / c;
		vec2 n = floor(g);
		vec2 f = g - n;
		float t = 1.0 - abs(2.0 * f.x - 1.0);
		float k = 2.0 * c.y / c.x;
		d = min(d, min(abs(t - f.y) * c.y / sqrt(1.0 + k * k), min(f.y, 1.0 - f.y) * c.y));
		return vec3(f.y < t ? (mod(n.y, 2.0) < 0.5 ? 0.0 : 2.0) : 1.0, d, 0.0);
	}
	if (kind < 1.5 || kind > 2.5 && kind < 3.5) {      // the net, and the lozenges with a red one inside
		vec2 c = s / max(vec2(1.0), floor(s / (vec2(0.25, 0.30) * big * (kind < 1.5 ? 0.80 : 1.0)) + 0.5));
		vec2 g = q / c;
		float m = sqrt(1.0 / (c.x * c.x) + 1.0 / (c.y * c.y));
		vec2 ab = vec2(g.x + g.y, g.x - g.y);
		vec2 f = fract(ab);
		vec2 off = min(f, 1.0 - f) / m;
		if (kind < 1.5) {
			float l = min(off.x, off.y);
			return vec3(l < 0.0105 ? 1.0 : 0.0, min(d, abs(l - 0.0105)), 0.0);
		}
		float odd = mod(floor(ab.x) + floor(ab.y), 2.0);
		float inn = max(abs(f.x - 0.5), abs(f.y - 0.5));
		d = min(d, min(off.x, off.y));
		if (odd < 0.5) {
			d = min(d, abs(inn - 0.23) / m);
			return vec3(inn < 0.23 ? 2.0 : 0.0, d, 0.0);
		}
		return vec3(1.0, d, 0.0);
	}
	if (kind < 2.5) {      // water: bands that go up and down
		float wide = s.x / max(1.0, floor(s.x / (0.29 * big) + 0.5));
		float a = wide * 0.44;
		float h = 0.074 * big;
		float y = q.y + a * (1.0 - abs(2.0 * fract(q.x / wide) - 1.0));
		float n = floor(y / h);
		float f = y / h - n;
		float k = mod(n, 4.0);
		return vec3(k < 0.5 ? 0.0 : (k < 1.5 ? 1.0 : (k < 2.5 ? 2.0 : 1.0)), min(d, min(f, 1.0 - f) * h * 0.75), 0.0);
	}
	if (kind < 4.5) {      // four fingers, drawn through it in bows, each row over the one before
		vec2 c = s / max(vec2(1.0), floor(s / (vec2(0.27, 0.125) * big) + 0.5));
		float row = floor(q.y / c.y);
		float rise = 0.0;
		for (int j = 0; j < 2; j++) {
			float r = row - float(j);
			float x = q.x / c.x + 0.5 * mod(r, 2.0);
			vec2 o = vec2((fract(x) - 0.5) * c.x, q.y - r * c.y);
			float l = length(o * vec2(1.0, 0.80));
			if (l < c.x * 0.50) {
				rise = 0.5 + 0.5 * cos(l * TAU / 0.0235);
			}
		}
		return vec3(2.0, d, rise);
	}
	// drums: two triangles that meet, black, a white line inside each
	vec2 c = s / max(vec2(1.0), floor(s / (vec2(0.33, 0.31) * big) + 0.5));
	vec2 f = abs(fract(q / c) - 0.5);
	float x = (f.x - f.y) * c.x * 0.72;
	float in_ = min(x, (0.5 - f.x) * c.x);
	d = min(d, min(abs(x), (0.5 - f.x) * c.x + (x > 0.0 ? 0.0 : 1.0)));
	if (x > 0.0) {
		d = min(d, min(abs(in_ - 0.026), abs(in_ - 0.038)));
		return vec3(in_ > 0.026 && in_ < 0.038 ? 1.0 : 0.0, d, 0.0);
	}
	return vec3(-x > 0.040 ? 2.0 : 1.0, min(d, abs(-x - 0.040)), 0.0);
}

vec3 stirred(vec3 n, vec3 v, float h) {
	vec3 dx = dFdx(v);
	vec3 dy = dFdy(v);
	vec3 a = cross(dy, n);
	vec3 b = cross(n, dx);
	float det = dot(dx, a);
	return normalize(abs(det) * n - sign(det) * (dFdx(h) * a + dFdy(h) * b));
}

void fragment() {
	vec2 m = vec2(UV.x, -UV.y - foot) * finer;
	float px = max(length(dFdx(UV)), length(dFdy(UV))) * finer;
	vec2 p = m + 0.022 * (vec2(vn(m * 3.3), vn(m * 3.3 + 17.0)) - 0.5) + 0.0065 * (vec2(vn(m * 15.0), vn(m * 15.0 + 9.0)) - 0.5);
	vec2 at;
	vec3 w = field(p, at);
	float near = 1.0 - smoothstep(0.0015, 0.0050, px);
	float some = 1.0 - smoothstep(0.0040, 0.0095, px);      // (what the fingers drew carries farther than the feather's barbs)
	float a = 0.5 + 2.4 * hash(at + 61.0);
	vec2 along = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * m;
	float hair = vn(along * vec2(13.0, 210.0)) * 0.6 + vn(along * vec2(31.0, 470.0)) * 0.4;      // (a feather's barbs)
	hair = mix(0.5, hair, near);
	float thin = vn(m * 7.0) * 0.6 + vn(m * 23.0) * 0.4;
	vec3 lib = texture(alb, UV / tile).rgb;
	float grain = mix(1.0, dot(lib, vec3(0.3333)) / max(mean_l, 0.01), 0.55);
	vec3 clay = clay_ * grain;
	vec3 paint = w.x < 0.5 ? black : (w.x < 1.5 ? white : red);
	float on = w.x < 0.5 ? 0.97 : (w.x < 1.5 ? 0.70 + 0.30 * smoothstep(0.26, 0.60, hair) : 0.90 + 0.10 * hair);
	on *= mix(0.86, 1.0, smoothstep(0.22, 0.46, thin));
	on *= 1.0 - 0.70 * smoothstep(0.52, 0.66, torn(m * vec2(6.0, 9.0) + 3.0) + 0.10 * (1.0 - smoothstep(0.0, 0.16, m.y))) * (1.0 - smoothstep(0.02, 0.40, m.y));      // (rubbed off low down)
	vec3 c = mix(clay, paint * mix(1.0, grain, 0.5) * (0.92 + 0.16 * thin), on);
	float score = (1.0 - smoothstep(0.0016, 0.0052 + px * 0.7, w.y - 0.0022 * (vn(m * 41.0) - 0.2))) * min(1.0, 0.0058 / max(px, 0.0001));
	c = mix(c, clay * 0.50, score * 0.90);
	c *= 1.0 - mix(0.18, 0.40 * (1.0 - w.z), some) * float(w.x > 1.5 && w.z > 0.0);
	ALBEDO = c;
	ROUGHNESS = mix(w.x < 0.5 ? 0.40 : 0.86, 0.95, score);
	SPECULAR = w.x < 0.5 ? 0.42 : 0.16;
	NORMAL_MAP = texture(nrm, UV / tile).rgb;
	NORMAL_MAP_DEPTH = 0.55;
	NORMAL = stirred(NORMAL, VERTEX, -0.0030 * score * near + 0.0023 * w.z * some + 0.00025 * hair * float(w.x > 0.5) * near);
}
