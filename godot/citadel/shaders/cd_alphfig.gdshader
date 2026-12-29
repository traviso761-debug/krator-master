shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, diffuse_burley, specular_schlick_ggx;
// What stands on the painted ground of the Long Passage (cd_alph.gdshader): trees, beasts, houses, people, all from one sheet (tools/make_mural.py), one laid over the other as they were
// painted. They have the same wall under them, so where the lime has come off they have come off with it, and where sleeves go by they are thin; and they stand in the light of the place
// where they are: morning at one end, evening in the woods, and at the other end hardly any. What is gold in the picture is leaf (c8a054), and so is the one blue that is used for nothing
// else (acc4dc): that is silver.
uniform sampler2D pic : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.6;
uniform vec3 wash[8];                          // the light that they stand in
uniform float from = -61.0;
uniform float upto = 61.0;
uniform float mid = 0.1;
uniform vec3 gold = vec3(0.60, 0.37, 0.115);
uniform vec3 silver = vec3(0.62, 0.64, 0.64);
uniform vec2 rub = vec2(1.42, 1.64);
varying vec3 at;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float n2(vec2 p) {
	p += 300.0;
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y);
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

void vertex() { at = VERTEX; }

void fragment() {
	vec4 p = texture(pic, UV);
	float t = clamp((at.x - from) / (upto - from), 0.0, 1.0);
	float ti = clamp(t * 7.0, 0.0, 6.999);
	int i = int(floor(ti));
	float bank = at.z < mid ? 1.0 : 5.0;
	vec2 q = vec2(at.x + bank * 13.0, at.y);
	float lap = clamp(dot(texture(alb, q / 2.3).rgb, vec3(0.2126, 0.7152, 0.0722)) / mean_l, 0.4, 1.5);
	float brush = 0.55 * n2(q * vec2(9.0, 34.0)) + 0.45 * n2(q * vec2(23.0, 90.0) + 7.0);
	float au = smoothstep(0.17, 0.05, distance(p.rgb, vec3(0.578, 0.352, 0.089)));
	float ag = smoothstep(0.17, 0.06, distance(p.rgb, vec3(0.413, 0.552, 0.716)));
	vec3 c = p.rgb * mix(wash[i], wash[i + 1], ti - float(i)) * mix(0.90, 1.08, brush);
	float leaf = max(au, ag);
	float tarn = smoothstep(0.35, 0.85, n2(q * 13.0));
	c = mix(c, gold * mix(1.0, 0.62, tarn), au);
	c = mix(c, silver * mix(vec3(1.0), vec3(0.42, 0.36, 0.28), tarn), ag);
	// as cd_alph.gdshader has it: what the day has taken, what candles leave, where the paint has gone in scales, where sleeves go by
	float px = max(length(dFdx(at.xy)), length(dFdy(at.xy))) + 1e-6;
	float fine = smoothstep(0.016, 0.005, px);
	float l_ = dot(c, vec3(0.2126, 0.7152, 0.0722));
	float gone_by = (1.0 - smoothstep(0.015, 0.26, t)) * mix(0.86, 0.55, smoothstep(0.02, 0.10, l_) * smoothstep(0.55, 0.20, l_)) * (1.0 - 0.75 * leaf) * smoothstep(0.004, 0.040, l_);
	gone_by *= mix(0.80, 1.08, n2(q * vec2(0.7, 1.1) + 90.0));
	c = mix(c, vec3(0.50, 0.44, 0.35) * (0.50 + 1.15 * sqrt(l_)), gone_by);
	c = mix(c, c * vec3(1.02, 0.94, 0.80), 0.55);
	float flake = 0.60 * n2(q * 1.45 + 60.0) + 0.28 * n2(q * 5.1 + 8.0) + 0.12 * n2(q * 17.0 + 2.0);
	flake = max(flake, 0.90 - 0.62 * length((at.xy - vec2(-26.62, 2.86)) * vec2(1.0, 1.25)) - 0.30 * n2(q * 6.0 + 3.0) - 0.10 * n2(q * 17.0) - (at.z > mid ? 0.0 : 9.0));      // (over a certain house by the harbour steps)
	float hold = 0.772 + 0.040 * smoothstep(0.55, 0.85, t);
	float gone = leafing(q + 0.010 * vec2(n2(q * 40.0), n2(q * 40.0 + 9.0)), 0.021, smoothstep(hold - 0.075, hold + 0.004, flake), px).x;
	gone = max(gone, leafing(q + 5.0, 0.0072, 0.55 * smoothstep(hold - 0.13, hold - 0.02, flake), px).x * fine);
	float worn = smoothstep(rub.y + 0.28, rub.y - 0.10, at.y) * (0.20 + 0.80 * n2(q * vec2(1.3, 3.0) + 33.0)) * 0.40;
	worn *= smoothstep(0.42, 0.80, 0.5 * n2(q * vec2(9.0, 120.0)) + 0.5 * n2(q * vec2(60.0, 260.0)) + 0.8 * worn);
	ALBEDO = c * mix(0.80, 1.10, lap);
	ALPHA = p.a * (1.0 - clamp(gone * 0.96 + worn, 0.0, 1.0));
	METALLIC = leaf * 0.86;
	ROUGHNESS = mix(0.78, 0.34, leaf);
	SPECULAR = 0.28;
	NORMAL_MAP = texture(nrm, q / 2.3).xyz;
	NORMAL_MAP_DEPTH = mix(0.42, 0.16, leaf);
}
