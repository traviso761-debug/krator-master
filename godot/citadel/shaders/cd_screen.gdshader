shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
// PAPER ON A FRAME WITH A LAMP BEHIND IT: what stands between the two is seen on it as a shadow, and moves when it moves. UV in metres.
uniform vec3 paper : source_color = vec3(0.90, 0.84, 0.72);
uniform float through = 0.95;
uniform vec2 sheet = vec2(0.94, 0.62);     // one sheet; they overlap by two fingers

float h1(vec2 q0) { vec3 q = fract(vec3(q0.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 q) { vec2 i = floor(q); vec2 f = fract(q); f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	float fib = vn(vec2(UV.x * 210.0, UV.y * 24.0)) * 0.5 + vn(UV * vec2(33.0, 190.0)) * 0.5;
	float cloud = vn(UV * 6.0) * 0.6 + vn(UV * 17.0) * 0.4;
	vec2 f = fract(UV / sheet) * sheet;
	float lap = max(1.0 - smoothstep(0.020, 0.023, f.x), 1.0 - smoothstep(0.020, 0.023, f.y));
	float k = (0.88 + 0.16 * cloud) * (0.93 + 0.12 * fib) * (1.0 - 0.17 * lap);
	ALBEDO = paper * 0.62 * (0.95 + 0.08 * fib);
	BACKLIGHT = paper * through * k;
	ROUGHNESS = 0.9;
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
}
