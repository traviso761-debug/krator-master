shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// WHAT THE SICK HAVE PAINTED OVER THEIR BEDS, on their backs, with a brush on a cane: twelve pieces of vault, two metres by one and a half. The whole part of UV.x says
// which; the rest of it, and UV.y (0 at its foot), are the place in it. Earths in lime: where the brush was dry the wall shows, and what was too wet has run.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 size = vec2(2.0, 1.5);

const vec3 BONE = vec3(0.70, 0.60, 0.44);
const vec3 OCHRE = vec3(0.60, 0.29, 0.055);
const vec3 EARTH = vec3(0.36, 0.075, 0.035);
const vec3 GREEN = vec3(0.12, 0.19, 0.10);
const vec3 LEAF = vec3(0.25, 0.33, 0.12);
const vec3 SLATE = vec3(0.17, 0.215, 0.24);
const vec3 SOOT = vec3(0.036, 0.031, 0.028);
const vec3 WHITE = vec3(0.84, 0.79, 0.69);

float h1(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
	return 0.5 * vn(p) + 0.27 * vn(p * 2.1 + 7.7) + 0.15 * vn(p * 4.3 + 3.1) + 0.08 * vn(p * 8.9 + 1.3);
}

float seg(vec2 p, vec2 a, vec2 b) {
	vec2 d = b - a;
	return length(p - a - d * clamp(dot(p - a, d) / dot(d, d), 0.0, 1.0));
}

// a brush's edge: 1 inside of d < 0
float ink(float d, float w) {
	return 1.0 - smoothstep(-w, w, d);
}

vec3 clouds(vec2 p, float w) {
	vec3 c = mix(SLATE * 1.75, SLATE * 0.95, p.y / size.y);
	for (int i = 0; i < 4; i++) {
		float y = 0.22 + 0.33 * float(i);
		float sx = 1.5 - 0.22 * float(i);
		float top = y + 0.26 * fbm(vec2(p.x * sx * 1.5 + 9.0 * float(i), 1.7 * float(i))) * smoothstep(0.30, 0.52, vn(vec2(p.x * 1.1 + 5.3 * float(i), 3.0 + float(i))));
		float body = ink(p.y - top, w + 0.006) * ink(y - 0.02 * vn(vec2(p.x * 5.0, float(i))) - p.y, 0.02);
		vec3 k = mix(vec3(0.66, 0.42, 0.30), WHITE, smoothstep(0.0, 0.15, p.y - y));
		c = mix(c, k, body * 0.95);
	}
	return c;
}

vec3 stars(vec2 p, float w) {
	vec3 c = mix(SOOT * 1.1, SLATE * 0.36, smoothstep(0.0, 1.5, p.y + 0.25 * vn(p * 2.0)));
	vec2 g = p / 0.105;
	vec2 id = floor(g);
	vec2 at = vec2(h1(id + 3.1), h1(id + 9.7)) * 0.7 + 0.15;
	float r = 0.0016 + 0.0050 * pow(h1(id + 21.0), 6.0) + 0.0018 * h1(id + 5.0);
	c = mix(c, WHITE, ink(length((g - id - at) * 0.105) - r, w) * step(0.32, h1(id + 1.0)));
	vec2 q[8] = vec2[](vec2(0.42, 1.20), vec2(0.72, 0.99), vec2(1.00, 0.83), vec2(1.22, 0.66), vec2(1.58, 0.62), vec2(1.52, 0.42), vec2(1.33, 0.30), vec2(1.22, 0.66));
	for (int i = 0; i < 7; i++) {      // (it is a broom)
		vec2 a = i < 4 ? q[i] : q[3];
		vec2 b = i < 3 ? q[i + 1] : q[min(i + 1, 6)];
		c = mix(c, OCHRE * 0.9, 0.75 * ink(seg(p, a, b) - 0.0022, w));
		c = mix(c, WHITE, ink(length(p - q[i]) - 0.0115, w));
	}
	return c;
}

