shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A MAP, DRAWN BY HAND (the Map Makers; the North Desk's, which has been folded): contours in brown ink, every fifth one heavier, water ruled along its shore, a net of lines and a double
// frame. No names and no letters. On a panel (sanctum/sn_kit.gd): u's whole part is which sheet it is. blank: how wide the white is in the middle of it (0: none). folds: (across, down).
// pins: a line of holes, and the lamp behind them.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 mean_c = vec3(0.7);
uniform float grain = 3.2;              // how much country there is on it
uniform float aspect = 1.4;
uniform float blank = 0.0;
uniform vec2 folds = vec2(0.0);
uniform float pins = 0.0;
uniform vec3 paper = vec3(0.70, 0.62, 0.47);
uniform float lamp = 0.0;               // (it lies on glass with a light under it)

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y);
}
float land(vec2 p) {
	float v = 0.0, a = 0.5;
	for (int j = 0; j < 5; j++) { v += a * vn(p); p = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * p * 2.03 + 11.7; a *= 0.47; }
	return v;
}

void fragment() {
	float id = floor(UV.x);
	vec2 u = vec2(UV.x - id, UV.y);
	vec2 p = u * vec2(aspect, 1.0);
	vec2 px = vec2(length(vec2(dFdx(UV.x), dFdy(UV.x))) * aspect, length(vec2(dFdx(UV.y), dFdy(UV.y))));
	float w = max(px.x, px.y) + 1e-5;
	vec2 c = p * grain + vec2(h1(vec2(id, 3.0)), h1(vec2(id, 9.0))) * 60.0;
	float h = land(c);
	float g = max(length(vec2(dFdx(h), dFdy(h))), 1e-5);
	float sea = 0.43 + 0.04 * h1(vec2(id, 5.0));
	float ink = 0.0;
	float n = h * 38.0;
	float e = abs(fract(n + 0.5) - 0.5) / (g * 38.0);       // (in pixels)
	float heavy = step(abs(fract((floor(n + 0.5)) / 5.0)), 0.01);
	float fine = clamp(0.0016 / w, 0.0, 1.0);
	float dry = step(sea, h);
	ink = max(ink, dry * clamp(mix(0.6, 1.1, heavy) + 0.5 - e, 0.0, 1.0) * mix(0.45, 0.85, heavy) * mix(0.35, 1.0, clamp(1.0 / (g * 60.0), 0.0, 1.0)) * clamp(mix(0.0022, 0.0042, heavy) / w, 0.0, 1.0));
	float s = abs(h - sea) / g;                             // (in pixels; the pen was as wide as it was)
	ink = max(ink, clamp(max(0.0030 / w, 0.75) + 0.5 - s, 0.0, 1.0) * clamp(0.0060 / w, 0.30, 1.0));
	float wet = (1.0 - dry) * smoothstep(sea - 0.05, sea, h);
	float rule = abs(fract(p.y * 90.0) - 0.5) / 90.0;
	ink = max(ink, wet * clamp((0.0011 - rule) / w + 0.5, 0.0, 1.0) * 0.7 * fine);
	vec2 net = abs(fract(p * 5.0) - 0.5) / 5.0;
	ink = max(ink, clamp((0.0007 - min(net.x, net.y)) / w + 0.5, 0.0, 1.0) * 0.45 * clamp(0.0014 / w, 0.0, 1.0));
	vec2 b = min(u, 1.0 - u) * vec2(aspect, 1.0);
	float bd = min(b.x, b.y);
	float in_ = smoothstep(0.045, 0.047, bd);
	ink *= in_;
	ink = max(ink, clamp((0.0022 - abs(bd - 0.040)) / w + 0.5, 0.0, 1.0));
	ink = max(ink, clamp((0.0009 - abs(bd - 0.032)) / w + 0.5, 0.0, 1.0));
	vec3 t = texture(alb, p * 0.8 + id * 0.37).rgb / mean_c;
	vec3 base = paper * mix(vec3(1.0), t, 0.55) * (0.90 + 0.18 * h1(vec2(id, 1.0)));
	// washes, laid on thin: the water, and which country is whose
	base = mix(base, base * vec3(0.70, 0.84, 0.80), (1.0 - dry) * in_ * (0.62 + 0.38 * smoothstep(sea - 0.12, sea, h)));
	float who = vn(c * 0.62 + 31.0);
	vec3 wash = mix(vec3(1.05, 0.93, 0.74), vec3(0.88, 0.96, 0.78), smoothstep(0.46, 0.50, who));
	wash = mix(wash, vec3(1.04, 0.86, 0.76), smoothstep(0.62, 0.66, who));
	base = mix(base, base * wash, dry * in_ * (0.55 + 0.35 * smoothstep(sea + 0.05, sea, h)));
	if (blank > 0.0) {
		vec2 m = (u - vec2(0.52, 0.47)) * vec2(aspect, 1.0);
		float r = length(m) + 0.05 * (vn(p * 9.0) - 0.5) + 0.02 * (vn(p * 31.0) - 0.5);
		float white = 1.0 - smoothstep(blank, blank + 0.035, r);
		ink *= 1.0 - white;
		base = mix(base, vec3(0.86, 0.82, 0.73) * mix(vec3(1.0), t, 0.3), white);
	}
	if (folds.x > 0.0) {
		vec2 f = u * folds;
		vec2 fd = abs(fract(f + 0.5) - 0.5) / folds * vec2(aspect, 1.0);
		float cr = min(fd.x, fd.y);
		float worn = exp(-cr / 0.006) * smoothstep(0.02, 0.05, bd);
		base *= mix(1.0, 1.30, worn * 0.8);
		ink *= 1.0 - worn * 0.85;
		base *= 0.93 + 0.11 * mod(floor(f.x) + floor(f.y), 2.0);
	}
	vec3 col = mix(base, vec3(0.085, 0.048, 0.030), ink * 0.92);
	ALBEDO = col;
	vec3 em = col * lamp * vec3(1.0, 0.80, 0.52);
	if (pins > 0.5) {
		for (int j = 0; j < 14; j++) {
			float a = float(j) / 13.0;
			vec2 q = vec2(0.13 + 0.66 * a, 0.80 - 0.56 * a + 0.05 * sin(a * 7.0) + 0.012 * (h1(vec2(float(j), 2.0)) - 0.5)) * vec2(aspect, 1.0);
			float dd = length(p - q);
			em += vec3(1.0, 0.72, 0.36) * (3.4 * clamp((0.0050 - dd) / w + 0.5, 0.0, 1.0) + 0.30 * exp(-dd / 0.010));
		}
	}
	EMISSION = em;
	ROUGHNESS = 0.82;
	SPECULAR = 0.25;
}
