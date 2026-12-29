shader_type spatial;
render_mode cull_back;
// THE SAND OF THE GARDEN OF DAYS (ls_z_garden.gd). It lies flat, and everything one sees on it is worked out here: a rake of nine teeth, two fingers apart, has gone once along
// the edge, then round all nine moons in one long loop after another, and last round each moon by itself, once, twice or three times. No two teeth are alike, and a hand held it.
// What the sun does in the furrows is worked out as well: a ridge as high as a thumb is broad throws a shadow over the next furrow as soon as the sun is low. Far off, where
// a furrow is finer than one can see, it is kept as what it does to the light: sand looks lighter to whoever has the sun behind them.
// `prints`: where the visitor has trodden (one cell of a hand's breadth and a half: x, z, which way, and 1 or 2 for the foot). `foot`: the one nobody has made.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D prints : filter_nearest, repeat_disable;
uniform vec3 mean_a = vec3(0.5);
uniform vec3 tint = vec3(0.560, 0.505, 0.420);
uniform vec3 org = vec3(0.0);
uniform vec4 edge_ = vec4(12.55, 9.0, 12.55, 8.55);      // how far it goes: east, north, west, south
uniform vec3 sun = vec3(0.0, 1.0, 0.0);                  // toward it; y under 0 at night
uniform vec4 foot = vec4(0.0, 3.3, 0.0, 0.0);            // x, z, which way (from north, eastward, in radians); w: whether it is there
uniform vec4 mine = vec4(0.0, 0.0, 0.0, 0.0);            // x, z of the moon somebody has just raked round; z: whether they have; w: how badly
varying vec3 lp;
varying vec3 wn;                                        // (it is heaped a little against each moon)
varying float lit_;                                     // (from fragment() to light(): how much of the sun gets down between the ridges)

const float PITCH = 0.06;
const float PASS = 0.54;
const float HIGH = 0.0145;
const vec2 GRID = vec2(10.0, 6.6);
const float HEM = 1.345;
const float TIMES[9] = { 1.0, 2.0, 3.0, 2.0, 3.0, 1.0, 2.0, 1.0, 2.0 };

void vertex() {
	lp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - org;
	wn = mat3(MODEL_MATRIX) * NORMAL;
}

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}

// where a place lies among the furrows: x: how far across them, in metres; y: whose (which moon, the loops, the edge); zw: which way is across
vec4 lay(vec2 p) {
	vec2 w = p + 0.055 * (vec2(vn(p * 0.55), vn(p * 0.55 + 31.0)) - 0.5) + 0.016 * (vec2(vn(p * 2.3 + 7.0), vn(p * 2.3 + 53.0)) - 0.5);
	vec2 i = clamp(round(p / GRID), vec2(-1.0), vec2(1.0));
	vec2 q = p - i * GRID;
	int c = int((i.x + 1.0) * 3.0 + i.y + 1.0);
	float r = length(q);
	float out_ = HEM + PASS * TIMES[c];
	if (r < out_) {
		vec2 o = w - i * GRID;
		if (mine.z > 0.5 && abs(mine.x - i.x) + abs(mine.y - i.y) < 0.5) {      // (somebody who has not done it before)
			o += mine.w * 0.11 * vec2(sin(atan(q.y, q.x) * 5.0 + 1.0), cos(atan(q.y, q.x) * 3.0));
		}
		float ro = length(o);
		return vec4(ro - HEM + 0.006, 10.0 + float(c), o / max(ro, 1e-3));
	}
	vec4 e = vec4(edge_.x - p.x, p.y + edge_.y, p.x + edge_.z, edge_.w - p.y);
	float b = min(min(e.x, e.z), min(e.y, e.w));
	if (b < PASS) {
		vec4 ew = vec4(edge_.x - w.x, w.y + edge_.y, w.x + edge_.z, edge_.w - w.y);
		if (b == e.x) { return vec4(ew.x, 1.0, -1.0, 0.0); }
		if (b == e.y) { return vec4(ew.y, 2.0, 0.0, 1.0); }
		if (b == e.z) { return vec4(ew.z, 3.0, 1.0, 0.0); }
		return vec4(ew.w, 4.0, 0.0, -1.0);
	}
	vec2 a = vec2(max(abs(w.x) - 3.7, 0.0) * sign(w.x), w.y);
	float ra = length(a);
	return vec4(ra, 5.0, a / max(ra, 1e-3));
}

// one tooth's furrow: 0 at its bottom, 1 on the ridge
float tooth(float u, float id) {
	float n = u / PITCH;
	float t = abs(fract(n) * 2.0 - 1.0);
	float a = 0.80 + 0.40 * h1(vec2(floor(n + 0.5), id));      // (a ridge belongs to the two furrows beside it)
	return (0.35 * t + 0.65 * t * t) * a;
}

