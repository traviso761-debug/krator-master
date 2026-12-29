shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE EIGHT ROUND PANES OF THE ORDER'S OWN (ls_z_deep.gd): crown glass, as it was spun, a thumb's breadth of green in it; behind it what comes down the shaft with the sand. And in
// each of them the sand: a hair, that is never quite still. UV in metres from the pane's middle, up is negative.
uniform vec3 glow = vec3(0.93, 0.97, 0.93);
uniform float energy = 1.0;
uniform float hw = 0.55;
uniform float sand = 0.55;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }

void fragment() {
	vec2 m = vec2(UV.x, -UV.y);
	float r = length(m) / hw;
	float a = atan(m.y, m.x);
	float spun = sin(r * 46.0 + 1.6 * sin(a * 2.0 + r * 3.0)) * 0.5 + 0.5;            // the rings it has from being spun
	float bull = exp(-r * r * 90.0);
	float q = m.x + 0.010 * sin(m.y * 2.1 + TIME * 0.6) + 0.010 * (spun - 0.5) * r;
	float line = exp(-q * q / (2.0 * 0.050 * 0.050)) * 0.6 + exp(-q * q / (2.0 * 0.014 * 0.014)) * 0.6;
	float run = 0.55 + 0.45 * vn(vec2(q * 30.0, m.y * 2.4 + TIME * 7.0));
	vec3 tone = mix(glow, vec3(0.72, 0.93, 0.80), 0.35 * r * r + 0.25 * bull);
	float e = (0.86 + 0.14 * spun) * (1.0 - 0.30 * r * r) * (1.0 - 0.35 * bull) * (1.0 - sand * line * run);
	EMISSION = tone * e * energy;
	ALBEDO = vec3(0.30, 0.34, 0.31);
	NORMAL = normalize(NORMAL + (TANGENT * cos(a) + BINORMAL * sin(a)) * (spun - 0.5) * 0.10);
	ROUGHNESS = 0.12;
	SPECULAR = 0.5;
}
