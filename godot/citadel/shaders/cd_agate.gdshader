shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE GIANT, IN BLUE LACE AGATE (cd_council.gd): a ball of the stone turned hollow, as thin as a cup. Its belts lie level round it, milk on blue, torn along their edges and curled up where the
// stone was disturbed while it grew. By day it is a polished stone; when there is oil burning in it the blue lets the light through and the milk holds some of it back.
// UV as a lathe lays it: round it (metres at its widest), and minus the way down from its crown. `ball` is its radius.
uniform float ball = 0.42;
uniform vec3 deep : source_color = vec3(0.10, 0.20, 0.42);
uniform vec3 mid : source_color = vec3(0.34, 0.50, 0.70);
uniform vec3 milk : source_color = vec3(0.86, 0.88, 0.88);
uniform vec3 green : source_color = vec3(0.30, 0.56, 0.56);
uniform vec3 through : source_color = vec3(0.30, 0.58, 1.0);
uniform float energy = 1.5;
uniform float eve = 0.0;                   // whether it is lit (the zone says so)
float h13(vec3 q) { q = mod(q, 4096.0); q = fract(q * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec3 q) {
	vec3 i = floor(q), f = fract(q);
	vec3 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(mix(h13(i), h13(i + vec3(1, 0, 0)), u.x), mix(h13(i + vec3(0, 1, 0)), h13(i + vec3(1, 1, 0)), u.x), u.y),
		mix(mix(h13(i + vec3(0, 0, 1)), h13(i + vec3(1, 0, 1)), u.x), mix(h13(i + vec3(0, 1, 1)), h13(i + vec3(1, 1, 1)), u.x), u.y), u.z);
}
vec3 curl(vec3 d, vec3 s, float r0, float a) {      // the stone turned about a point of itself
	float r = distance(d, s);
	float t = a * exp(-r * r / (r0 * r0));
	return d * cos(t) + cross(s, d) * sin(t) + s * dot(s, d) * (1.0 - cos(t));
}
void fragment() {
	float th = clamp(-UV.y / ball, 0.0, PI);
	float ph = UV.x / ball;
	vec3 d = vec3(sin(th) * cos(ph), cos(th), sin(th) * sin(ph));
	vec3 q = curl(d, normalize(vec3(-0.62, -0.34, 0.70)), 0.22, 2.6);
	q = curl(q, normalize(vec3(0.75, -0.18, 0.62)), 0.12, 2.2);
	q = curl(q, normalize(vec3(0.30, 0.10, -0.95)), 0.20, -2.6);
	float y = q.y + 0.050 * (vn(q * vec3(3.0, 7.0, 3.0)) - 0.5) + 0.030 * (vn(q * vec3(7.0, 22.0, 7.0) + 9.0) - 0.5);
	float b = 0.46 * vn(vec3(0.0, y * 11.0 + 20.0, 0.0)) + 0.34 * vn(vec3(4.0, y * 31.0 + 40.0, 0.0)) + 0.20 * vn(vec3(2.0, y * 74.0 + 11.0, 0.0));
	float px = max(fwidth(y), 1e-4);
	float lace = 0.5 + 0.5 * sin(y * 190.0 + 5.0 * vn(q * 6.0));      // the fine lines all agate has
	lace = mix(lace, 0.5, smoothstep(0.008, 0.028, px));
	float tear = vn(q * vec3(11.0, 34.0, 11.0) + 3.0);
	float w = smoothstep(0.47, 0.60, b + 0.13 * (tear - 0.5) + 0.05 * (lace - 0.5));
	float dark = smoothstep(0.42, 0.24, b + 0.05 * (lace - 0.5));
	vec3 c = mix(mid, deep, dark);
	c = mix(c, green, 0.55 * smoothstep(0.62, 0.80, vn(vec3(7.0, y * 6.0 + 3.0, 0.0))));
	c = mix(c, milk, w * (0.72 + 0.28 * lace));
	c *= 0.93 + 0.14 * lace;
	ALBEDO = c * 0.30;      // (the day comes down close beside it: at its full white it was a lamp at noon)
	ROUGHNESS = 0.30;
	SPECULAR = 0.35;
	float fr = pow(clamp(dot(NORMAL, VIEW), 0.0, 1.0), 0.7);
	float fl = 1.0 + 0.030 * sin(TIME * 9.1) + 0.025 * sin(TIME * 5.3);
	vec3 t = mix(through * mix(1.0, 0.42, dark), vec3(0.66, 0.84, 1.0), w * 0.85);
	EMISSION = t * energy * eve * fl * mix(0.40, 1.0, fr) * (0.85 + 0.3 * lace);
}