vec3 sea(vec2 p, float w) {
	vec3 c = mix(BONE * 1.05, vec3(0.62, 0.42, 0.27), smoothstep(1.42, 1.02, p.y));
	vec2 b = p - vec2(1.36, 1.075);      // a boat, a long way off
	c = mix(c, EARTH, ink(max(max(abs(b.x) - 0.115 + 0.45 * max(0.0, -b.y + 0.018), b.y - 0.022 - 0.8 * b.x * b.x), -b.y - 0.05), w));
	c = mix(c, WHITE, ink(max(max(-b.x - 0.004, b.y - 0.23 + 1.7 * b.x), 0.028 - b.y), w));
	c = mix(c, SOOT, ink(seg(b, vec2(-0.008, 0.0), vec2(-0.008, 0.25)) - 0.003, w));
	for (int j = 6; j >= 0; j--) {      // seven rows of waves, the nearest last
		float y = 0.90 - 0.155 * float(6 - j);
		float R = 0.17;
		float x = p.x / 0.29 + 0.5 * float(j & 1);
		float xc = (floor(x) + 0.5 - x) * 0.29;
		float r = length(vec2(xc, p.y - y + 0.075));
		float on = ink(r - R, w) * step(p.y, y + R);
		float ring = abs(fract(r / 0.034 + 0.2) - 0.5) * 0.034;
		vec3 k = mix(SLATE * 1.15, GREEN * 1.35, float(6 - j) / 6.0);
		k = mix(k, WHITE, ink(ring - 0.0042, w + 0.001) * step(0.055, r) * 0.88);
		c = mix(c, k, on);
	}
	return c;
}

vec3 hills(vec2 p, float w) {
	vec3 c = mix(vec3(0.72, 0.46, 0.26), BONE * 1.05, smoothstep(0.55, 1.35, p.y));
	c = mix(c, EARTH * 1.25, ink(length(p - vec2(1.42, 1.07)) - 0.125, w));
	for (int i = 0; i < 5; i++) {
		float f = float(i);
		float x = p.x * (1.4 + 0.35 * f) + 4.7 * f;
		float r = 1.0 - abs(2.0 * vn(vec2(x, 2.0 + f)) - 1.0);
		float y = 0.98 - 0.21 * f + 0.34 * (r - 0.5) * (1.0 - 0.12 * f) + 0.05 * vn(vec2(x * 5.0, f));
		float on = ink(p.y - y, w);
		vec3 k = mix(vec3(0.56, 0.47, 0.38), SLATE * 0.42, f / 4.0);
		k = mix(k, k * 1.9 + 0.04, 0.8 * smoothstep(0.02, 0.24, y - p.y));      // (mist in the valleys)
		c = mix(c, k, on);
	}
	return c;
}

vec3 barley(vec2 p, float w) {
	vec3 c = mix(BONE * 1.08, vec3(0.70, 0.55, 0.36), smoothstep(1.5, 0.8, p.y));
	float gap = abs(p.x - 0.92 - 0.14 * sin(p.y * 3.4)) - 0.035 - 0.10 * smoothstep(0.95, 0.0, p.y);
	for (int j = 0; j < 3; j++) {
		float f = float(j);
		float lean_ = 0.10 * p.y * p.y * (0.7 + 0.5 * sin(p.x * 2.2 + f));
		float x = (p.x - lean_) / 0.030 + 0.37 * f;
		float id = floor(x);
		float r = h1(vec2(id, 7.0 + f));
		float top = 1.10 - 0.16 * f + 0.10 * r + 0.06 * sin(p.x * 3.0 + f);
		float d = abs(fract(x) - 0.5) * 0.030;
		vec3 k = mix(OCHRE, vec3(0.74, 0.47, 0.13), r) * (0.62 + 0.24 * f);
		float stalk = ink(d - 0.0050, w) * step(p.y, top);
		float ear = ink(d - 0.0115 * sqrt(clamp((top + 0.04 - p.y) / 0.13, 0.0, 1.0)), w) * step(top - 0.10, p.y) * step(p.y, top + 0.04);
		float under = step(p.y, top - 0.18 - 0.1 * r);
		c = mix(c, k * 0.55, under * 0.92);
		c = mix(c, k * 1.25, max(stalk * 0.8, ear));
	}
	return mix(mix(vec3(0.50, 0.33, 0.17), BONE * 0.9, p.y), c, max(smoothstep(-w, w + 0.012, gap), smoothstep(0.92, 0.98, p.y)));
}

