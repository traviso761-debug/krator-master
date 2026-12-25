shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back;
// WHERE FEET HAVE GONE: a thin polish over a floor that is not cut for it, so that the stone's own drawing goes on beneath and it has no edge.
// kind 0: a place where one stands; UV in metres from its middle, x the way they face, the two feet side by side in y.   kind 1: a path; UV.x 0..1 across it, UV.y along it
uniform int kind = 0;
uniform vec3 body = vec3(0.030, 0.0285, 0.027);
uniform float much = 0.62;
uniform float polish = 0.30;
uniform float apart = 0.12;

vec2 h2(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.xx + a.yz) * a.zy) * 2.0 - 1.0; }
float gn(vec2 q) {
	vec2 i = floor(q), f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y);
}
void fragment() {
	float a;
	vec2 q = UV;
	if (kind == 0) {
		float two = exp(-pow((abs(q.y) - apart) / 0.105, 2.0) - pow(q.x / 0.20, 2.0));
		a = max(two, 0.60 * exp(-dot(q, q) / 0.10));
		a *= 0.85 + 0.45 * gn(q * 9.0 + 5.0) + 0.30 * gn(q * 31.0);
	} else {
		float x = q.x * 2.0 - 1.0 + 0.30 * gn(vec2(q.y * 1.6, 3.7));
		a = exp(-x * x * 2.4) * (1.0 - smoothstep(0.72, 1.0, abs(q.x * 2.0 - 1.0)));
		a *= 0.80 + 0.55 * gn(vec2(q.x * 3.0, q.y * 5.0)) + 0.35 * gn(vec2(q.x * 11.0, q.y * 19.0));
	}
	ALBEDO = body;
	ROUGHNESS = clamp(polish + 0.25 * gn(q * 13.0 + 9.0), 0.12, 1.0);
	SPECULAR = 0.35;
	ALPHA = clamp(a * much, 0.0, 0.92);
}
