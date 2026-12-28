shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// A BILL ON ITS THREAD, hung on the Vizier's tree: a slip of paper with some lines in black and the last one in red. The part hangs down from its own origin; the
// wind turns each by itself. UV 0..1 across and down.
uniform vec3 paper : source_color = vec3(0.80, 0.755, 0.655);
uniform vec3 ink : source_color = vec3(0.115, 0.095, 0.08);
uniform vec3 red : source_color = vec3(0.42, 0.10, 0.075);
uniform float wind = 1.0;
varying flat float id;

float h1(vec2 q0) { vec3 q = fract(vec3(q0.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
void vertex() {
	vec3 w = MODEL_MATRIX[3].xyz;
	id = h1(vec2(float(INSTANCE_ID % 4096), 7.0));
	float t = TIME, k = id * TAU;
	float gust = 0.55 + 0.45 * sin(t * 0.37 + w.x * 0.35 + w.z * 0.22);
	float a = wind * gust * (0.26 * sin(t * (1.3 + id) + k) + 0.16 * sin(t * (2.9 + id * 1.7) + k * 3.0));
	float b = wind * (0.9 * sin(t * (0.31 + 0.2 * id) + k * 2.0) + 0.4 * gust * sin(t * 1.9 + k));
	mat3 ry = mat3(vec3(cos(b), 0.0, -sin(b)), vec3(0.0, 1.0, 0.0), vec3(sin(b), 0.0, cos(b)));
	mat3 rx = mat3(vec3(1.0, 0.0, 0.0), vec3(0.0, cos(a), sin(a)), vec3(0.0, -sin(a), cos(a)));
	VERTEX = rx * (ry * VERTEX);
	NORMAL = rx * (ry * NORMAL);
}
void fragment() {
	vec2 q = UV;
	float n = floor(6.0 + 4.0 * id);
	float y = q.y * (n + 2.0) - 1.0, line = floor(y), f = fract(y);
	float w = fwidth(q.y) * (n + 2.0);
	float to = 0.86 - 0.42 * h1(vec2(line, id * 91.0));
	float word = step(0.24, h1(vec2(floor(q.x * 17.0 + line * 3.0), line + id * 57.0)));
	float s = step(0.0, line) * step(line, n - 1.0) * smoothstep(0.26, 0.34, f) * (1.0 - smoothstep(0.62, 0.70, f)) * step(0.13, q.x) * step(q.x, to) * word;
	s = mix(s, 0.30 * step(0.0, line) * step(line, n - 1.0) * step(0.13, q.x) * step(q.x, to), smoothstep(0.35, 0.9, w));
	bool last = line > n - 1.5;
	float seal = step(0.55, id) * (1.0 - smoothstep(0.075, 0.095, length((q - vec2(0.76, 0.86)) * vec2(1.0, 1.9))));
	vec3 c = paper * mix(vec3(0.70, 0.63, 0.52), vec3(1.06), pow(h1(vec2(id, 4.0)), 0.7));      // (some have hung there for years)
	c = mix(c, last ? red : ink, s * 0.86);
	c = mix(c, red, seal * 0.95);
	ALBEDO = c;
	ROUGHNESS = 0.8;
	SPECULAR = 0.2;
	BACKLIGHT = c * 0.42;
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
}