vec3 rain(vec2 p, float w) {
	float shore = 0.52 + 0.03 * vn(vec2(p.x * 3.0, 1.0));
	vec3 c = mix(SLATE * 2.1, SLATE * 1.3, smoothstep(0.5, 1.5, p.y));
	c = mix(c, SLATE * 0.72 + GREEN * 0.4, ink(p.y - shore, w + 0.004));
	for (int i = 0; i < 9; i++) {      // rings where it falls in
		vec2 q = vec2(0.12 + 1.76 * h1(vec2(float(i), 3.0)), 0.05 + 0.40 * h1(vec2(float(i), 8.0)));
		vec2 e = (p - q) * vec2(1.0, 2.7);
		float R = 0.05 + 0.10 * h1(vec2(float(i), 5.0));
		c = mix(c, WHITE, 0.8 * step(p.y, shore) * max(ink(abs(length(e) - R) - 0.0042, w * 2.0), ink(abs(length(e) - R * 0.5) - 0.0035, w * 2.0)));
	}
	vec2 g = vec2(p.x + 0.22 * p.y, p.y) / vec2(0.042, 0.15);
	vec2 id = floor(g + vec2(0.0, 0.5 * mod(floor(g.x), 2.0)));
	vec2 f = g + vec2(0.0, 0.5 * mod(floor(g.x), 2.0)) - id;
	float r = h1(id);
	c = mix(c, WHITE, 0.85 * step(0.30, r) * ink(abs(f.x - 0.2 - 0.6 * h1(id + 4.0)) * 0.042 - 0.0016, w) * step(0.1 + 0.4 * r, f.y) * step(f.y, 0.95) * step(shore, p.y + 0.04));
	return c;
}

vec3 door_(vec2 p, float w) {
	vec3 c = mix(SOOT * 1.6, EARTH * 0.34, smoothstep(0.35, 1.3, p.y));
	c = mix(c, SOOT * 2.4 + EARTH * 0.20, ink(p.y - 0.36, w));
	vec2 q = p - vec2(0.86, 0.36);
	float head = 0.86 * (1.0 - pow(q.x / 0.30, 2.0));      // (the house's own line)
	float arch_ = max(max(abs(q.x) - 0.30, -q.y), q.y - head);
	c = mix(c, EARTH * 0.9, ink(arch_ - 0.030, w));
	c = mix(c, SOOT * 1.3, ink(arch_, w));
	float lit = max(arch_, 0.055 - q.x);
	c = mix(c, mix(vec3(0.86, 0.52, 0.16), WHITE, smoothstep(0.0, 0.7, q.y)), ink(lit, w));
	float fall = (0.36 - p.y) / 0.36;      // ... and what it lays on the floor
	float mid = 0.86 + 0.18 + 0.30 * fall;
	c = mix(c, vec3(0.72, 0.38, 0.11) * (1.0 - 0.45 * fall), ink(abs(p.x - mid) - 0.12 - 0.17 * fall, w + 0.004) * step(p.y, 0.36));
	c = mix(c, SOOT, ink(length(q - vec2(0.030, 0.33)) - 0.011, w));
	return c;
}

vec3 birds(vec2 p, float w) {
	vec3 c = mix(vec3(0.74, 0.50, 0.32), BONE * 1.1, smoothstep(0.1, 1.2, p.y + 0.3 * vn(p * vec2(1.4, 4.0))));
	for (int j = 0; j < 2; j++) {
		vec2 g = p / 0.13 + vec2(0.5, 0.37) * float(j);
		vec2 id = floor(g);
		float r = h1(id + 3.0 * float(j));
		vec2 q = (g - id - 0.5 - 0.28 * (vec2(r, h1(id + 11.0)) - 0.5)) * 0.13;
		vec2 at = (id + 0.5) * 0.13;
		float flock = smoothstep(0.34, 0.05, abs(at.y - 0.42 - 0.40 * at.x - 0.12 * sin(at.x * 4.0))) * smoothstep(0.0, 0.5, at.x) * (1.2 - 0.35 * at.x);
		float s = 0.017 + 0.022 * at.x * 0.8;
		float a = abs(q.x) / s;
		float wing = abs(q.y - s * (0.75 * a - 0.55 * a * a) * (0.6 + 0.9 * h1(id + 6.0)));
		c = mix(c, SOOT * 1.3, step(1.0 - 0.85 * flock, h1(id + 17.0)) * ink(max(wing - 0.0042 * (1.15 - a), q.x * q.x / s - s), w));
	}
	return c;
}