// a sole, seen from above: how far outside it one is (below 0: on it). q: x to its right, y toward its toes
float sole(vec2 q, bool left_) {
	if (left_) { q.x = -q.x; }
	q.x += 0.010 * smoothstep(-0.10, 0.02, q.y);
	float w = mix(0.034, 0.049, smoothstep(-0.10, 0.06, q.y)) - 0.010 * exp(-pow((q.y + 0.025) / 0.03, 2.0));
	float y = clamp(q.y, -0.098, 0.088);
	return length(vec2(q.x, q.y - y)) - w;
}

float bare(vec2 q) {      // a left foot
	float d = length((q - vec2(-0.002, -0.094)) * vec2(1.0, 0.86)) - 0.0325;
	vec2 a = q - vec2(-0.014, -0.028);
	d = min(d, length(vec2(a.x, a.y - clamp(a.y, -0.07, 0.07))) - 0.0215 - 0.012 * smoothstep(0.0, 0.07, a.y));
	d = min(d, length((q - vec2(-0.004, 0.050)) * vec2(0.82, 1.0)) - 0.0345);
	d = min(d, length((q - vec2(0.022, 0.104)) * vec2(1.0, 0.80)) - 0.0145);
	d = min(d, length((q - vec2(0.000, 0.110)) * vec2(1.0, 0.80)) - 0.0100);
	d = min(d, length((q - vec2(-0.0165, 0.1035)) * vec2(1.0, 0.80)) - 0.0092);
	d = min(d, length((q - vec2(-0.0310, 0.0930)) * vec2(1.0, 0.82)) - 0.0088);
	d = min(d, length((q - vec2(-0.0430, 0.0790)) * vec2(1.0, 0.85)) - 0.0080);
	return d;
}

// what somebody's weight has done: x: how deep, y: how much of the furrows is left
vec2 trodden(vec2 p) {
	vec2 o = vec2(0.0, 1.0);
	vec2 s = (p + vec2(13.0, 9.0)) / 0.25;
	ivec2 i0 = ivec2(floor(s - 0.6));
	for (int j = 0; j < 4; j++) {
		ivec2 c = i0 + ivec2(j & 1, j >> 1);
		if (c.x < 0 || c.y < 0 || c.x > 103 || c.y > 71) { continue; }
		vec4 t = texelFetch(prints, c, 0);
		if (t.w < 0.5) { continue; }
		vec2 q = p - t.xy;
		vec2 f = vec2(sin(t.z), -cos(t.z));
		float d = sole(vec2(dot(q, vec2(-f.y, f.x)), dot(q, f)), t.w < 1.5);
		o.x += -0.022 * smoothstep(0.008, -0.010, d) + 0.007 * exp(-pow((d - 0.016) / 0.012, 2.0));
		o.y = min(o.y, smoothstep(0.004, 0.030, d));
	}
	if (foot.w > 0.5) {
		vec2 q = p - foot.xy;
		if (dot(q, q) < 0.09) {
			vec2 f = vec2(sin(foot.z), -cos(foot.z));
			float d = bare(vec2(dot(q, vec2(-f.y, f.x)), dot(q, f)));
			o.x += -0.011 * smoothstep(0.004, -0.005, d);      // (eleven millimetres; and it has not pushed anything up round it)
			o.y = min(o.y, smoothstep(-0.001, 0.003, d));
		}
	}
	return o;
}

// the one nobody has made: how far inside it a place is (0: outside), and how much of the sky it sees
vec2 inside(vec2 p) {
	vec2 q = p - foot.xy;
	if (foot.w < 0.5 || dot(q, q) > 0.09) { return vec2(0.0, 1.0); }
	vec2 f = vec2(sin(foot.z), -cos(foot.z));
	float d = bare(vec2(dot(q, vec2(-f.y, f.x)), dot(q, f)));
	float is_ = smoothstep(0.003, -0.003, d);
	return vec2(is_, 1.0 - is_ * 0.50 * exp(min(d, 0.0) / 0.011));
}

float height(vec2 p, vec4 l, float k) {
	vec2 t = trodden(p);
	float n = l.x / PASS;
	float lip = exp(-pow((fract(n + 0.5) - 0.5) * PASS / 0.016, 2.0)) * step(4.5, l.y) * 0.35;
	float h = (tooth(l.x, l.y) + lip) * HIGH * k * t.y;
	h += (vn(p * 31.0) - 0.5) * 0.0022 * k + (vn(p * 5.0) - 0.5) * 0.010;
	return h + t.x;
}

void light() {
	float s = LIGHT_IS_DIRECTIONAL ? lit_ : 1.0;
	DIFFUSE_LIGHT += clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION * s * LIGHT_COLOR / PI;
}

