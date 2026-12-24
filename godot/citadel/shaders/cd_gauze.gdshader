shader_type spatial;
render_mode blend_mix, depth_prepass_alpha, cull_disabled, diffuse_lambert_wrap, specular_disabled;
// GAUZE: muslin so thin that one sees through it; where it hangs in folds, or is seen aslant, there is more of it. UV in metres.
uniform vec3 tint : source_color = vec3(0.95, 0.93, 0.88);
uniform float thin = 0.26;
uniform float sway = 0.012;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }

void vertex() {
	VERTEX += NORMAL * sway * sin(TIME * 0.9 + VERTEX.x * 3.1 + VERTEX.z * 2.3 + VERTEX.y * 1.7);
}

void fragment() {
	float edge = 1.0 - abs(dot(normalize(NORMAL), VIEW));
	float w = 0.5 + 0.5 * h1(floor(UV * vec2(620.0, 90.0)));
	ALBEDO = tint;
	ALPHA = clamp(thin * (0.8 + 0.4 * w) + 0.62 * edge * edge, 0.0, 0.94);
	ROUGHNESS = 0.9;
	BACKLIGHT = tint * 0.55;
}
