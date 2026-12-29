shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// GOLD DUST SPRINKLED INTO WET CINNABAR LACQUER (cd_cups_given.gd): seven ranges of mountains behind one another round a whole room, clouds over them, and the roads by which
// chairs have come. Every range has its crest drawn with a line; below it the dust thins out, so that each stands in the mist of the one before. UV: metres along the wall
// (`start` puts it where this wall begins, going round to the right) and up it. It closes on itself after `round_` metres.
uniform float start = 0.0;
uniform float round_ = 68.0;
uniform float foot = 0.53;
uniform vec3 lac : source_color = vec3(0.42, 0.17, 0.15);
uniform vec3 old : source_color = vec3(0.25, 0.09, 0.08);
uniform vec3 gold : source_color = vec3(0.86, 0.66, 0.36);
uniform float road[18];
uniform int roads = 0;
const int R = 7;
float h1(vec2 q) { vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.x + a.y) * a.z); }
vec3 h3(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yxz + 33.33); return fract((a.xxy + a.yzz) * a.zyx); }
float pn(float x, float cells, float seed) {
	float i = floor(x), f = x - i;
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(h1(vec2(mod(i, cells), seed)), h1(vec2(mod(i + 1.0, cells), seed)), f);
}
float crest(int j, float s) {
	float k = float(j);
	float cells = 13.0 + k * 6.0;
	float x = s / round_ * cells;
	float a = 1.0 - abs(pn(x, cells, 17.0 * k + 1.0) * 2.0 - 1.0);
	float b = 1.0 - abs(pn(x * 2.0 + 0.4 * a, cells * 2.0, 17.0 * k + 2.0) * 2.0 - 1.0);
	float c = pn(x * 5.0, cells * 5.0, 17.0 * k + 3.0);
	float d = pn(x * 14.0, cells * 14.0, 17.0 * k + 4.0);
	return 0.70 + 0.50 * k - 0.012 * k * k + (1.00 - 0.09 * k) * (0.56 * a * a + 0.26 * b * a + 0.12 * c + 0.05 * d);
}
float bend(float t, float id) {      // a road goes from side to side, less and less the further off it is
	float a = mix(0.66, 0.035, pow(t, 0.50));
	float w = 14.5 * pow(t, 0.62) + id * 2.1;
	return a * (sin(w) - sin(id * 2.1) * max(0.0, 1.0 - t * 7.0));
}
// a flake here and there, none quite in the middle of its place and no two of a size; the closer they lie the broader they are, until they touch
float flakes(vec2 p, float a, float px, float d, float salt) {
	vec2 q = p / a;
	vec2 i = mod(floor(q) + salt, 4096.0);
	vec3 h = h3(i + 5.0);
	float r = mix(0.33, 0.74, d) * (0.84 + 0.32 * h.z);
	float on = step(1.0 - d / clamp(3.14159 * r * r, 0.05, 1.0), h1(i));
	float w = 0.05 + 0.6 * px / a;
	return on * (1.0 - smoothstep(r - w, r + w, length(fract(q) - 0.5 - (h.xy - 0.5) * 0.36 * (1.0 - d))));
}
// gold is in grains: near by as fine as it was sprinkled, from further off no finer than an eye can tell, and from across the room a bloom on the lacquer
float grains(vec2 p, float px, float d) {
	float l = log2(max(0.0024, 2.4 * px) / 0.0024);
	float a = 0.0024 * exp2(floor(l));
	return mix(d, mix(flakes(p, a, px, d, 0.0), flakes(p, 2.0 * a, px, d, 17.0), fract(l)), mix(1.0, 0.07, smoothstep(0.0010, 0.0065, px)));
}
void fragment() {
	float s = mod(UV.x + start, round_);
	float y = -UV.y;
	float px = max(max(length(dFdx(UV)), length(dFdy(UV))), 1e-5);
	float dust = 0.035 + 0.13 * smoothstep(3.7, 5.0, y);
	float line = 0.0;
	// clouds over them: long, flat below, lobed above
	for (int i = 0; i < 3; i++) {
		float k = float(i);
		float n = 9.0 + 4.0 * k;
		float x = s / round_ * n;
		float yc = 4.02 + 0.33 * k + 0.12 * (pn(x, n, 90.0 + k) - 0.5);
		float fat = smoothstep(0.46, 0.80, pn(x, n, 70.0 + k));
		float lobe = 0.5 + 0.5 * sin(s / round_ * 6.2831853 * floor(n * 9.0) + 3.0 * pn(x * 3.0, n * 3.0, 60.0 + k));
		float up = fat * (0.10 + 0.11 * lobe);
		float in_ = min(yc + up - y, y - yc + 0.035 * fat);
		if (fat > 0.0 && in_ > 0.0) {
			dust = max(dust, 0.16 + 0.50 * exp(-in_ / 0.045));
			line = max(line, (1.0 - smoothstep(0.0032, 0.0032 + 1.2 * px, in_)) * min(1.0, 0.007 / px));
		}
	}
	// the ranges, the furthest first; each has its lit side and its dark one, parted by the ridges that come down from its tops
	float cs[R];
	for (int i = R - 1; i >= 0; i--) {
		float k = float(i);
		float c = crest(i, s);
		cs[i] = c;
		float below = c - y;
		float per = below / max(length(vec2(dFdx(below), dFdy(below))), 1e-6);      // (how far from the line, in picture points and square to it)
		float cover = clamp(per + 0.5, 0.0, 1.0);
		if (cover > 0.0) {
			below = max(below, 0.0);
			float cells = 13.0 + k * 6.0;
			float at = s / round_ * cells + below * (0.55 + 0.10 * k) * (pn(y * 2.3 + k * 5.0, 64.0, 31.0 + k) - 0.5) * 2.0;
			float n0 = pn(at, cells, 17.0 * k + 1.0);
			float n1 = pn(at + 0.05, cells, 17.0 * k + 1.0);
			float side = clamp((n0 - 0.5) * (n1 - n0) * 260.0, -1.0, 1.0);
			float n = floor(60.0 + k * 40.0);
			float rib = pn(s / round_ * n + below * (2.2 + k) * (h1(vec2(k, 5.0)) - 0.5) * 3.0, n, 40.0 + k);
			float d = 0.86 * exp(-below / ((0.13 + 0.035 * k) * (1.0 - 0.42 * side))) * (0.45 + 0.75 * rib) * (1.0 - 0.34 * side) + 0.022;
			float w = 0.0050 - 0.0004 * k;
			float hw = w / px;
			float ln = (1.0 - smoothstep(hw, hw + 1.1, per)) * min(1.0, 2.0 * hw + 0.10);
			dust = mix(dust, d, cover);
			line = mix(line, ln, cover);
		}
	}
	int j = R;
	float front = foot;
	for (int i = 0; i < R; i++) {
		if (y < cs[i]) { j = i; break; }
		front = max(front, cs[i]);
	}
	float over = y - front;
	// the nearest road
	float best = 99.0, id = 0.0;
	for (int i = 0; i < roads; i++) {
		float d = mod(s - road[i] + 0.5 * round_, round_) - 0.5 * round_;
		if (abs(d) < abs(best)) { best = d; id = float(i); }
	}
	float t = (y - foot) / 3.05;
	if (j < R && t < 1.0 && abs(best) < 1.2) {
		float c = bend(t, id);
		float slope = (bend(t + 0.002, id) - c) / (0.002 * 3.05);
		float d = abs(best - c) / sqrt(1.0 + slope * slope);
		float w = mix(0.080, 0.0048, pow(t, 0.42));
		float seen = j == 0 ? 1.0 : smoothstep(0.015, 0.11 * (1.15 - t), over);
		float e = max(0.0014, w * 0.11);
		float rim = 1.0 - smoothstep(e, e + 1.2 * px, abs(d - w));
		float in_ = 1.0 - smoothstep(w, w + 1.2 * px, d);
		dust = mix(dust, 0.74, in_ * seen);
		line = max(line, rim * seen * min(1.0, 2.5 * e / px));
	}
	float grain = grains(vec2(s, y), px, clamp(dust, 0.0, 1.0));
	vec2 q = vec2(s, y) / 0.0075;
	vec3 h = h3(floor(q));
	float flake = (1.0 - smoothstep(0.10 + 0.16 * h.z, 0.12 + 0.16 * h.z + px / 0.0075, length(fract(q) - 0.3 - 0.4 * h.xy))) * step(1.0 - dust * 0.55, h1(floor(q) + 91.0));
	flake *= 1.0 - smoothstep(0.35, 0.9, px / 0.0075);
	float m = clamp(max(max(grain, flake), line), 0.0, 1.0);
	float slow = pn(s / round_ * 23.0, 23.0, 7.0) * 0.6 + pn(y * 1.3 + 2.0 * pn(s / round_ * 41.0, 41.0, 8.0), 64.0, 9.0) * 0.4;
	vec3 c = mix(lac, old, 0.05 + 0.50 * smoothstep(0.35, 0.85, slow));
	ALBEDO = mix(c, gold * (0.86 + 0.28 * slow), m);
	METALLIC = 0.55 * m;
	ROUGHNESS = mix(0.17 + 0.05 * slow, 0.42, m);
	SPECULAR = 0.5;
}
