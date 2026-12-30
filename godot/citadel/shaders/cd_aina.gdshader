shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// MIRROR MOSAIC, as they lay it in halls of mirrors: glass silvered, cut into slivers and set in lime in a net of stars and crosses. A star is a low stone of sixteen faces with
// an eight-sided one on its top, a cross goes in where a star comes out, and no sliver lies quite as it was meant to; so one never sees oneself in it, but the room in ten
// thousand pieces, every door's colour and every flame. A few slivers are of coloured glass, a few have gone blind. UV in metres.
// It must glitter: next to a sliver full of window lies one that has only the dark of the dome in it. So they lean a good deal, and from afar, where a sliver is smaller than what
// the eye tells apart, whole stars and then whole panels of them lean as one (evened out, the wall was grey stone).
uniform float unit = 0.34;               // from star to star
uniform float tilt = 0.34;
uniform float loose = 0.34;              // how much no two lie alike
uniform vec3 silver = vec3(0.78, 0.80, 0.785);
uniform vec3 lime = vec3(0.60, 0.55, 0.45);
uniform vec3 gem_a = vec3(0.02, 0.055, 0.32);
uniform vec3 gem_b = vec3(0.30, 0.008, 0.02);
uniform vec3 gem_c = vec3(0.01, 0.16, 0.085);
uniform vec3 gem_d = vec3(0.42, 0.20, 0.02);
uniform float seam = 0.0007;             // half a joint's width, metres
uniform float ridge = 0.0017;            // ... and of the ridge of lime round a star

float h1(vec2 p) { vec3 q = fract(vec3(mod(p, 1024.0).xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float n2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y);
}
// how far from the nearest of n lines through the middle, the first at angle 0; k: which sector
float spokes(vec2 p, float n, out float k) {
	float w = TAU / n;
	float a = atan(p.y, p.x) / w;
	k = floor(a);
	float f = a - k;
	return length(p) * sin(min(f, 1.0 - f) * w);
}

void fragment() {
	const float A = 0.35355;
	vec2 p = UV / unit + 64.0;
	float px = max(length(dFdx(UV)), length(dFdy(UV))) + 1e-6;      // metres
	vec2 c = floor(p);
	vec2 f = p - c - 0.5;
	vec2 g = abs(f);
	float oct = max(max(g.x, g.y), (g.x + g.y) * 0.70711);
	float star = min(max(g.x, g.y), (g.x + g.y) * 0.70711) - A;
	vec2 id = c;
	vec2 n = vec2(0.0);
	float d;            // to the nearest joint, in units
	float rid = abs(star);
	float gem = 0.0;
	float k;
	if (star < 0.0) {
		if (oct < 0.062) {
			gem = 1.0;
			id += 0.31;
			d = 0.062 - oct;
			rid = min(rid, 0.062 - oct);
		} else if (oct < 0.205) {
			vec2 q = mat2(vec2(cos(0.3926991), sin(0.3926991)), vec2(-sin(0.3926991), cos(0.3926991))) * f;
			d = min(min(0.205 - oct, oct - 0.062), spokes(q, 8.0, k));
			float a = (k + 0.5) * TAU / 8.0 - 0.3926991;
			n = vec2(cos(a), sin(a)) * tilt * 0.45;
			id += vec2(0.07 * k, 0.53);
		} else {
			d = min(oct - 0.205, spokes(f, 16.0, k));
			float a = (k + 0.5) * TAU / 16.0;
			n = vec2(cos(a), sin(a)) * tilt;
			id += vec2(0.043 * k, 0.77);
		}
	} else {
		vec2 e = f - (step(vec2(0.0), f) - 0.5);      // from the cross's middle
		id = c + step(vec2(0.0), f) + 500.0;
		float m = abs(e.x) + abs(e.y);
		if (m < 0.105) {
			gem = step(0.60, h1(id + 3.0));
			d = (0.105 - m) * 0.70711;
			n = vec2(0.0);
			id += 0.31;
			rid = min(rid, d);
		} else {
			d = min((m - 0.105) * 0.70711, spokes(e, 8.0, k));
			float a = (k + 0.5) * TAU / 8.0;
			n = -vec2(cos(a), sin(a)) * tilt * 0.75;
			id += vec2(0.057 * k, 0.41);
		}
	}
	d = min(d, abs(star)) * unit;
	rid *= unit;
	float h = h1(id * 7.3 + 1.0);
	n += (vec2(h1(id * 3.1 + 11.0), h1(id * 5.7 + 23.0)) - 0.5) * loose;
	float far = smoothstep(0.010, 0.026, px);      // from afar the slivers are smaller than what the eye tells apart
	if (far > 0.0) {                               // (then every star and every cross leans as one, and from farther still panels of them, always some four points of the picture wide)
		float l = max(0.0, log2(px * 4.0 / (unit * 0.75)));
		float l0 = floor(l);
		vec2 m = vec2(0.0);
		float hm = 0.0;
		for (int i = 0; i < 2; i++) {
			float s = exp2(l0 + float(i));
			vec2 q = s < 1.5 ? (star < 0.0 ? c : c + step(vec2(0.0), f) + 500.0) : floor(p / s) + 37.0 * (l0 + float(i));
			float by = i == 0 ? 1.0 - (l - l0) : l - l0;
			m += (vec2(h1(q + 3.0), h1(q * 1.7 + 29.0)) - 0.5) * by;
			hm += h1(q * 2.3 + 71.0) * by;
		}
		n = mix(n, m * 0.62, far);
		h = mix(h, hm, far);
		gem *= 1.0 - far;
	}
	float ln = max((1.0 - smoothstep(seam, seam + px, d)) * min(1.0, 2.0 * seam / px), (1.0 - smoothstep(ridge, ridge + px, rid)) * min(1.0, 2.0 * ridge / px));
	float old = smoothstep(0.60, 0.86, n2(UV * 1.3 + 7.0) * 0.7 + n2(UV * 5.1) * 0.3);
	float blind = step(0.965, h) * (1.0 - gem) * (1.0 - far);
	vec3 col = silver * mix(0.62, 1.12, h) * mix(vec3(1.0), vec3(0.86, 0.82, 0.70), old);
	float pick = h1(id + 91.0);
	vec3 glass = pick < 0.34 ? gem_a : (pick < 0.58 ? gem_b : (pick < 0.82 ? gem_c : gem_d));
	col = mix(col, glass * 1.6, gem * 0.92);
	col = mix(col, vec3(0.16, 0.15, 0.13), blind * 0.8);
	ALBEDO = mix(col, lime, ln);
	METALLIC = (1.0 - ln) * mix(0.90, 0.55, max(gem, blind));
	ROUGHNESS = mix(mix(0.035, 0.20, old * 0.6 + blind) + 0.07 * far, 0.85, ln);
	SPECULAR = 0.5;
	NORMAL_MAP = vec3(n * (1.0 - ln), 1.0) * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = 1.0;
}
