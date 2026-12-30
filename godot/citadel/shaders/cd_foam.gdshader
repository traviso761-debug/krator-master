shader_type spatial;
render_mode cull_back, diffuse_lambert_wrap, specular_schlick_ggx, depth_prepass_alpha;
// LATHER lying on something: thick in the middle, and toward its edge it opens into a net of bubbles and then into single ones. UV.x how much of it there is (below 0: none, or nearly),
// UV.y how high it stands. The bubbles go by the piece's own metres, a little longer down than across, because it slides.
varying vec3 p0;
void vertex() { p0 = VERTEX; }
vec3 h3(vec3 p) { p = mod(p, 1024.0); p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.xxy + p.yxx) * p.zyx); }
float h1(vec3 p) { return h3(p).x; }
float vn(vec3 q) {
	vec3 i = floor(q), f = fract(q);
	vec3 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(mix(h1(i), h1(i + vec3(1, 0, 0)), u.x), mix(h1(i + vec3(0, 1, 0)), h1(i + vec3(1, 1, 0)), u.x), u.y),
		mix(mix(h1(i + vec3(0, 0, 1)), h1(i + vec3(1, 0, 1)), u.x), mix(h1(i + vec3(0, 1, 1)), h1(i + vec3(1, 1, 1)), u.x), u.y), u.z);
}
// how far to the middle of the nearest bubble (0 in it, about 1 between them)
float cell(vec3 p) {
	vec3 i = floor(p - 0.5);
	float best = 9.0;
	for (int x = 0; x < 2; x++) for (int y = 0; y < 2; y++) for (int z = 0; z < 2; z++) {
		vec3 q = i + vec3(float(x), float(y), float(z));
		vec3 d = p - (q + 0.5 + (h3(q) - 0.5) * 0.7);
		best = min(best, dot(d, d));
	}
	return sqrt(best) / 0.66;
}
void fragment() {
	vec3 q = p0 * vec3(1.0, 0.66, 1.0);
	float px = max(length(dFdx(p0)), length(dFdy(p0)));      // what a point of the picture covers
	float big = cell(q * 19.0);
	float small = mix(cell(q * 52.0 + 3.0), 0.62, smoothstep(0.006, 0.020, px));
	float lump = 0.62 * vn(q * 8.0) + 0.38 * vn(q * 19.0 + 7.0);
	float film = UV.x * 5.0 + (big - 0.66) * 1.05 + (small - 0.62) * 0.75 + (lump - 0.5) * 0.9;
	float a = smoothstep(0.0, 0.16 + 12.0 * px, film);
	float full = smoothstep(0.15, 1.3, film);
	float h = lump * 0.030 * full + (1.0 - clamp(big, 0.0, 1.0)) * 0.010 + (1.0 - clamp(small, 0.0, 1.0)) * 0.004;
	vec3 dx = dFdx(VERTEX), dy = dFdy(VERTEX);
	vec3 r1 = cross(dy, NORMAL), r2 = cross(NORMAL, dx);
	float det = dot(dx, r1);
	vec3 g = sign(det) * (dFdx(h) * r1 + dFdy(h) * r2);
	NORMAL = normalize(abs(det) * NORMAL - g * 0.85);
	ALPHA = a * mix(0.50, 1.0, full);
	ALBEDO = mix(vec3(0.66, 0.70, 0.74), vec3(0.86, 0.87, 0.86), full) * (0.70 + 0.30 * smoothstep(0.15, 0.75, lump)) * (1.0 - 0.16 * smoothstep(0.75, 1.0, big));
	ROUGHNESS = 0.42;
	SPECULAR = 0.45;
	BACKLIGHT = vec3(0.18) * full;
}
