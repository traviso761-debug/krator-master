shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// WHAT THE DYERS HAVE TO DO WITH: ten dyes, five strengths of each. UV in metres, in blocks of ten: x the dye, y its strength (0 pale, 4 deep); within a block,
// from the vat's middle. mode 0: the dye in its vat, wound up by the pole that went round in it; 1: the lime about the vat, and what has been spilt on it over the
// years; 2: wool that has been in it (v along the strand).
uniform int mode = 0;
uniform float r = 0.635;
uniform sampler2D grain : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
const vec3 HUE[10] = vec3[](vec3(0.3515, 0.0116, 0.0116), vec3(0.4342, 0.006, 0.1022), vec3(0.7305, 0.1144, 0.0037), vec3(0.7454, 0.4125, 0.007), vec3(0.2122, 0.1946, 0.0116),
	vec3(0.0168, 0.1384, 0.0423), vec3(0.0033, 0.2542, 0.2789), vec3(0.006, 0.0212, 0.1441), vec3(0.0723, 0.0116, 0.1559), vec3(0.0561, 0.0176, 0.0048));
const vec3 WATER = vec3(0.42, 0.37, 0.29);

vec2 h2(vec2 p) { p = mod(p, 4096.0); vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.xx + q.yz) * q.zy) * 2.0 - 1.0; }
float gn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y);
}
vec3 dye(vec3 deep, float k) { return WATER * pow(max(deep, vec3(0.002)) / WATER, vec3(k)); }      // (so much of it dissolved)

void fragment() {
	vec2 b = floor((UV + 5.0) / 10.0);
	vec2 p = UV - b * 10.0;
	vec3 deep = HUE[clamp(int(b.x + 0.5), 0, 9)];
	float s = clamp(b.y / 4.0, 0.0, 1.0);
	float k = mix(0.42, 1.06, s);
	float id = b.x * 7.0 + b.y * 3.0 + 1.0;
	if (mode == 0) {
		float d = length(p) / r;
		float way = mod(id, 2.0) < 1.0 ? 1.0 : -1.0;
		float a = way * ((1.0 - d) * (3.4 + 2.6 * fract(id * 0.37)) + TIME * 0.045 * (1.4 - d));
		vec2 q = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * p;
		float m = gn(q * vec2(3.2, 7.0) + id * 3.1) + 0.5 * gn(q * vec2(7.0, 13.0) + id * 1.7);
		float skin = smoothstep(-0.16, 0.22, m);
		vec3 c = dye(deep, k * mix(0.62, 1.16, skin));
		float froth = smoothstep(0.80, 0.99, d + 0.16 * gn(p * 9.0 + id));
		c = mix(c, mix(dye(deep, k * 0.30), vec3(0.62), 0.25), froth * 0.75);
		vec2 e = vec2(0.02, 0.0);
		vec2 g = vec2(gn((p + e.xy) * 5.0 + TIME * 0.12) - gn(p * 5.0 + TIME * 0.12), gn((p + e.yx) * 5.0 + TIME * 0.12) - gn(p * 5.0 + TIME * 0.12)) / e.x;
		NORMAL_MAP = vec3(clamp(0.5 - g * 0.016, 0.0, 1.0), 1.0);
		ALBEDO = c;
		ROUGHNESS = mix(0.12, 0.6, froth);
		SPECULAR = 0.24;
	} else if (mode == 1) {
		float d = length(p);
		float t = texture(grain, p * 0.42 + id * 0.137).r;
		vec3 lime = vec3(0.66, 0.60, 0.50) * (0.72 + 0.45 * t);
		float n = gn(p * 2.6 + id * 5.0) + 0.6 * gn(p * 7.0 + id) + 0.3 * gn(p * 19.0);
		float run = smoothstep(0.98, 0.62, d + 0.34 * n);                                      // (thick at the rim, in tongues outward)
		float drops = smoothstep(0.40, 0.50, gn(p * 8.0 + id * 9.0) + 0.10 * t);
		float w = clamp(max(run * (0.55 + 0.45 * t), drops * 0.7), 0.0, 1.0);
		ALBEDO = mix(lime, dye(deep, 0.86) * (0.7 + 0.5 * t), w * 0.92);
		ROUGHNESS = mix(0.85, 0.45, run);
		SPECULAR = 0.3;
	} else {
		float f = gn(vec2(p.x * 90.0, p.y * 7.0) + id) + 0.6 * gn(vec2(p.x * 210.0, p.y * 16.0));
		ALBEDO = dye(deep, k * 1.05) * (0.80 + 0.42 * f);
		NORMAL_MAP = vec3(clamp(0.5 + f * 0.30, 0.0, 1.0), 0.5, 1.0);
		ROUGHNESS = 0.92;
		SPECULAR = 0.12;
	}
}
