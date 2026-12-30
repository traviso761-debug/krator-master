shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_back, shadows_disabled, fog_disabled, ambient_light_disabled;
// SOOT: what a lamp has written on the wall behind it in a hundred years, and (halo) the light it throws there now. UV in metres, the flame at (0, 0), v downwards.
// Every one is a little different: a multimesh's own number, or the place it stands at.
uniform vec3 warm = vec3(1.0, 0.60, 0.27);
uniform float halo = 0.0;
uniform float soot = 0.86;
uniform float rise = 1.55;       // how high it has got
uniform float wide = 0.17;       // half its width up there
varying flat float own;
float h1(float n) { return fract(sin(mod(n, 4096.0) * 12.9898 + 4.1) * 43758.5453); }
vec2 h2(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.xx + a.yz) * a.zy) * 2.0 - 1.0; }
float gn(vec2 q) {
	vec2 i = floor(q), f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y);
}
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	own = h1(float(INSTANCE_ID % 4096) + floor(fract(o.x * 0.37 + o.z * 0.71) * 977.0));
}
void fragment() {
	vec2 p = vec2(UV.x, -UV.y);
	float t = clamp(p.y / (rise * (0.80 + 0.40 * h1(own * 91.0))), 0.0, 1.0);
	float mid = 0.16 * t * gn(vec2(p.y * 1.7, own * 57.0)) + 0.05 * t * gn(vec2(p.y * 6.0, own * 23.0 + 5.0));
	float w = mix(0.020, wide, pow(t, 0.80)) * (0.85 + 0.5 * gn(vec2(p.y * 3.1, own * 31.0 + 11.0)));
	float x = (p.x - mid) / max(w, 0.004);
	float lick = 0.80 + 0.55 * gn(vec2(p.x * 11.0 + own * 9.0, p.y * 2.2)) + 0.30 * gn(vec2(p.x * 34.0, p.y * 5.0 + own * 40.0));
	float a = exp(-x * x) * lick * smoothstep(0.0, 0.07, p.y) * pow(1.0 - t, 0.75);
	a = clamp(a * soot * (0.75 + 0.5 * h1(own * 13.0)), 0.0, 0.94);
	float d2 = dot(p, p);
	float h = 1.0 / (1.0 + d2 / 0.018) * smoothstep(0.62, 0.05, sqrt(d2));
	h *= 1.0 - 0.7 * a;
	ALBEDO = warm * h * halo + vec3(0.011, 0.0085, 0.0065) * a;
	ALPHA = a;
}
