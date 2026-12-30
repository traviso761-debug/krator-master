shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// WHAT THE ANCIENTS MADE THINGS OF: bone white, without a joint, a little translucent. A light inside it is seen through it: round each of the ring's
// sockets the stuff glows in the socket's colour. It was not made: it grew, and as a shell grows. Its rings go round it and close, one lip laid over the next, a hand
// apart, with eight fine lines from each to the ninth; a pit here and there. Where hands reach there is a band as wide as two of them that forty years have
// yellowed; and the edge of the empty socket is worn bright.
//   ring: `lamp` are the sockets' lamps in the ring's own axes (xyz) and how strong each is (w)
uniform vec3 bone = vec3(0.60, 0.565, 0.50);
uniform float rough = 0.34;
uniform vec4 lamp[9];
uniform vec3 hue[9];
uniform int count = 0;
uniform float deep = 0.42;            // how far light goes in it, metres
uniform float self_ = 0.010;          // it is never quite dark
uniform vec4 stain = vec4(0.0, -100.0, 0.0, 0.0);      // below y the black has touched it: over so many metres, so black
uniform float turns = 0.0;            // above 0: it is the ring, and grew along its thread, so many lines once round; 0: it grew along y
uniform float grown = 24.0;           // (then so many lines a metre)
uniform float girth = 8.7;            // (the ring's own radius)
uniform float hand = 0.0;             // how much its outer side has been pushed back by hand
uniform float nine_r = 0.0;           // the ninth's hole, from its middle to its three sides; 0: there is none
uniform vec3 nine_at = vec3(0.0);     // where that is, and its own axes: one of its sides looks along u
uniform vec3 nine_u = vec3(0.0, 0.0, -1.0);
uniform vec3 nine_v = vec3(0.0, 1.0, 0.0);
varying vec3 at;
varying vec3 an;

