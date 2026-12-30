shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// INDIGO, and how much of it. UV in metres, in blocks of ten: x a number of the vat's own (its stains, its way round), y how strong it is (0: water that has only
// been looked at by it; `most`: the mother vat, which has never been empty); within a block, from the vat's middle.
// mode 0: the liquor, yellow-green as long as no air has touched it, under a skin that is blue and has copper in it; 1: the lime about the vat and what has been spilt
// on it over the years; 2: wool that has been in it (v along the strand).
uniform int mode = 0;
uniform float r = 0.635;
uniform float most = 44.0;
uniform sampler2D grain : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
const vec3 DIP = vec3(0.0105, 0.0400, 0.2550);      // what one full dip leaves of the light

vec2 h2(vec2 p) { p = mod(p, 4096.0); vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.xx + q.yz) * q.zy) * 2.0 - 1.0; }
float gn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y);
}
vec3 dip(vec3 on, float k) { return on * pow(DIP, vec3(k)); }

void fragment() {
	vec2 b = floor((UV + 5.0) / 10.0);
	vec2 p = UV - b * 10.0;
	float s = clamp(b.y / most, 0.0, 1.0);
	float k = mix(0.05, 1.12, pow(s, 0.80));
	float id = b.x * 7.0 + b.y * 3.0 + 1.0;
	if (mode == 0) {
		float d = length(p) / r;
		float way = mod(id, 2.0) < 1.0 ? 1.0 : -1.0;
		float a = way * ((1.0 - d) * (3.4 + 2.6 * fract(id * 0.37)) + TIME * 0.030 * (1.4 - d));
		vec2 q = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * p;
		float m = gn(q * vec2(3.2, 7.0) + id * 3.1) + 0.5 * gn(q * vec2(7.0, 13.0) + id * 1.7);
		float skin = smoothstep(-0.22, 0.16, m) * smoothstep(0.02, 0.35, s + 0.15);
		vec3 under = mix(vec3(0.190, 0.185, 0.115), vec3(0.030, 0.036, 0.012), sqrt(s));
		vec3 over = dip(vec3(0.42, 0.42, 0.40), k * 0.92) + vec3(0.040, 0.018, 0.010) * s * smoothstep(0.10, 0.50, m);
		vec3 c = mix(under, over, skin);
		float froth = smoothstep(0.80, 0.99, d + 0.16 * gn(p * 9.0 + id)) + 0.8 * smoothstep(0.26, 0.40, gn(q * 5.0 + id * 2.0)) * smoothstep(0.45, 0.95, d);
		c = mix(c, dip(vec3(0.40), k * 0.55), clamp(froth, 0.0, 1.0) * 0.8);
		vec2 e = vec2(0.02, 0.0);
		vec2 g = vec2(gn((p + e.xy) * 5.0 + TIME * 0.10) - gn(p * 5.0 + TIME * 0.10), gn((p + e.yx) * 5.0 + TIME * 0.10) - gn(p * 5.0 + TIME * 0.10)) / e.x;
		NORMAL_MAP = vec3(clamp(0.5 - g * 0.014, 0.0, 1.0), 1.0);
		ALBEDO = c;
		ROUGHNESS = mix(0.10, 0.6, clamp(froth, 0.0, 1.0));
		SPECULAR = 0.30;
	} else if (mode == 1) {
		float d = length(p);
		float t = texture(grain, p * 0.42 + id * 0.137).r;
		vec3 lime = vec3(0.44, 0.39, 0.31) * (0.62 + 0.55 * t);
		float n = gn(p * 2.6 + id * 5.0) + 0.6 * gn(p * 7.0 + id) + 0.3 * gn(p * 19.0);
		float run = smoothstep(1.06, 0.62, d + 0.34 * n);                                      // (thick at the rim, in tongues outward)
		float round_ = atan(p.y, p.x) * 11.0 + id * 3.0;                                        // (and where it has gone over the rim, down the side of it in threads)
		run = max(run, smoothstep(0.10, 0.34, gn(vec2(round_, d * 0.7)) + 0.4 * gn(vec2(round_ * 2.7, d * 1.6)) - 0.42 * max(0.0, d - 0.95)) * smoothstep(1.75, 0.90, d));
		float drops = smoothstep(0.40, 0.47, gn(p * 27.0 + id * 9.0) + 0.08 * t) * smoothstep(1.5, 0.7, d);
		float w = clamp(max(run * (0.60 + 0.40 * t), drops * 0.6), 0.0, 1.0);
		vec3 c = lime * mix(1.0, 0.72, smoothstep(-0.2, 0.5, gn(p * 1.3 + id)));               // (and trodden)
		ALBEDO = mix(c, dip(c * 1.15, k * 0.80 + 0.10) + vec3(0.004, 0.006, 0.012), w);
		ROUGHNESS = mix(0.88, 0.50, run * s);
		SPECULAR = 0.28;
	} else {
		float f = gn(vec2(p.x * 90.0, p.y * 7.0) + id) + 0.6 * gn(vec2(p.x * 210.0, p.y * 16.0));
		ALBEDO = dip(vec3(0.56, 0.50, 0.40), k * 1.02) * (0.80 + 0.42 * f);
		NORMAL_MAP = vec3(clamp(0.5 + f * 0.30, 0.0, 1.0), 0.5, 1.0);
		ROUGHNESS = 0.92;
		SPECULAR = 0.12;
	}
}
