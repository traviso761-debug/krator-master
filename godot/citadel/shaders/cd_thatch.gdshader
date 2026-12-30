shader_type spatial;
render_mode cull_back;
// GRASS THATCH that has been rained on, or has only been looked at for thirty years: combed stalks, each its own grey. UV in metres, u across the stalks, v along them
uniform vec3 pale = vec3(0.235, 0.205, 0.150);
uniform vec3 dark = vec3(0.060, 0.048, 0.034);
uniform float bundle = 0.115;
uniform float hump = 1.0;              // how round the bundles are
float h1(float n) { return fract(sin(mod(n, 4096.0) * 12.9898) * 43758.5453); }
vec2 h2(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.xx + a.yz) * a.zy) * 2.0 - 1.0; }
float gn(vec2 q) {
	vec2 i = floor(q), f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y);
}
float stalks(vec2 q) { return gn(vec2(q.x * 170.0 + 2.5 * gn(q * vec2(9.0, 3.0)), q.y * 3.4)) + 0.55 * gn(vec2(q.x * 390.0, q.y * 5.0) + 7.0); }
void fragment() {
	vec2 q = UV;
	float px = max(length(dFdx(q)), length(dFdy(q)));
	float close = 1.0 - smoothstep(0.0015, 0.008, px);
	float a = stalks(q) * close;
	float b = q.x / bundle + 0.35 * gn(q * vec2(6.0, 2.0));
	float r = h2(vec2(floor(b), floor(q.y * 0.9))).x;
	float arch_ = cos((fract(b) - 0.5) * 3.14159);
	float k = clamp(0.50 + 0.75 * a + 0.16 * r + 0.30 * gn(q * vec2(3.0, 1.1)) - 0.22 * hump * (1.0 - arch_), 0.0, 1.0);
	ALBEDO = mix(dark, pale, k);
	float e = 0.0008;
	float sx = (stalks(q + vec2(e, 0.0)) - stalks(q - vec2(e, 0.0))) * close;
	NORMAL_MAP = normalize(vec3(clamp(-sx * 0.9, -0.8, 0.8) + 0.30 * hump * sin((fract(b) - 0.5) * 3.14159), 0.0, 1.0)) * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = 1.0;
	ROUGHNESS = 0.95;
	SPECULAR = 0.10;
}