float h3(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float vn(vec3 p) {
	vec3 i = floor(p), f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

vec3 bump(vec3 p, vec3 n, float h) {
	vec3 dx = dFdx(p), dy = dFdy(p);
	vec3 r1 = cross(dy, n), r2 = cross(n, dx);
	float det = dot(dx, r1);
	vec3 b = abs(det) * n - sign(det) * (dFdx(h) * r1 + dFdy(h) * r2);
	float l = dot(b, b);
	return l > 1e-26 && l < 1e26 ? b * inversesqrt(l) : n;      // (nothing at all, or without end, where it is seen upon its edge: that has no direction)
}

void vertex() {
	at = VERTEX;
	an = NORMAL;
}

void fragment() {
	// (one sees into it: faint clouds, a hand deep)
	float cl = vn(at * 1.7) * 0.6 + vn(at * 5.1 + 7.0) * 0.4;
	vec3 c = bone * (0.90 + 0.16 * cl);
	float far = max(length(dFdx(at)), length(dFdy(at)));      // (metres to a pixel: what is finer than a few of them is left out)
	float ang = atan(-at.z, at.x);
	float run = turns > 0.0 ? ang / 6.2831853 * turns : at.y * grown;
	float g = run + (turns > 0.0 ? vn(at * 0.7) * 2.2 + vn(at * 2.6 + 3.0) * 0.45 : vn(at * 1.9) * 2.6 + vn(at * 6.1 + 3.0) * 0.8);
	float no = floor(g);
	float own = h3(vec3(turns > 0.0 ? mod(no, turns) : no, 3.0, 7.0));
	float fine = 1.0 - smoothstep(0.004, 0.018, far);
	float ln = smoothstep(0.50, 1.0, 1.0 - abs(fract(g) - 0.5) * 2.0) * (0.18 + 0.82 * own * own) * fine;
	float grain = turns > 0.0 ? 0.5 : vn(vec3(at.x * 64.0, at.z * 64.0, at.y * 2.6));      // (none along the ring: that is how wood looks)
	grain = mix(0.5, grain, 1.0 - smoothstep(0.003, 0.010, far));
	// the ring's lips: it widens a very little for a hand's breadth, and then the next one begins under it
	float lip = 0.0, step_ = 0.0;
	if (turns > 0.0) {
		float G = g / 9.0;
		float st = fract(G);
		float w = clamp(far * 3.6, 0.012, 0.30);
		lip = st * (1.0 - smoothstep(1.0 - w, 1.0, st));
		step_ = smoothstep(0.90, 1.0 - w, st) * (1.0 - smoothstep(1.0 - w * 0.5, 1.0, st)) * (1.0 - smoothstep(0.02, 0.07, far));
		float mine = h3(vec3(mod(floor(G), turns / 9.0), 11.0, 5.0));
		c *= mix(vec3(0.90, 0.92, 0.96), vec3(1.06, 1.03, 0.97), mine) * (0.95 + 0.07 * st);
	}
	vec3 q = floor(at * 14.0);
	vec3 pc = (q + 0.2 + 0.6 * vec3(h3(q), h3(q + 17.0), h3(q + 41.0))) / 14.0;
	float pr = 0.0035 + 0.0085 * h3(q + 71.0);
	float pit = (1.0 - smoothstep(pr * 0.4, pr, distance(at, pc))) * step(0.5, h3(q + 5.0)) * fine;
	float cr = turns > 0.0 ? 0.0 : (1.0 - smoothstep(0.0, 0.0035 + far * 1.2, abs(vn(at * 0.9 + 11.0) + 0.35 * vn(at * 3.3) - 0.72))) * smoothstep(0.50, 0.60, vn(at * 0.45 + 5.0)) * fine;
	c = mix(c, c * vec3(1.04, 0.93, 0.74), (turns > 0.0 ? 0.16 : 0.55) * smoothstep(0.35, 0.80, vn(at * 0.8 + 2.0)));
	c *= (1.0 - (turns > 0.0 ? 0.10 : 0.20) * ln) * (0.93 + 0.14 * grain) * (1.0 - (turns > 0.0 ? 0.40 : 0.62) * pit) * (1.0 - 0.60 * cr) * (1.0 - 0.34 * step_);
	float held = 0.0;
	if (hand > 0.0) {
		// (somebody who leans on it from the platform has his palms on the outer side of it, a little over the middle: a band two hands wide, and not all of that)
		float o = dot(normalize(an), normalize(vec3(at.x, 0.0, at.z)));
		held = hand * smoothstep(0.25, 0.60, o) * (1.0 - smoothstep(0.13, 0.21, abs(at.y - 0.10 + 0.05 * (vn(at * 1.7) - 0.5)))) * smoothstep(0.30, 0.66, vn(at * 2.6 + 9.0) * 0.6 + vn(at * 8.3) * 0.4 + 0.08);
		c = mix(c, c * vec3(0.80, 0.63, 0.41), held * 0.62);      // (as old ivory goes, and not as wood does)
	}
	// the empty one: a hand has gone round its edge every day
	float worn = 0.0;
	if (nine_r > 0.0) {
		vec3 q9 = at - nine_at;
		vec2 h = vec2(dot(q9, nine_u), dot(q9, nine_v));
		float tri = max(h.x, max(dot(h, vec2(-0.5, 0.8660254)), dot(h, vec2(-0.5, -0.8660254)))) - nine_r;
		worn = (1.0 - smoothstep(0.012, 0.050, tri)) * step(length(q9), 0.70);
		c = mix(c, vec3(0.86, 0.84, 0.79), worn);
	}
	NORMAL = bump(VERTEX, NORMAL, (-0.0016 * ln - 0.0032 * pit - 0.0014 * cr + 0.0007 * grain + 0.0020 * vn(at * 21.0) * fine) * (1.0 - worn) + 0.010 * vn(at * 3.1) + 0.0052 * lip);
	vec3 in_ = vec3(0.0);
	for (int j = 0; j < count; j++) {
		vec3 d = lamp[j].xyz - at;
		float l = length(d);
		in_ += hue[j] * lamp[j].w * exp(-max(0.0, l - 0.34) / deep) * (0.72 + 0.28 * cl);
	}
	if (stain.y > -90.0) {
		float k = smoothstep(stain.x + stain.y, stain.x, at.y + (vn(at * 3.0) - 0.5) * stain.y * 0.9 + (vn(vec3(at.x * 9.0, at.y * 0.8, at.z * 9.0)) - 0.5) * stain.y * 0.7);
		c = mix(c, vec3(0.004), k * stain.w);
	}
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	ALBEDO = c;
	ROUGHNESS = mix(mix((turns > 0.0 ? rough + 0.12 : rough) + 0.08 * cl + 0.16 * ln + 0.10 * (grain - 0.5), 0.30, held * 0.6), 0.13, worn);
	SPECULAR = mix(turns > 0.0 ? 0.38 : 0.5, 0.6, worn);
	EMISSION = in_ * (0.55 + 0.45 * f) + bone * self_ * (0.5 + f) + vec3(0.030, 0.028, 0.025) * worn;
}