void fragment() {
	vec2 p = lp.xz;
	vec4 l = lay(p);
	vec2 g = l.zw;
	vec2 px = dFdx(p);
	vec2 py = dFdy(p);
	float fw = (abs(dot(px, g)) + abs(dot(py, g))) / PITCH;       // how many furrows go into one point of the picture
	float k = 1.0 - smoothstep(0.30, 0.72, fw);
	float w = max(length(px), length(py));
	float HS = clamp(w * 0.6, 0.0016, 0.012);
	vec2 qx = p + vec2(HS, 0.0);
	vec2 qz = p + vec2(0.0, HS);
	float h0 = height(p, l, k);
	vec2 dg = HS * g;
	float hx = height(qx, vec4(l.x + dg.x, l.yzw), k);
	float hz = height(qz, vec4(l.x + dg.y, l.yzw), k);
	vec2 sl = vec2(hx - h0, hz - h0) / HS;
	// the sun in the furrows: how far the next ridge toward it stands over this place
	vec3 s = normalize(sun);
	float up = max(s.y, 0.03);
	float sg = dot(s.xz, g) / up;
	float n = l.x / PITCH;
	float f = fract(n);
	float d = (sg > 0.0 ? 1.0 - f : f) * PITCH;
	float crest = HIGH * (0.80 + 0.40 * h1(vec2(sg > 0.0 ? ceil(n) : floor(n), l.y)));
	vec2 tr = trodden(p);
	float over_ = crest - d / max(abs(sg), 0.05) - tooth(l.x, l.y) * HIGH;
	float shade = smoothstep(-0.0006, 0.0022, over_) * tr.y;
	// and in a footprint
	float deep = clamp(-tr.x / 0.022, 0.0, 1.0);
	vec2 tq = trodden(p + s.xz / up * 0.010);
	shade = max(shade, smoothstep(0.004, 0.012, tq.x - tr.x - 0.002) * step(0.05, deep));
	float lit = 1.0 - 0.94 * shade * k;
	// far off: lighter where one sees the sides of them that the sun is on
	vec3 v = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz;
	float vg = dot(v.xz, g) / max(v.y, 0.05);
	float far_ = 0.72 * (sg / sqrt(1.0 + sg * sg)) * (vg / sqrt(1.0 + vg * vg)) * smoothstep(0.02, 0.10, s.y);
	lit *= 1.0 + far_ * (1.0 - k);
	// the sand
	vec3 c = mix(vec3(1.0), texture(alb, p / 1.35).rgb / mean_a, 0.42) * tint;
	float gn = 1.0 - smoothstep(0.0006, 0.0030, w);
	float dot_ = h1(floor(p * 620.0));
	c *= 1.0 + gn * ((dot_ - 0.5) * 0.34 - step(0.985, dot_) * 0.45);
	c *= mix(0.93, 1.06, vn(p * 0.31) * 0.6 + vn(p * 1.3) * 0.4);
	float pass_ = floor(l.x / PASS);
	// one way there and the other way back: that is what is left of it in the distance, and the lips between
	float ws = w / PASS;
	c *= 1.0 + (mod(pass_, 2.0) * 2.0 - 1.0) * mix(0.055, 0.016, k) * (1.0 - smoothstep(0.35, 1.0, ws));
	float lp_ = (fract(l.x / PASS + 0.5) - 0.5) * PASS;
	c *= 1.0 - 0.17 * exp(-lp_ * lp_ / 0.0014) * (1.0 - k) * step(4.5, l.y) * clamp(0.05 / max(w, 0.02), 0.0, 1.0);
	float ao = mix(1.0, mix(0.62, 1.10, clamp(tooth(l.x, l.y), 0.0, 1.0)), k * tr.y);
	ao *= 1.0 - 0.45 * deep;
	c *= 1.0 - 0.10 * deep;      // (it is a little damp underneath)
	vec2 one_ = inside(p);      // (and that foot was wet)
	ao *= one_.y;
	c *= mix(vec3(1.0), vec3(0.66, 0.63, 0.60), one_.x);
	vec3 nt = texture(nrm, p / 0.62).rgb * 2.0 - 1.0;
	sl -= vec2(nt.x, -nt.y) * 0.10 * gn;
	ALBEDO = clamp(c, 0.0, 1.0);
	ROUGHNESS = 0.96;
	SPECULAR = 0.12;
	lit_ = lit;
	AO = clamp(ao, 0.0, 1.0);
	AO_LIGHT_AFFECT = 0.0;
	vec3 n0 = normalize(wn);
	sl -= n0.xz / max(n0.y, 0.2);
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(-sl.x, 1.0, -sl.y)), 0.0)).xyz);
}
