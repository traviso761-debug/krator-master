shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, specular_schlick_ggx;
// Skyroost's falls: a sheet of water streaking downwards (UV.y 0 at the lip, 1 at the pool), the streaks thinning
// into ragged gaps lower down, whitest where it breaks up; the outer layer (layer 1) thinner and more broken.

uniform float layer = 0.0;
uniform float speed = 1.1;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}

void fragment() {
	float v = UV.y;
	// streaks: noise stretched along the fall, scrolling down faster as the water speeds up
	float s = 0.0;
	float a = 0.5;
	vec2 p = vec2(UV.x * (38.0 + layer * 14.0), v * 3.0 - TIME * speed * (1.0 + v * 1.5) + layer * 7.0);
	for (int k = 0; k < 4; k++) { s += a * vnoise(p); p = p * vec2(2.1, 1.7) + 3.1; a *= 0.5; }
	float edge = smoothstep(0.0, 0.08, UV.x) * smoothstep(1.0, 0.92, UV.x);
	float cover = mix(0.95, 0.55, v) - layer * 0.3;
	float body = smoothstep(1.0 - cover - 0.15, 1.0 - cover + 0.15, s) * edge;
	vec3 water = mix(vec3(0.42, 0.55, 0.55), vec3(0.93, 0.96, 0.97), clamp(v * 0.8 + s * 0.6 + layer * 0.3, 0.0, 1.0));
	ALBEDO = water;
	ROUGHNESS = mix(0.25, 0.85, v);
	ALPHA = body * mix(0.92, 0.7, v) * (1.0 - layer * 0.35) * smoothstep(1.0, 0.94, v);
}
