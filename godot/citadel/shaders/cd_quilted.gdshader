shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// WHITE FELT, WALL TO WALL (cd_sultan_ante.gd): quilted in lozenges with its own wool, and a little greyer along the ways that are walked every day and under what always stands in the same
// place. UV: metres of the plan.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.5;
uniform vec3 tint : source_color = vec3(0.8);
uniform vec3 worn : source_color = vec3(0.45, 0.42, 0.37);
uniform float tile = 1.1;
uniform float nscale = 0.8;
uniform vec2 loz = vec2(0.235, 0.140);      // a lozenge, along the room and across it
uniform vec4 way[6];                       // from, to: where it is walked
uniform int ways = 0;
uniform vec4 stands = vec4(0.0);           // the middle and the half sizes of what stands on it
float h1(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.x + a.y) * a.z); }
float vn(vec2 q) {
	vec2 i = floor(q), f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), u.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), u.x), u.y);
}
void fragment() {
	vec2 p = UV;
	float px = max(max(length(dFdx(p)), length(dFdy(p))), 1e-5);
	vec2 q = p + 0.010 * vec2(vn(p * 3.1), vn(p * 3.1 + 9.0));
	vec2 l = vec2(q.x / loz.x + q.y / loz.y, q.x / loz.x - q.y / loz.y) * 0.5;
	vec2 f = abs(fract(l) - 0.5);                          // (.5 on a seam)
	float len = loz.x * loz.y / length(loz);
	vec2 s = (0.5 - f) * len;                                // metres from the nearest seam, of each of the two kinds
	float seam = exp(-pow(min(s.x, s.y) / 0.011, 1.3));
	float stitch = 1.0 - smoothstep(0.0011, 0.0011 + 1.2 * px, min(s.x, s.y));
	stitch *= min(1.0, 0.003 / px) * step(0.42, fract((s.x < s.y ? l.y : l.x) * len / 0.016));
	float dirt = 0.0;
	for (int i = 0; i < ways; i++) {
		vec2 a = way[i].xy, b = way[i].zw - a;
		float t = clamp(dot(p - a, b) / dot(b, b), 0.0, 1.0);
		float d = length(p - a - b * t) + 0.35 * (vn(p * 1.7) - 0.5) + 0.12 * (vn(p * 6.1) - 0.5);
		dirt = max(dirt, 0.55 * smoothstep(0.78, 0.12, d));
	}
	if (stands.z > 0.0) {
		vec2 d = abs(p - stands.xy) - stands.zw;
		float e = length(max(d, 0.0)) + min(max(d.x, d.y), 0.0) + 0.25 * (vn(p * 2.3 + 5.0) - 0.5);
		dirt = max(dirt, 0.75 * smoothstep(0.42, -0.05, e));
	}
	dirt *= 0.55 + 0.6 * vn(p * 9.0);
	vec3 c = texture(alb, p / tile).rgb / max(mean_l, 0.02);
	c = mix(vec3(dot(c, vec3(0.2126, 0.7152, 0.0722))), c, 0.25);
	c = 1.0 + (c - 1.0) * 0.55;
	float cloud = vn(p * 0.55) * 0.6 + vn(p * 1.9 + 3.0) * 0.4;
	vec3 base = mix(tint, worn, clamp(dirt, 0.0, 1.0) * 0.46) * (0.93 + 0.12 * cloud);
	ALBEDO = c * base * (1.0 - 0.20 * seam) * (1.0 - 0.16 * stitch);
	// a cushion between the seams
	vec2 g = vec2(0.0);
	float lit = 1.0 - smoothstep(0.010, 0.030, px);
	vec2 e1 = normalize(vec2(1.0 / loz.x, 1.0 / loz.y)), e2 = normalize(vec2(1.0 / loz.x, -1.0 / loz.y));
	vec2 side = sign(fract(l) - 0.5);
	g += e1 * side.x * exp(-s.x / 0.030) * 0.62 + e2 * side.y * exp(-s.y / 0.030) * 0.62;
	vec3 nm = texture(nrm, p / tile).rgb * 2.0 - 1.0;
	NORMAL_MAP = normalize(vec3(nm.x * nscale * 0.5 + g.x * lit, nm.y * nscale * 0.5 - g.y * lit, 1.0)) * 0.5 + 0.5;
	ROUGHNESS = 0.96;
	SPECULAR = 0.08;
}
