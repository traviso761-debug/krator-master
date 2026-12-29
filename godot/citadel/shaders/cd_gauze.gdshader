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
	vec3 n = normalize(NORMAL);
	float way = max(abs(dot(n, VIEW)), 0.14);      // (aslant one looks through more threads: as many times more as the way through it is longer)
	vec2 m = UV * vec2(620.0, 90.0);
	float far = smoothstep(0.4, 1.1, max(fwidth(m.x), fwidth(m.y)));
	float w = mix(0.5 + 0.5 * h1(floor(m)), 0.75, far);
	ALBEDO = tint;
	ALPHA = clamp(1.0 - pow(1.0 - clamp(thin * (0.8 + 0.4 * w), 0.0, 0.9), 1.0 / way), 0.0, 0.94);
	NORMAL = normalize(mix(n, VIEW, 0.5));      // (so thin a stuff is lit through as much as from before: its folds make hardly any shade)
	ROUGHNESS = 0.9;
	BACKLIGHT = tint * 0.55;
}
