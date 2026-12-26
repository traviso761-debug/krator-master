// THE NEAR GROUND: the land within a stone's throw of the eye, close enough to see its lumps, its stones and what they shade.
// (krator/near_ground.gd makes and binds all of it; shaders/near/ holds the passes that draw these maps.)
//
// Two pairs of maps go with the walker, wrapped round: each is drawn a tile at a time as the walker comes upon new ground, so what a
// place looks like is worked out once and then read by every pixel and vertex that needs it. The land's own posts, 4 m apart, come from
// the chunks the ground is drawn with, so this surface is theirs to the millimetre, and the maps' relief is laid on it.
uniform sampler2D ng_land0 : filter_nearest, repeat_enable;      // the posts, 64 of them wrapped: height, the normal's x and z, how much relief may stand there
uniform sampler2D ng_land1 : filter_nearest, repeat_enable;      // wet, rain, warmth, terrace (and the gullies: ng_air)
uniform sampler2D ng_fine : filter_linear, repeat_enable;        // 32 m at 3 cm: r the relief in metres, g the lumps' part of it, b how stony, a the grass (shaders/near/near_lie)
uniform sampler2D ng_wide : filter_linear, repeat_enable;        // 128 m at 12 cm: the same
uniform sampler2D ng_fine_shade : filter_linear, repeat_enable;  // the fine map's place: r how much of the sun, g how much of the sky a point sees past the relief and the stones; b the sun past the ranges and the clouds
uniform sampler2D ng_wide_shade : filter_linear, repeat_enable;  // the wide one's
uniform vec2 ng_shift = vec2(0.0);                               // the local frame's zero in the scene's, less whole 256 m
uniform vec4 ng_reach = vec4(0.0);                               // metres round the eye the fine and the wide map are good to; z how much of it all is drawn
uniform vec3 ng_feet = vec3(1.0e6, 1.0e6, 0.0);                  // where the walker stands (local x, z), and how much their feet press flat
uniform float ng_lift = 0.0;             // and how high over the land they stand there (krator/near_ground.gd feet_lift)

const float NG_POST = 4.0;
const float NG_FINE = 32.0;
const float NG_WIDE = 128.0;

// the land at s (scene metres, whole 256 m left out): its height, its normal, the leave for relief; w: the four posts' weights in the very
// triangle the chunk draws there (a quad is cut along its flatter diagonal: krator/eh_region_ground.gd)
float ng_land(vec2 s, out vec3 n, out float leave, out vec4 w) {
	vec2 f = s / NG_POST;
	ivec2 i = ivec2(floor(f));
	f -= floor(f);
	vec4 a = texelFetch(ng_land0, i & ivec2(63), 0);
	vec4 b = texelFetch(ng_land0, (i + ivec2(1, 0)) & ivec2(63), 0);
	vec4 c = texelFetch(ng_land0, (i + ivec2(0, 1)) & ivec2(63), 0);
	vec4 d = texelFetch(ng_land0, (i + ivec2(1, 1)) & ivec2(63), 0);
	if (abs(b.x - c.x) > abs(a.x - d.x)) {
		w = f.x >= f.y ? vec4(1.0 - f.x, f.x - f.y, 0.0, f.y) : vec4(1.0 - f.y, 0.0, f.y - f.x, f.x);
	} else {
		w = f.x + f.y <= 1.0 ? vec4(1.0 - f.x - f.y, f.x, f.y, 0.0) : vec4(0.0, 1.0 - f.y, 1.0 - f.x, f.x + f.y - 1.0);
	}
	vec4 m = a * w.x + b * w.y + c * w.z + d * w.w;
	n = vec3(m.y, sqrt(max(1.0 - dot(m.yz, m.yz), 0.0)), m.z);
	leave = m.w;
	return m.x;
}
// rills: how far the slope's gullies stand in the land here, and how deep in one the place lies (krator/land_shape.gd): in the fourth number's whole
// part, by 2 and by 128 (krator/near_ground.gd _copy), the terrace in what is left
vec4 ng_air(vec2 s, vec4 w, out vec2 rills) {
	ivec2 i = ivec2(floor(s / NG_POST));
	vec4 a = texelFetch(ng_land1, i & ivec2(63), 0);
	vec4 b = texelFetch(ng_land1, (i + ivec2(1, 0)) & ivec2(63), 0);
	vec4 c = texelFetch(ng_land1, (i + ivec2(0, 1)) & ivec2(63), 0);
	vec4 d = texelFetch(ng_land1, (i + ivec2(1, 1)) & ivec2(63), 0);
	vec4 p = vec4(a.w, b.w, c.w, d.w);
	vec4 deep = floor(p / 128.0);
	p -= deep * 128.0;
	vec4 far = floor(p * 0.5);
	rills = vec2(dot(far, w) / 63.0, dot(deep, w) / 56.0);
	return vec4(a.xyz * w.x + b.xyz * w.y + c.xyz * w.z + d.xyz * w.w, dot(p - far * 2.0, w));
}

