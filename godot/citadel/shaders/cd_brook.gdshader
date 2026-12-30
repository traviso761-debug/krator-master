shader_type spatial;
render_mode cull_back, depth_draw_opaque, diffuse_burley, specular_schlick_ggx;
// CLEAR WATER a hand or two deep, over a bed that is really there: what lies under it is looked at through its ripples (the kitchens' brook, cd_z_kitchen.gd). It runs
// along `flow`, metres a second in the zone's x and z. Light gathered by the ripples goes over the bed in threads.
uniform sampler2D seen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform vec2 flow = vec2(0.5, 0.0);
uniform float rip = 1.0;
uniform float bend = 0.020;
uniform float thread = 0.55;
uniform vec3 body = vec3(0.80, 0.93, 0.90);
varying vec3 at;

vec2 h2(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.xx + a.yz) * a.zy) * 2.0 - 1.0; }
float gn(vec2 q) {
	vec2 i = floor(q), f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y);
}
float high(vec2 p, float t) {      // (long along the stream, short across it)
	vec2 d = normalize(flow + vec2(1e-5));
	vec2 q = vec2(dot(p, d), dot(p, vec2(-d.y, d.x)));
	float s = length(flow);
	return gn(vec2(q.x * 5.0 - t * s * 3.4, q.y * 15.0)) + 0.55 * gn(vec2(q.x * 11.0 - t * s * 9.0, q.y * 24.0 + 7.0)) + 0.35 * gn(vec2(q.x * 21.0 - t * s * 19.0, q.y * 37.0 + 3.0));
}
void vertex() { at = VERTEX; }
void fragment() {
	float t = mod(TIME, 512.0);
	float e = 0.004;
	float h = high(at.xz, t);
	vec2 g = vec2(high(at.xz + vec2(e, 0.0), t) - h, high(at.xz + vec2(0.0, e), t) - h) / e * 0.0065 * rip;
	vec3 n = normalize(vec3(-g.x, 1.0, -g.y));
	NORMAL = normalize((VIEW_MATRIX * vec4(mat3(MODEL_MATRIX) * n, 0.0)).xyz);
	float far = max(length(VERTEX), 0.4);
	vec3 under = texture(seen, SCREEN_UV + NORMAL.xy * 0.0 + vec2(g.x, -g.y) * bend * 6.0 / far).rgb;
	float f = 0.02 + 0.98 * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 5.0);
	float c = 1.0 - abs(gn(at.xz * vec2(9.0, 9.0) + g * 2.2 - normalize(flow + vec2(1e-5)) * t * 0.30)) * 3.2;
	float w = pow(clamp(c, 0.0, 1.0), 3.0);
	ALBEDO = vec3(0.0);
	EMISSION = under * body * (1.0 + thread * (w - 0.22)) * (1.0 - f);
	ROUGHNESS = 0.05;
	SPECULAR = 0.5;
}