vec3 road(vec2 p, float w) {
	vec3 c = mix(BONE * 1.05, SLATE * 2.2, smoothstep(0.95, 1.5, p.y));
	float hz = 0.96 + 0.05 * sin(p.x * 2.4 + 0.6);
	for (int i = 0; i < 4; i++) {
		float f = float(i);
		float y = hz - 0.17 * f + 0.10 * sin(p.x * (2.0 + f) + 2.3 * f);
		c = mix(c, mix(LEAF * 1.15, mix(GREEN, OCHRE * 0.55, float(i & 1)), f / 3.0) * (0.9 + 0.35 * smoothstep(0.0, 0.35, y - p.y)), ink(p.y - y, w));
	}
	float t = clamp((hz + 0.02 - p.y) / 0.98, 0.0, 1.0);
	float mid = 1.28 + 0.36 * sin(1.0 + 7.5 * sqrt(t)) * t + 0.03 * sin(20.0 * t) * (1.0 - t);
	c = mix(c, vec3(0.74, 0.60, 0.40), ink(abs(p.x - mid) - 0.004 - 0.15 * t * t, w) * step(p.y, hz));
	vec2 b = p - vec2(1.30, hz - 0.004);      // a house at the end of it, with a fire lit
	c = mix(c, SOOT * 1.6, ink(max(abs(b.x) - 0.046, abs(b.y - 0.026) - 0.030), w));
	c = mix(c, SOOT, ink(max(abs(b.x) - 0.062 + 0.7 * (b.y - 0.056), abs(b.y - 0.074) - 0.019), w));
	c = mix(c, vec3(0.95, 0.52, 0.12), ink(max(abs(b.x) - 0.010, abs(b.y - 0.016) - 0.018), w));
	float sm = abs(b.x - 0.024 - 0.05 * sin(b.y * 13.0) * b.y * 2.0 - 0.25 * b.y * b.y) - 0.006 - 0.03 * b.y;
	return mix(c, WHITE, 0.55 * ink(sm, w + 0.004) * step(0.09, b.y) * step(b.y, 0.42));
}

vec3 fruit(vec2 p, float w) {
	vec3 c = BONE * mix(0.98, 1.1, p.y);
	float y0 = 1.12 - 0.20 * p.x + 0.10 * sin(p.x * 2.6);
	c = mix(c, SOOT * 1.7, ink(abs(p.y - y0) - 0.021 + 0.0085 * p.x, w) * step(p.x, 1.80));
	for (int i = 0; i < 9; i++) {
		float x = 0.20 + 0.185 * float(i) + 0.05 * h1(vec2(float(i), 2.0));
		float yb = 1.12 - 0.20 * x + 0.10 * sin(x * 2.6);
		float s = (i & 1) == 0 ? -1.0 : 1.0;
		vec2 b = vec2(x + 0.05, yb + s * (0.10 + 0.09 * h1(vec2(float(i), 6.0))) - (s > 0.0 ? 0.0 : 0.05));
		c = mix(c, SOOT * 1.7, ink(seg(p, vec2(x, yb), b) - 0.0055, w));
		if (i == 2) {      // (that one is on the ground)
			b = vec2(0.70, 0.165);
		}
		float R = 0.066 + 0.012 * h1(vec2(float(i), 9.0));
		vec2 q = p - b;
		q.y *= 1.14;
		vec3 k = mix(vec3(0.66, 0.16, 0.030), vec3(0.80, 0.33, 0.05), smoothstep(-R, R, q.y + 0.4 * q.x));
		c = mix(c, k, ink(length(q) - R, w));
		c = mix(c, WHITE, 0.55 * ink(length(q - vec2(-0.022, 0.028)) - 0.010, w + 0.003));
		vec2 l = p - b - vec2(0.0, i == 2 ? 0.060 : 0.066);
		c = mix(c, GREEN * 1.2, ink(abs(l.y - 0.3 * abs(l.x)) - 0.009 * (1.0 - abs(l.x) / 0.045), w) * step(abs(l.x), 0.045));
	}
	c = mix(c, vec3(0.44, 0.32, 0.20), ink(abs(p.y - 0.09 - 0.006 * vn(vec2(p.x * 9.0, 2.0))) - 0.0045, w) * step(0.25, p.x) * step(p.x, 1.35));
	return c;
}

vec3 washing(vec2 p, float w) {
	vec3 c = mix(vec3(0.60, 0.62, 0.56), BONE * 1.1, smoothstep(1.4, 0.4, p.y));
	c = mix(c, LEAF * 0.95, ink(p.y - 0.30 - 0.12 * sin(p.x * 1.9 + 0.5), w));
	c = mix(c, GREEN * 1.1, ink(p.y - 0.15 - 0.07 * sin(p.x * 2.7 + 2.0), w));
	float sagd = 1.20 - 0.13 * (1.0 - pow(p.x - 1.0, 2.0));
	for (int i = 0; i < 6; i++) {
		float x0 = 0.14 + 0.30 * float(i);
		float b = 0.105 + 0.022 * h1(vec2(float(i), 1.0));
		float l = 0.30 + 0.26 * h1(vec2(float(i), 4.0));
		float top = 1.20 - 0.13 * (1.0 - pow(x0 + b - 1.0, 2.0));
		float v = (top - p.y) / l;
		float x = p.x - x0 - b - 0.13 * v * v - 0.012 * sin(v * 9.0 + float(i));
		vec3 k = i == 0 || i == 3 ? OCHRE * 1.25 : (i == 1 ? WHITE : (i == 4 ? vec3(0.42, 0.40, 0.36) : EARTH * 1.15));
		if (i == 5) { k = WHITE * 0.95; }
		k *= 0.86 + 0.16 * sin(x * 70.0 + v * 3.0);
		c = mix(c, k, ink(max(abs(x) - b * (1.0 + 0.12 * v), abs(v - 0.5) * l - 0.5 * l), w));
	}
	return mix(c, SOOT * 1.6, ink(abs(p.y - sagd) - 0.0035, w));
}