// a place's own numbers
uint ng_h(ivec2 p) {
	uvec2 q = uvec2(p & ivec2(4095)) * uvec2(1597334677u, 3812015801u);
	uint h = (q.x ^ q.y) * 1597334677u;
	return h ^ (h >> 16u);
}
vec2 ng_h2(ivec2 p) { uint h = ng_h(p); return vec2(float(h & 0xffffu), float((h * 2654435761u) >> 16u)) / 65535.0; }

#ifdef NG_WAYS
// THE WAYS near enough, for the relief and for the rings' vertices (krator/near_ground.gd _ways_to): pieces of the trails, both ends of each, in metres
// from ng_way_o. The metres from p to the nearest one's middle, + on the one hand of it, - on the other, 99 where there is none (as
// krator/land_ways.gd near); across: the way they grow
uniform vec4 ng_way[NG_WAYS];
uniform int ng_ways = 0;
uniform vec2 ng_way_o = vec2(0.0);
float ng_way_at(vec2 p, out vec2 across) {
	float best = 9801.0;
	float off = 99.0;
	across = vec2(1.0, 0.0);
	for (int i = 0; i < ng_ways; i++) {
		vec4 w = ng_way[i];
		vec2 e = w.zw - w.xy;
		vec2 v = p - w.xy;
		float ee = max(dot(e, e), 1.0e-6);
		vec2 c = v - e * clamp(dot(v, e) / ee, 0.0, 1.0);
		float d = dot(c, c);
		if (d < best + 1.0e-5) {
			e *= inversesqrt(ee);
			float side = v.x * e.y - v.y * e.x;
			// (of two pieces that meet at a corner the one it lies further to the side of says which side that is)
			if (d < best - 1.0e-5 || abs(side) > abs(off)) {
				best = min(d, best);
				off = side;
				across = vec2(e.y, -e.x);
			}
		}
	}
	return best > 9800.0 ? 99.0 : (off < 0.0 ? -sqrt(best) : sqrt(best));
}

// gradient noise about 0, n cells of it in 256 m, and how it rises along x and z
vec3 ng_roll(vec2 s, int n, int seed) {
	vec2 u = s * (float(n) / 256.0);
	vec2 c = floor(u);
	vec2 f = u - c;
	ivec2 i = (ivec2(c) % ivec2(n) + ivec2(n)) % ivec2(n);
	ivec2 j = (i + 1) % ivec2(n);
	vec4 h = 6.2831853 * vec4(float(ng_h(i + seed) >> 8u), float(ng_h(ivec2(j.x, i.y) + seed) >> 8u), float(ng_h(ivec2(i.x, j.y) + seed) >> 8u), float(ng_h(j + seed) >> 8u)) / 16777216.0;
	vec4 gx = cos(h);
	vec4 gz = sin(h);
	vec4 v = gx * vec4(f.x, f.x - 1.0, f.x, f.x - 1.0) + gz * vec4(f.y, f.y, f.y - 1.0, f.y - 1.0);
	vec2 w = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	vec2 dw = 30.0 * f * f * (f * (f - 2.0) + 1.0);
	vec4 k = vec4((1.0 - w.x) * (1.0 - w.y), w.x * (1.0 - w.y), (1.0 - w.x) * w.y, w.x * w.y);
	float all = v.x - v.y - v.z + v.w;
	return vec3(dot(v, k), (vec2(dot(gx, k), dot(gz, k)) + dw * (w.yx * all + v.yz - v.x)) * (float(n) / 256.0));
}

