shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// AGATE, SAWN INTO LEAVES AND OPENED LIKE A BOOK: every leaf the mirror of its neighbour, a lamp behind them all. UV in metres; leaf: a leaf's width and height.
uniform vec2 leaf = vec2(1.6, 3.2);
uniform float bands = 7.0;
uniform float lamp = 0.8;                // how strong the light behind the stone is
uniform float seed = 0.0;
uniform vec3 c0 = vec3(0.30, 0.045, 0.010);
uniform vec3 c1 = vec3(0.86, 0.30, 0.05);
uniform vec3 c2 = vec3(1.0, 0.72, 0.36);
uniform vec3 c3 = vec3(0.90, 0.86, 0.78);

vec2 h2(vec2 p) { p = mod(p, 4096.0); vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.xx + q.yz) * q.zy) * 2.0 - 1.0; }
float gn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y);
}
void fragment() {
	float i = floor(UV.x / leaf.x);
	float u = UV.x - i * leaf.x;
	if (mod(i, 2.0) > 0.5) { u = leaf.x - u; }
	float pair = floor(i * 0.5);
	vec2 p = vec2(u, UV.y) + vec2(seed * 7.0 + pair * 0.35, 0.0);      // (each pair was sawn a finger deeper into the block than the last)
	vec2 w = vec2(gn(p * 0.9 + 3.0), gn(p * 0.9 + 11.0)) * 0.75 + vec2(gn(p * 2.6), gn(p * 2.6 + 5.0)) * 0.14;
	vec2 q = p + w;
	// two hearts in a leaf, and the rings that grew round them
	vec2 a = vec2(seed * 7.0 + 0.10, leaf.y * 0.63), b = vec2(seed * 7.0 + 0.95, leaf.y * 0.24);
	float da = length((q - a) * vec2(1.0, 0.72)), db = length((q - b) * vec2(1.0, 0.86)) * 1.12;
	float k = 5.0;
	float d = -log(exp(-k * da) + exp(-k * db)) / k + 0.06 * gn(q * 1.7 + 20.0);
	float r = d * bands;
	float n = floor(r);
	float f = fract(r);
	float fine = 0.5 + 0.5 * sin(r * 37.0 + 5.0 * gn(vec2(n, 3.0)));
	float t = fract(sin(n * 12.9898 + seed) * 43758.5453);
	vec3 c = mix(c0, c1, smoothstep(0.0, 0.42, t));
	c = mix(c, c2, smoothstep(0.42, 0.74, t));
	c = mix(c, c3, smoothstep(0.80, 0.95, t));
	c = mix(c, c * 0.55 + c2 * 0.35, 0.5 * fine * smoothstep(0.0, 0.3, f));
	c *= 0.72 + 0.28 * smoothstep(0.0, 0.10, f) * smoothstep(1.0, 0.86, f) + 0.10 * gn(q * 9.0);
	float quartz = 1.0 - smoothstep(0.14, 0.30, min(da, db));      // the crystal in the middle
	vec2 cell = floor(q * 42.0);
	c = mix(c, vec3(0.92, 0.88, 0.95) * (0.55 + 0.6 * abs(h2(cell).x)), quartz);
	float joint = min(min(u, leaf.x - u), min(fract(UV.y / leaf.y), 1.0 - fract(UV.y / leaf.y)) * leaf.y);
	float line = smoothstep(0.002, 0.006, joint);
	ALBEDO = c * 0.42 * mix(0.25, 1.0, line);
	EMISSION = c * c * lamp * mix(0.2, 1.0, line) * (0.80 + 0.35 * gn(p * 0.45 + 40.0));
	ROUGHNESS = 0.07;
	SPECULAR = 0.5;
}
