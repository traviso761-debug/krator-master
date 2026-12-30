shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, diffuse_burley, specular_disabled;
// HEARTH WOODSMOKE rising softly from chimneys across the hillside town (cd_town.gd).
// UV.x: -0.5..0.5 across the ribbon, UV.y: 0 at the chimney top to 1 where it thins into the valley air.
uniform vec3 tint = vec3(0.76, 0.78, 0.81);
uniform float density = 0.22;
varying float seed;

float h2(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1.0, 0.0)), f.x), mix(h2(i + vec2(0.0, 1.0)), h2(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	seed = INSTANCE_CUSTOM.a;
	float v = UV.y;
	float sway = sin(TIME * 0.45 + seed * 19.0 - v * 3.8) * 0.45 * v * v;
	VERTEX.x += sway;
	VERTEX.z += cos(TIME * 0.35 + seed * 13.0 - v * 3.1) * 0.28 * v * v;
}

void fragment() {
	float v = UV.y;
	float u = abs(UV.x * 2.0);
	float n1 = vn(vec2(UV.x * 2.6 + seed * 17.0, v * 3.2 - TIME * 0.14));
	float n2 = vn(vec2(UV.x * 5.8 - seed * 29.0, v * 7.4 - TIME * 0.26));
	float wisp = n1 * 0.62 + n2 * 0.38;
	float edge = smoothstep(1.0, 0.12, u + (wisp - 0.5) * 0.45);
	float rise = smoothstep(0.0, 0.14, v) * smoothstep(1.0, 0.22, v);
	float a = edge * rise * (0.45 + 0.90 * wisp) * density;
	ALBEDO = tint * mix(0.88, 1.06, v);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	ALPHA = clamp(a, 0.0, 0.36);
}