// TRACKS THAT BEASTS HAVE WORN, where no trail runs: a line two hands wide keeps its height along a slope and wanders over the level; it comes out
// of the grass and is lost in it again. The metres to the nearest one's middle, + above it and - below, 99 where there is none (they are counted the
// faster the more a track is lost, so it narrows and is gone); up: the way they grow. s, y, n and leave as ng_land has them, air: ng_air's
uniform float ng_tracks = 0.0;
float ng_track(vec2 s, float y, vec3 n, float leave, vec4 air, out vec2 up) {
	up = vec2(1.0, 0.0);
	if (ng_tracks <= 0.0) {
		return 99.0;
	}
	// (one every nine metres up a slope)
	vec3 f = vec3(y, -n.xz / max(n.y, 0.2)) / 9.0 + 1.5 * ng_roll(s, 3, 2111) + 0.30 * ng_roll(s, 11, 2203);
	float line = floor(f.x + 0.5);
	float rise = length(f.yz);
	if (ng_h2(ivec2(int(line), 977)).x > 0.60 * ng_tracks || rise > 0.125 || rise < 0.004) {
		return 99.0;
	}
	up = f.yz / rise;
	float lost = max(smoothstep(-0.04, 0.14, ng_roll(s, 5, 2309).x), 1.0 - smoothstep(0.004, 0.008, rise));
	// (nothing grazes a desert, the high snow, a marsh or a yard)
	lost = max(lost, 1.0 - smoothstep(0.022, 0.060, air.y) * smoothstep(0.47, 0.55, air.z) * smoothstep(0.62, 0.40, air.x) * smoothstep(0.55, 0.90, leave));
	return lost >= 0.99 ? 99.0 : (f.x - line) / rise * (1.0 + 9.0 * lost * lost);
}
#endif

// how much of the fine map counts, and how much of any relief stands, this far from the eye
float ng_is_fine(float d) { return 1.0 - smoothstep(0.62 * ng_reach.x, 0.95 * ng_reach.x + 1.0e-3, d); }
float ng_stands(float d) { return ng_reach.z * (1.0 - smoothstep(0.42 * ng_reach.y, 0.96 * ng_reach.y + 1.0e-3, d)); }

// the relief at s (as above), metres, d from the eye; w the same place in the local frame, for the feet
float ng_relief(vec2 s, vec2 w, float d) {
	float k = ng_stands(d);
	if (k <= 0.0) {
		return 0.0;
	}
	float f = ng_is_fine(d);
	float h = 0.0;
	if (f < 1.0) {
		h = textureLod(ng_wide, s / NG_WIDE, 0.0).r * (1.0 - f);
	}
	if (f > 0.0) {
		h += textureLod(ng_fine, s / NG_FINE, 0.0).r * f;
	}
	// (a lump gives a little to whoever stands on it: level with their feet)
	h += (ng_lift - h) * 0.8 * ng_feet.z * (1.0 - smoothstep(0.24, 0.95, distance(w, ng_feet.xy)));
	return h * k;
}

// ---- the loose stones, by cells of the land: the same call places the stone that is drawn and darkens the ground at its foot
// metres of a cell for the large, the middling and the small, and 3 for the boulders: each goes into 32 m a whole number of times
float ng_cell(int o) { return o == 0 ? 1.0 : (o == 1 ? 0.4 : (o == 2 ? 0.16 : 2.0)); }
// a cell's stone where the ground is this stony (0 to 1, and up to 2 where they lie heaped: nearly every cell has one then, and a larger; under 0 on a
// trail, where no boulder lies): xy where in the cell (0 to 1), z its half width in metres, 0 for none, w its own number
vec4 ng_stone(ivec2 c, int o, float many) {
	many = o == 3 ? many : abs(many);
	float heap = o == 3 ? 0.0 : clamp(many - 1.0, 0.0, 1.0);
	many = min(many, 1.0);
	int n = int(256.0 / ng_cell(o) + 0.5);
	c = (c % ivec2(n) + ivec2(n)) % ivec2(n);
	vec2 a = ng_h2(c + ivec2(o * 1201));
	vec2 b = ng_h2(c + ivec2(o * 1201) + ivec2(433, 2087));
	float u = b.x * b.x * b.x;
	float r = o == 0 ? 0.055 + 0.145 * u : (o == 1 ? 0.024 + 0.040 * u : (o == 2 ? 0.009 + 0.014 * u : 0.15 + 0.33 * u));
	// (most stones are the least of their size, and a hand's breadth of one stands a finger out of the soil: a heap of those was not seen for the grit)
	r = mix(r, o == 0 ? 0.090 + 0.140 * b.x * b.x : (o == 1 ? 0.042 + 0.070 * b.x * b.x : 0.016 + 0.024 * b.x * b.x), heap);
	float on = step(b.y, many * (o == 0 ? 0.55 : (o == 1 ? 0.62 : (o == 2 ? 0.80 : 0.26))) + heap * (o == 0 ? 0.25 : (o == 1 ? 0.30 : 0.15))) * step(0.004, many);
	return vec4(0.5 + (a - 0.5) * 0.80, r * on, fract(a.y * 13.7 + b.x * 5.9));
}

