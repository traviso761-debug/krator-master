shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx, depth_draw_never;
// WATER THAT HAS BEEN SPILT ON STONES: laid over the dry floor with the floor's own picture, so that nothing but the wet is seen to end. It goes farther along the joints than over the
// stones, stands in the hollows, and round about lies what has splashed. UV as the floor's (metres); `at` the middle of it (x, z of the zone) and how far it goes both ways.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.5;
uniform float tile = 2.4;
uniform vec3 tint : source_color = vec3(0.40, 0.38, 0.35);
uniform float sat = 0.8;
uniform float nscale = 0.8;
uniform vec4 at = vec4(0.0, 0.0, 1.0, 1.0);
uniform float ragged = 0.55;
uniform float water = 0.45;
varying vec3 p0;
const vec3 L = vec3(0.2126, 0.7152, 0.0722);
void vertex() { p0 = VERTEX; }
vec2 h2(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.xx + a.yz) * a.zy); }
float vn(vec2 q) {
	vec2 i = floor(q), f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h2(i).x, h2(i + vec2(1, 0)).x, u.x), mix(h2(i + vec2(0, 1)).x, h2(i + vec2(1, 1)).x, u.x), u.y);
}
void fragment() {
	vec2 uv = UV / tile;
	vec3 c = texture(alb, uv).rgb;
	float l = dot(c, L) / mean_l;
	vec3 t = mix(vec3(l), c / mean_l, sat) * tint;
	vec2 d = (p0.xz - at.xy) / at.zw;
	float r = length(d) + ragged * (0.62 * vn(p0.xz * 1.1 + 3.0) + 0.38 * vn(p0.xz * 3.7 + 11.0) - 0.5) + 0.16 * (clamp(l, 0.0, 1.7) - 0.9);
	float a = 1.0 - smoothstep(0.80, 0.95, r);
	// what has splashed
	vec2 q = p0.xz * 8.0;
	vec2 i = floor(q);
	vec2 o = h2(i);
	float drop = 1.0 - smoothstep(0.7, 1.0, length(fract(q) - 0.5 - (o - 0.5) * 0.4) / (0.10 + 0.24 * o.x * o.y));
	a = max(a, 0.72 * drop * step(o.y * 0.55 + 0.80, 1.72 - 0.62 * length(d)) * (1.0 - smoothstep(1.15, 1.55, length(d))));
	float low = 0.62 * vn(p0.xz * 0.9 + 5.0) + 0.38 * vn(p0.xz * 2.6 + 17.0);
	float pool = smoothstep(0.02, 0.22, (low - 1.0 + water) * 3.2 + (1.0 - clamp(l, 0.0, 1.6)) * 0.85) * (1.0 - smoothstep(0.55, 0.85, r));
	ALBEDO = t * mix(0.56, 0.38, pool);
	float apart = drop * step(0.95, r);      // (a drop by itself has soaked in: it is dark, and does not shine)
	ROUGHNESS = mix(mix(0.24, 0.035, pool), 0.62, apart);
	SPECULAR = mix(0.55, 0.2, apart);
	NORMAL_MAP = mix(texture(nrm, uv).rgb, vec3(0.5, 0.5, 1.0), pool * 0.96);
	NORMAL_MAP_DEPTH = nscale;
	ALPHA = a;
}