// begun, and not yet further: the rest is squares and charcoal
vec4 begun(vec2 p, float w) {
	float ridge = 0.62 + 0.20 * sin(p.x * 2.1 + 0.4) + 0.05 * sin(p.x * 6.0);
	float coal = 0.55 * ink(abs(p.y - ridge) - 0.004, w + 0.002);
	coal = max(coal, 0.55 * ink(abs(length(p - vec2(1.38, 1.12)) - 0.13) - 0.004, w + 0.002));
	coal = max(coal, 0.55 * ink(abs(p.x - 0.72 - 0.20 * sin(p.y * 5.0) * (0.8 - p.y)) - 0.004, w + 0.002) * step(p.y, ridge));
	vec2 g = abs(fract(p / 0.25 + 0.5) - 0.5) * 0.25;
	coal = max(coal, 0.30 * ink(min(g.x, g.y) - 0.0016, w));
	vec3 c = p.y < ridge ? mix(GREEN * 1.2, LEAF * 1.1, smoothstep(0.1, 0.7, p.y)) : mix(vec3(0.72, 0.46, 0.26), BONE, smoothstep(0.7, 1.4, p.y));
	c = mix(c, BONE * 0.95, step(p.y, ridge) * ink(abs(p.x - 0.72 - 0.20 * sin(p.y * 5.0) * (0.8 - p.y)) - 0.05 * (1.1 - p.y), w));
	float upto = 0.66 + 0.10 * sin(p.y * 11.0) + 0.16 * (vn(vec2(p.y * 38.0, 2.0)) - 0.5) - 0.24 * p.y;
	float done = step(p.x, upto);
	return vec4(mix(SOOT * 1.4, c, done), max(done, coal));
}

void fragment() {
	int which = int(floor(UV.x));
	vec2 u = vec2(UV.x - float(which), UV.y);
	vec2 p = u * size;
	float w = 0.0012 + 0.6 * max(length(dFdx(p)), length(dFdy(p)));
	vec2 q = p + 0.010 * (vec2(vn(p * 8.0), vn(p * 8.0 + 31.0)) - 0.5) + 0.004 * (vec2(vn(p * 34.0), vn(p * 34.0 + 17.0)) - 0.5);
	vec3 c = BONE;
	float a = 1.0;
	switch (which) {
		case 0: c = clouds(q, w); break;
		case 1: c = sea(q, w); break;
		case 2: c = hills(q, w); break;
		case 3: c = stars(q, w); break;
		case 4: c = barley(q, w); break;
		case 5: c = birds(q, w); break;
		case 6: c = road(q, w); break;
		case 7: c = rain(q, w); break;
		case 8: c = door_(q, w); break;
		case 9: c = fruit(q, w); break;
		case 10: { vec4 k = begun(q, w); c = k.rgb; a = k.a; break; }
		default: c = washing(q, w); break;
	}
	float l = dot(texture(alb, p / 1.7 + 0.13 * float(which)).rgb, vec3(0.3333));
	float dry = fbm(p * vec2(4.0, 46.0) + 9.0 * float(which));
	c = mix(c, c * 0.72 + vec3(0.17, 0.145, 0.11), 0.42 * smoothstep(0.58, 0.80, dry));
	c *= 0.80 + 0.36 * fbm(p * 5.0 + 3.0 * float(which));
	c *= 0.72 + 0.42 * l;
	float d = min(min(p.x, size.x - p.x), min(p.y, size.y - p.y)) + 0.090 * (vn(p * 3.3 + 4.0 * float(which)) - 0.5) + 0.034 * (vn(p * 15.0 + 9.0) - 0.5) + 0.018 * (vn(p * 52.0) - 0.5);
	ALBEDO = c;
	ALPHA = min(a * 1.2, smoothstep(0.070 - w, 0.070 + w, d));
	NORMAL_MAP = texture(nrm, p / 1.7 + 0.13 * float(which)).rgb;
	NORMAL_MAP_DEPTH = 0.35;
	ROUGHNESS = 0.94;
	SPECULAR = 0.2;
}
