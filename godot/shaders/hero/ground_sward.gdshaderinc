// What grows where, and its colours: one set of functions for the blades (grass_blades), the ground under them and the
// ground that stands for them past their reach (ground_rim), so the join does not show.
uniform vec3 gr_sage : source_color = vec3(0.49, 0.53, 0.41);     // the native turf
uniform vec3 gr_straw : source_color = vec3(0.79, 0.73, 0.55);    // bent grass, cured
uniform vec3 gr_green : source_color = vec3(0.445, 0.475, 0.335);    // in the damp hollows
uniform vec3 gr_seed : source_color = vec3(0.86, 0.82, 0.71);     // seed heads
uniform vec3 gr_rust : source_color = vec3(0.62, 0.45, 0.34);     // stems turned by the cold

// drifts of one grass through another: x straw 0..1, y green 0..1, z rust 0..1, w tone 0..1
vec4 gr_drift(vec2 p, float dry) {
	float a = hl_fbm(p * 0.071 + 3.7, 3), b = hl_fbm(p * 0.16 + 21.0, 2), c = hl_vnoise(p * 0.47 + 9.0);
	float straw = smoothstep(0.42, 0.70, 0.62 * dry + 0.24 * a + 0.20 * b + 0.10 * c);
	float green = (1.0 - straw) * smoothstep(0.50, 0.24, dry + 0.35 * (a - 0.5));
	float rust = smoothstep(0.60, 0.72, b * 0.7 + c * 0.42) * smoothstep(0.30, 0.6, dry);
	return vec4(straw, green, rust, 0.5 * a + 0.3 * b + 0.2 * c);
}
vec3 gr_colour(vec4 d) {
	vec3 c = mix(gr_sage, gr_straw, d.x);
	c = mix(c, gr_green, d.y * 0.70);
	c = mix(c, gr_rust, d.z * 0.35);
	return c * (0.74 + 0.52 * d.w);
}
// the field from afar: tufts of tall grass and the dark between them, 0..1
float gr_tufts(vec2 p) {
	float a = hl_vnoise(p * 2.3), b = hl_vnoise(p * 5.9 + 4.0), c = hl_vnoise(p * vec2(0.7, 0.83) + 8.0);
	return clamp(0.30 * a + 0.34 * b + 0.36 * c, 0.0, 1.0);
}
