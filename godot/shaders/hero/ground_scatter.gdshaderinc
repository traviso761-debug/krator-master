// What stands on the ground, by cells of the land. The same functions place the tussocks (grass_blades) and the loose
// stones (rock_pebble) and darken the ground at their feet (ground_rim), so each one stands in its own shade.
// Include after ground_light (its hashes and noise).
const float GR_CELL = 0.36;                      // metres a tussock has to itself
const float GR_FILL = 0.14;                      // the same for the short growth between them

// a cell's tussock where the map gives it grass g 0..1: xy its foot, z its height in metres (0: none), w its own number
vec4 gr_tuft(ivec2 c, float g) {
	vec2 a = hl_hash2(c), b = hl_hash2(c + ivec2(911, 357));
	float on = step(b.y, min(g * 3.4, 0.96)) * step(0.05, g);
	float h = (0.15 + 0.29 * g) * (0.55 + 0.62 * b.x + 0.34 * b.x * b.x * b.x);
	return vec4((vec2(c) + 0.5 + (a - 0.5) * 0.88) * GR_CELL, h * on, fract(a.x * 17.31 + b.x * 7.13));
}

// how stony the ground is, from the cover maps there: the edges of the tread, where feet throw them; the joints of the
// slabs; and everywhere in drifts, not evenly
float pb_many(vec2 p, float path, float bare, float stone, float slab, float crack) {
	float edge = path * (1.0 - path) * 4.0;
	float m = max(max(0.30 * path + 0.75 * edge, bare * 0.7), max(stone, slab * (0.10 + 0.8 * crack)));
	float d = 0.60 * hl_vnoise(p * 1.15 + 40.0) + 0.40 * hl_vnoise(p * 3.3 + 11.0);
	return m * (0.14 + 0.86 * smoothstep(0.34, 0.60, d));
}
const vec3 PB_CELL = vec3(0.30, 0.125, 0.055);   // metres of a cell for the large, the middling and the small
// a cell's stone where the ground is this stony: xy where, z its half width in metres (0: none), w its own number
vec4 pb_stone(ivec2 c, int o, float many) {
	vec2 a = hl_hash2(c + o * 1201), b = hl_hash2(c + o * 1201 + ivec2(433, 2087));
	float s = PB_CELL[o], u = b.x * b.x * b.x;
	float r = o == 0 ? 0.021 + 0.034 * u : (o == 1 ? 0.0085 + 0.0115 * u : 0.0035 + 0.0045 * u);
	float on = step(b.y, many * (o == 0 ? 0.62 : (o == 1 ? 0.85 : 0.90)));
	return vec4((vec2(c) + 0.5 + (a - 0.5) * 0.86) * s, r * on, fract(a.y * 13.7 + b.x * 5.9));
}
