shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A CEILING OF LITTLE MIRRORS (cd_sultan_ante.gd). Each is as round as a saucer and has a belly, and so there is the whole room in it, very small: the five windows, their light on the
// white floor, and in the evening the one candle. What is in them is worked out and not looked up: from the eye to the glass, from there on into the room, and what that way meets.
// Between them white plaster in low relief, six mirrors like petals round every one, and gilt lines. In the zone's own axes; it looks straight down.
uniform sampler2D fives : source_color, filter_linear_mipmap, repeat_disable;
uniform float pitch = 0.36;
uniform vec2 first = vec2(-11.16, -21.3);       // the first one's middle
uniform vec2 many = vec2(63.0, 26.0);           // in a row, and how many rows
uniform vec3 lo = vec3(-12.0, 0.0, -22.0);
uniform vec3 hi = vec3(12.0, 5.6, -13.0);
uniform vec4 win = vec4(-8.4, 4.2, 1.5, 2.7);   // the first window's middle, from one to the next, how wide, how high
uniform float sill = 1.25;
uniform vec4 litter = vec4(-5.1, -18.6, 1.42, 1.08);
uniform vec3 candle = vec3(5.6, 0.86, -17.3);
uniform vec3 to = vec3(0.0, 1.0, 0.0);          // the way to the sun, and its light (cd_zone.gd sun_at)
uniform vec3 col = vec3(0.0);
uniform float on[5];
uniform float day = 1.0;
uniform float eve = 0.0;
uniform vec3 white : source_color = vec3(0.70, 0.67, 0.61);
uniform vec3 gold : source_color = vec3(0.86, 0.66, 0.36);
uniform vec3 felt : source_color = vec3(0.74, 0.71, 0.65);
uniform vec3 silk : source_color = vec3(0.10, 0.28, 0.36);
uniform float share = 1.0;
varying vec3 p0;
varying flat vec3 eye;
void vertex() {
	p0 = VERTEX;
	eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
}
float h1(vec2 q) { vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.x + a.y) * a.z); }
vec2 h2(vec2 q) { vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.xx + a.yz) * a.zy); }
vec3 glass(vec3 w, float lod, bool sun) {
	float j = clamp(floor((w.x - win.x) / win.y + 0.5), 0.0, 4.0);
	vec2 q = vec2((w.x - win.x - j * win.y) / win.z, (w.y - sill) / win.w);
	float half_ = 0.47 * sqrt(max(0.0, 1.0 - pow(max(0.0, (q.y - 0.60) / 0.40), 2.4)));
	float in_ = smoothstep(0.0, 0.05, half_ - abs(q.x)) * step(0.0, q.y) * step(q.y, 1.0);
	vec3 c = textureLod(fives, vec2((j + clamp(q.x + 0.5, 0.07, 0.93)) / 5.0, 1.0 - clamp(q.y, 0.02, 0.98)), lod).rgb;
	return pow(c, vec3(1.35)) * in_ * (sun ? on[int(j)] : 1.0);
}
vec3 room(vec3 p, vec3 r, float lod) {
	vec3 t3 = (mix(lo, hi, step(0.0, r)) - p) / (r + vec3(1e-5) * (step(0.0, r) * 2.0 - 1.0));
	float t = min(t3.x, min(t3.y, t3.z));
	vec3 h = p + r * t;
	vec3 lit = vec3(1.0, 1.02, 1.05) * (0.30 * day) + vec3(1.0, 0.62, 0.30) * eve * 0.12;
	if (t >= t3.y - 1e-4) {
		vec3 c = lit * 1.25;
		// under each window its colour, as the sky sends it
		float j = clamp(floor((h.x - win.x) / win.y + 0.5), 0.0, 4.0);
		vec2 q = vec2((h.x - win.x - j * win.y) / 1.7, (h.z - lo.z - 1.6) / 2.2);
		c += textureLod(fives, vec2((j + 0.5) / 5.0, 0.5), 6.0).rgb * day * 1.1 * exp(-dot(q, q));
		if (to.z < -0.02 && to.y > 0.02) {
			vec3 w = h + to * ((h.z - lo.z) / -to.z);
			c += glass(w, lod, true) * col * 9.0;
		}
		c += vec3(1.0, 0.60, 0.28) * eve * 1.1 / (0.9 + dot(h - candle, h - candle));
		c *= felt;
		vec2 l = abs(h.xz - litter.xy) - litter.zw;
		if (max(l.x, l.y) < 0.0) c = lit * vec3(0.05, 0.042, 0.036);
		return c;
	}
	if (t >= t3.z - 1e-4 && r.z < 0.0) {
		vec3 g = glass(h, lod, false);
		return (h.y < 0.95 ? vec3(0.05, 0.02, 0.012) : silk) * lit + g * day * 2.3;
	}
	return (h.y < 0.95 ? vec3(0.05, 0.02, 0.012) : (h.y > 4.2 ? vec3(0.02) : silk)) * lit * 1.4;
}
const float R = 0.118;       // the ball each is blown from
void fragment() {
	vec2 q = p0.xz;
	float px = max(length(dFdx(q)), length(dFdy(q)));
	vec2 cell = vec2(pitch, pitch * 1.7320508);
	vec2 a = floor((q - first) / cell + 0.5);
	vec2 b = floor((q - first) / cell);
	vec2 ca = first + a * cell, cb = first + (b + 0.5) * cell;
	bool odd = dot(q - cb, q - cb) < dot(q - ca, q - ca);
	vec2 c = odd ? cb : ca;
	float col_ = odd ? b.x : a.x, row = odd ? b.y * 2.0 + 1.0 : a.y * 2.0;
	bool is = row > -0.5 && row < many.y - 0.5 && col_ > -0.5 && col_ < many.x - (odd ? 1.5 : 0.5);
	vec2 d = q - c;
	float r = length(d);
	vec3 n = vec3(0.0, -1.0, 0.0);
	float m = 0.0, gilt = 0.0, high = 0.0;
	vec2 id = vec2(col_, row);
	float aa = px * 0.75 + 1e-5;
	if (is) {
		const float A = 0.094;
		m = 1.0 - smoothstep(A - aa, A + aa, r);
		vec2 k = d / R;
		n = normalize(vec3(k.x, -sqrt(max(0.05, 1.0 - dot(k, k))), k.y));
		gilt = (1.0 - m) * (1.0 - smoothstep(A + 0.010 - aa, A + 0.010 + aa, r));
		// the petals
		float th = atan(d.y, d.x);
		float s = floor(th / 1.0471976 + 0.5) * 1.0471976;
		vec2 e = vec2(cos(s), sin(s));
		vec2 l = vec2(dot(d, e), dot(d, vec2(-e.y, e.x)));
		float along = (l.x - 0.140) / 0.036;
		float w = 0.021 * (1.0 - along * along) - abs(l.y);
		float pet = abs(along) < 1.0 ? smoothstep(-aa, aa, w) : 0.0;
		float rim = abs(along) < 1.14 ? smoothstep(-aa, aa, 0.0265 * (1.0 - along * along / 1.30) - abs(l.y)) * (1.0 - pet) : 0.0;
		if (r > A + 0.010 && pet > 0.0) {
			vec2 j = (h2(id + vec2(s * 3.0, 7.0)) - 0.5) * 0.10;
			n = normalize(vec3(e.x * 0.20 + j.x, -1.0, e.y * 0.20 + j.y));
			m = max(m, pet);
		}
		gilt = max(gilt, rim * step(A + 0.010, r));
		high = smoothstep(0.180, 0.165, r);
	}
	vec3 v = normalize(p0 - eye);
	vec3 refl = vec3(0.0);
	float far = smoothstep(0.012, 0.040, px);
	if (m > 0.001) {
		vec3 rr = reflect(v, n);
		if (rr.y > -0.02) rr = normalize(vec3(rr.x, -0.02, rr.z));
		refl = room(p0, rr, 2.0 + 3.0 * far) * 0.86;
		// the flame: a point, and never less of it than one can see
		if (eve > 0.01) {
			vec3 k = candle + vec3(0.004 * sin(TIME * 7.3), 0.006 * sin(TIME * 5.1), 0.0) - p0;
			float along = dot(k, rr);
			float off = length(k - rr * along);
			float foot = px * 2.0 / R * max(along, 0.1);
			float sz = max(0.040, 0.80 * foot);
			float g = along > 0.0 ? exp(-off * off / (sz * sz)) : 0.0;
			refl += vec3(1.0, 0.62, 0.26) * g * 60.0 * eve * clamp(0.040 / sz * 6.0, 0.22, 1.0);
		}
	}
	float slow = h1(floor(q * 3.0));
	vec3 pl = white * (0.92 + 0.10 * high);
	ALBEDO = mix(mix(pl, gold, gilt), vec3(0.0), m);
	EMISSION = refl * m * share;
	METALLIC = 0.75 * gilt * (1.0 - m);
	ROUGHNESS = mix(0.85, 0.32, gilt);
	SPECULAR = 0.4 * (1.0 - m);
}
