// What stands on the ground, by cells of the land. The same functions place the tussocks (grass_blades) and the loose
// stones (rock_pebble) and darken the ground at their feet (ground_rim), so each one stands in its own shade.
// Include after ground_light (its hashes and noise).
const float GR_CELL = 0.36;                      // metres a tussock has to itself, before they draw together
const float GR_FILL = 0.28;                      // a square of the short growth between them

// rank and thin: the field's own patches, 0..1, slow enough to be read anywhere in a cell
float gr_thick(vec2 p) { return smoothstep(0.24, 0.76, hl_vnoise(p * 0.29 + 17.0) * 0.60 + hl_vnoise(p * 0.87 + 3.0) * 0.40); }

// a cell's tussock where the map gives it grass g 0..1 and the field is this thick: xy its foot, z its height in metres (0:
// none), w its own number. Most are ankle-high and a few stand to the knee; they gather in clumps with lanes between
vec4 gr_tuft(ivec2 c, float g, float th) {
	vec2 a = hl_hash2(c), b = hl_hash2(c + ivec2(911, 357));
	ivec2 q = ivec2(floor(vec2(c) / 3.0));
	vec2 m = hl_hash2(q + 4111), at = vec2(c) + 0.5 + (a - 0.5) * 0.96;
	float on = step(b.y, min(g * mix(1.1, 4.2, th), 0.94)) * step(0.05, g);
	float h = mix(0.11, 0.50, pow(b.x, 2.3)) * (0.72 + 0.62 * g) * mix(0.76, 1.20, th);
	at += ((vec2(q) + 0.2 + 0.6 * m) * 3.0 - at) * (0.12 + 0.36 * fract(m.x * 9.7));
	return vec4(at * GR_CELL, h * on, fract(a.x * 17.31 + b.x * 7.13));
}

// the short growth: x its height in metres, y how much of it stands, 0..1. None on the tread or the slabs, little at the lip
// (metres from it) and among stones
vec2 gr_sward(float g, float th, float path, float bare, float slab, float stone, float lip) {
	float on = clamp(0.52 + 2.2 * g, 0.0, 1.0) * (1.0 - smoothstep(0.12, 0.55, path)) * (1.0 - 0.92 * smoothstep(0.25, 0.70, bare));
	on *= mix(1.0, smoothstep(0.04, 0.35, g), smoothstep(0.25, 0.75, slab)) * (1.0 - 0.5 * smoothstep(0.2, 0.8, stone)) * (0.35 + 0.65 * smoothstep(0.3, 3.0, lip));
	return vec2(mix(0.075, 0.205, th) * (0.66 + 0.80 * g), on);
}

// how the wind has laid the grass: xy which way, turned in slow eddies; z how flat, 0..1, in the few places it has given way
vec3 gr_lie(vec2 p, vec2 blow) {
	float e = (hl_vnoise(p * 0.21 + 31.0) - 0.5) * 2.4 + (hl_vnoise(p * 0.66 + 5.0) - 0.5) * 1.4;
	vec2 w = normalize(blow);
	return vec3(w.x * cos(e) - w.y * sin(e), w.x * sin(e) + w.y * cos(e), smoothstep(0.60, 0.80, hl_vnoise(p * 0.34 + 77.0)));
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
