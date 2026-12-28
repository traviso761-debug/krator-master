shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx, depth_draw_never, shadows_disabled;
// WHAT A TREE'S FRUIT LEAVES ON STONES (cd_mulberry.gd): laid over the floor with the floor's own picture. Old juice, violet and brown, thick under the crown and thinner towards its edge,
// in splashes, in smears where somebody has trodden, and worn away again where everybody goes. UV as the floor's; `at`: the middle of the tree (x, z) and how far its crown went (z), and
// from where on there is floor (w).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.5;
uniform float tile = 2.4;
uniform vec3 tint : source_color = vec3(0.40, 0.38, 0.35);
uniform vec3 juice : source_color = vec3(0.30, 0.13, 0.27);
uniform float sat = 0.8;
uniform float nscale = 0.8;
uniform vec4 at = vec4(0.0, 0.0, 4.0, 1.0);
uniform vec4 way[8];
uniform int ways = 0;
varying vec3 p0;
const vec3 L = vec3(0.2126, 0.7152, 0.0722);
void vertex() { p0 = VERTEX; }
vec3 h3(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yxz + 33.33); return fract((a.xxy + a.yzz) * a.zyx); }
float vn(vec2 q) {
	vec2 i = floor(q), f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h3(i).x, h3(i + vec2(1, 0)).x, u.x), mix(h3(i + vec2(0, 1)).x, h3(i + vec2(1, 1)).x, u.x), u.y);
}
float drops(vec2 p, float cell, float share, float px) {
	vec2 q = p / cell;
	vec2 i = floor(q);
	float m = 0.0;
	for (int a = -1; a <= 1; a++) for (int b = -1; b <= 1; b++) {
		vec2 c = i + vec2(float(a), float(b));
		vec3 r = h3(c + cell * 700.0);
		if (r.z > share) { continue; }
		vec2 d = q - c - 0.15 - 0.7 * r.xy;
		float an = atan(d.y, d.x);
		float w = (0.16 + 0.30 * fract(r.x * 7.3)) * (1.0 + 0.22 * sin(an * 5.0 + r.y * 20.0) + 0.14 * sin(an * 11.0 + r.x * 31.0));
		float e = max(0.06, px / cell);
		m = max(m, (1.0 - smoothstep(w - e, w + e, length(d))) * (0.45 + 0.55 * fract(r.y * 9.1)));
	}
	return m;
}
void fragment() {
	vec2 uv = UV / tile;
	vec3 c = texture(alb, uv).rgb;
	float l = dot(c, L) / mean_l;
	vec3 t = mix(vec3(l), c / mean_l, sat) * tint;
	vec2 p = p0.xz;
	float px = max(length(dFdx(p)), length(dFdy(p)));
	float r = length(p - at.xy) / at.z + 0.30 * (vn(p * 0.8 + 3.0) - 0.5) + 0.16 * (vn(p * 2.3) - 0.5);
	float under = 1.0 - smoothstep(0.42, 1.0, r);
	float d = 1e3;
	for (int n = 0; n < ways; n++) {
		vec2 a = way[n].xy, b = way[n].zw - way[n].xy;
		vec2 e = p - a;
		d = min(d, length(e - b * clamp(dot(e, b) / max(1e-4, dot(b, b)), 0.0, 1.0)));
	}
	float foot = exp(-pow(d / 0.55, 2.0));
	float m = drops(p, 0.13, 0.80 * under, px) * 0.85;
	m = max(m, drops(p + 31.0, 0.36, 0.62 * under, px) * 0.70);
	m = max(m, under * under * smoothstep(0.42, 0.75, vn(p * 5.0) * 0.6 + vn(p * 17.0) * 0.4 + 0.25 * under) * 0.62);
	m *= 1.0 - 0.72 * foot;
	m *= mix(0.72, 1.12, clamp(1.6 - l, 0.0, 1.0));                // (most of it is left where the stone is hollow)
	ALBEDO = mix(t, t * juice * 2.6, clamp(m, 0.0, 1.0));
	ROUGHNESS = 0.80 - 0.15 * m;
	SPECULAR = 0.28;
	NORMAL_MAP = texture(nrm, uv).rgb;
	NORMAL_MAP_DEPTH = nscale;
	ALPHA = clamp(m * 1.4, 0.0, 1.0);
}