#ifdef NG_TUFTS
// ---- the tussocks, by cells of the land too: near_grass stands them, near_shade darkens the ground under them
uniform float ng_meadow = 1.0;           // 0: the field as even as it was (--old-meadow)
const float NEAR_TUFT = 0.4;             // metres a tussock has to itself: 640 of them in 256 m
// the bunchgrass of dry country, as a soil's own row 2 (krator/near_ground.gd soils_table): how tall, how many of its cells have a tussock,
// and a thin short growth between. A soil's `scrub` is its share
#define NG_BUNCH vec4(0.72, 1.0, 0.09 * ng_meadow, 0.80 * ng_meadow)
// of a texel's a, as near_lie wrote it: how much grass (0 to 1), how lush, and 1 where it is bunchgrass
vec3 ng_grass(float a) {
	float f = a - floor(a);
	return vec3(floor(a) / 15.0, clamp((f - 0.02) / 0.95, 0.0, 1.0), step(f, 0.01));
}
// value noise, the same again after 256 m: cells of it in them
float ng_vn(vec2 s, int cells, int seed) {
	vec2 u = s * (float(cells) / 256.0);
	vec2 f = floor(u);
	ivec2 i = ivec2(f);
	f = u - f;
	f = f * f * (3.0 - 2.0 * f);
	ivec2 n = ivec2(cells);
	ivec2 p = (i % n + n) % n;
	ivec2 q = (p + 1) % n;
	float a = float(ng_h(p + seed) >> 8u);
	float b = float(ng_h(ivec2(q.x, p.y) + seed) >> 8u);
	float c = float(ng_h(ivec2(p.x, q.y) + seed) >> 8u);
	float d = float(ng_h(q + seed) >> 8u);
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y) / 16777216.0;
}
// a cell's tussock: xy where its foot is (metres, in the cells' frame), z its own number; b: two more of them
vec3 ng_tuft(ivec2 c, out vec2 b) {
	ivec2 cw = (c % ivec2(640) + ivec2(640)) % ivec2(640);
	vec2 a = ng_h2(cw + 3307);
	b = ng_h2(cw + ivec2(911, 357));
	// (they draw together in clumps, four cells to a clump, with lanes between)
	vec2 m = ng_h2((cw >> ivec2(2)) + 4111);
	vec2 toe = vec2(c) + 0.5 + (a - 0.5) * 0.96;
	toe += (vec2(c - (cw & ivec2(3))) + (0.2 + 0.6 * m) * 4.0 - toe) * (0.10 + 0.34 * fract(m.x * 9.7));
	return vec3(toe * NEAR_TUFT, fract(a.x * 17.31 + b.x * 7.13));
}
// the field's own patches, rank and thin
float ng_rank(vec2 toe) { return smoothstep(0.24, 0.76, 0.6 * ng_vn(toe, 74, 17) + 0.4 * ng_vn(toe, 222, 3)); }
// how tall it stands, metres, 0 where there is none: g the grass at its foot (0 to 1), kind its soil's row 2
// (along a patch's edge they stand close: grass goes forward by its tussocks, and the bare ground reaches in between them. Without them it ended like cut cloth)
float ng_tall(vec2 b, float g, float rank, vec4 kind) {
	float fringe = 0.62 * ng_meadow * step(0.01, kind.w) * step(kind.x, 0.70) * smoothstep(0.30, 0.42, g) * smoothstep(0.86, 0.66, g);
	return kind.x * mix(0.26, 1.12, pow(b.x, 1.9)) * (0.60 + 0.40 * g) * mix(0.76 - 0.10 * ng_meadow, 1.18 + 0.12 * ng_meadow, rank)
		* step(b.y, max(min(g * mix(0.45 - 0.27 * ng_meadow, 1.55 + 0.27 * ng_meadow, rank), 0.96) * kind.y, fringe)) * step(0.05, g);
}
// the turf's own tufts, a hand or two across: 0 in the middle of one, 1 in the gap between two
float ng_gap(vec2 s) { return 0.65 * ng_vn(s, 600, 43) + 0.35 * ng_vn(s, 1500, 57); }
// how much taller than the growth beside it one stands
float ng_high(float gap) { return mix(1.0, mix(1.60, 0.45, smoothstep(0.28, 0.72, gap)), ng_meadow); }
// the short growth between them: how tall it stands (metres) and how much of it there is (0 to 1). Where there is little of it, it stands in tufts with
// bare ground between, not as a blade here and a blade there; and where there is next to none, none
vec2 ng_short(vec2 toe, float g, float rank, vec4 kind) {
	float gap = ng_gap(toe);
	return vec2(kind.z * mix(0.55 - 0.15 * ng_meadow, 1.35 + 0.30 * ng_meadow, rank) * (0.70 + 0.30 * g) * ng_high(gap), kind.w * mix(0.66, 1.08, rank)
		* smoothstep(-0.10, 0.14, 1.45 * g - 0.12 - gap) * smoothstep(0.09, 0.22, g));
}
#endif
