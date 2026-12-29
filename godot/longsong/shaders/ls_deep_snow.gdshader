shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE GLASS AT THE FOOT OF THE SHAFT (ls_z_deep.gd), among the Strange. Down here the sand no longer falls: it comes down as snow does, each grain by itself and in no hurry. UV in
// metres: along the glass, and down from its head.
uniform vec3 glow = vec3(0.86, 0.93, 0.95);
uniform float energy = 1.0;
uniform float high = 1.6;
uniform float slow = 1.0;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }

void fragment() {
	vec2 m = UV;
	float px = max(fwidth(m.x), fwidth(m.y)) + 1e-5;
	float mist = 0.55 + 0.45 * vn(vec2(m.x * 0.7, m.y * 0.9 - TIME * 0.05 * slow)) * vn(vec2(m.x * 1.9 + 4.0, m.y * 1.6 - TIME * 0.08 * slow));
	float up = clamp(m.y / high, 0.0, 1.0);
	float body = mist * mix(0.42, 1.0, up * up);                      // it lies thickest where it has got to
	float grains = 0.0;
	for (float i = 0.0; i < 5.0; i++) {
		float cell = 0.050 + 0.026 * i;
		float v = (0.070 + 0.034 * i) * slow;
		vec2 p = vec2(m.x + 0.012 * sin(TIME * 0.35 + m.y * 3.0 + i * 1.9), m.y - TIME * v) / cell + i * 17.3;
		vec2 c = floor(p);
		vec2 f = (fract(p) - 0.5 - (vec2(h1(c + 0.3), h1(c + 7.7)) - 0.5) * 0.7) * cell;
		float rad = 0.0016 + 0.0024 * h1(c + 3.1);
		float on = step(0.34, h1(c + 11.0));
		float near = clamp(0.5 - (length(f) - rad) / max(px, 0.0009), 0.0, 1.0);
		float thin = rad * rad * 3.14 / (cell * cell);
		grains += on * mix(near, thin, smoothstep(0.002, 0.010, px)) * (0.45 + 0.8 * h1(c + 5.0));
	}
	vec3 e = glow * (0.34 * body + 1.15 * grains) * energy;
	EMISSION = e;
	ALBEDO = vec3(0.05, 0.06, 0.06);
	ROUGHNESS = 0.10;
	SPECULAR = 0.5;
}
