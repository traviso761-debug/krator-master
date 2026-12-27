shader_type fog;
// GROUND MIST in a box: thickest at its floor, gone at its top and its sides, drifting. dens is the peak extinction (1/m)
uniform float dens = 0.05;
uniform vec3 tint : source_color = vec3(0.86, 0.90, 0.95);
uniform vec2 wind = vec2(0.35, 0.12);
uniform float scale = 0.11;
uniform float gaps = 0.42;
uniform float edge = 0.18;

float h3(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float vn(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
void fog() {
	vec3 p = WORLD_POSITION * scale;
	p.xz += wind * TIME * scale;
	float n = vn(p * vec3(1.0, 1.6, 1.0)) * 0.65 + vn(p * vec3(2.7, 3.4, 2.7) + 5.0) * 0.35;
	vec3 u = UVW;
	float side = smoothstep(0.0, edge, min(min(u.x, 1.0 - u.x), min(u.z, 1.0 - u.z)));
	float h = pow(clamp(1.0 - u.y, 0.0, 1.0), 1.6);
	DENSITY = dens * h * side * smoothstep(gaps, gaps + 0.35, n);
	ALBEDO = tint;
}
