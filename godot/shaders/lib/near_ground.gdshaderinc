// THE NEAR GROUND: the land within a stone's throw of the eye, close enough to see its lumps, its stones and what they shade.
// (krator/near_ground.gd makes and binds all of it; shaders/near/ holds the passes that draw these maps.)
//
// Two pairs of maps go with the walker, wrapped round: each is drawn a tile at a time as the walker comes upon new ground, so what a
// place looks like is worked out once and then read by every pixel and vertex that needs it. The land's own posts, 4 m apart, come from
// the chunks the ground is drawn with, so this surface is theirs to the millimetre, and the maps' relief is laid on it.
uniform sampler2D ng_land0 : filter_nearest, repeat_enable;      // the posts, 64 of them wrapped: height, the normal's x and z, how much relief may stand there
uniform sampler2D ng_land1 : filter_nearest, repeat_enable;      // wet, rain, warmth, terrace
uniform sampler2D ng_fine : filter_linear, repeat_enable;        // 32 m at 3 cm: r the relief in metres, g the lumps' part of it, b how stony, a the grass (shaders/near/near_lie)
uniform sampler2D ng_wide : filter_linear, repeat_enable;        // 128 m at 12 cm: the same
uniform sampler2D ng_fine_shade : filter_linear, repeat_enable;  // the fine map's place: r how much of the sun, g how much of the sky a point sees past the relief and the stones; b the sun past the ranges and the clouds
uniform sampler2D ng_wide_shade : filter_linear, repeat_enable;  // the wide one's
uniform vec2 ng_shift = vec2(0.0);                               // the local frame's zero in the scene's, less whole 256 m
uniform vec4 ng_reach = vec4(0.0);                               // metres round the eye the fine and the wide map are good to; z how much of it all is drawn
uniform vec3 ng_feet = vec3(1.0e6, 1.0e6, 0.0);                  // where the walker stands (local x, z), and how much their feet press flat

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
vec4 ng_air(vec2 s, vec4 w) {
	ivec2 i = ivec2(floor(s / NG_POST));
	return texelFetch(ng_land1, i & ivec2(63), 0) * w.x + texelFetch(ng_land1, (i + ivec2(1, 0)) & ivec2(63), 0) * w.y
		+ texelFetch(ng_land1, (i + ivec2(0, 1)) & ivec2(63), 0) * w.z + texelFetch(ng_land1, (i + ivec2(1, 1)) & ivec2(63), 0) * w.w;
}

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
	// (whoever stands on a lump stands in it: their feet are laid on the land without it)
	h *= 1.0 - 0.8 * ng_feet.z * (1.0 - smoothstep(0.24, 0.95, distance(w, ng_feet.xy)));
	return h * k;
}

// ---- the loose stones, by cells of the land: the same call places the stone that is drawn and darkens the ground at its foot
uint ng_h(ivec2 p) {
	uvec2 q = uvec2(p & ivec2(4095)) * uvec2(1597334677u, 3812015801u);
	uint h = (q.x ^ q.y) * 1597334677u;
	return h ^ (h >> 16u);
}
vec2 ng_h2(ivec2 p) { uint h = ng_h(p); return vec2(float(h & 0xffffu), float((h * 2654435761u) >> 16u)) / 65535.0; }

// metres of a cell for the large, the middling and the small, and 3 for the boulders: each goes into 32 m a whole number of times
float ng_cell(int o) { return o == 0 ? 1.0 : (o == 1 ? 0.4 : (o == 2 ? 0.16 : 2.0)); }
// a cell's stone where the ground is this stony (0 to 1): xy where in the cell (0 to 1), z its half width in metres, 0 for none, w its own number
vec4 ng_stone(ivec2 c, int o, float many) {
	int n = int(256.0 / ng_cell(o) + 0.5);
	c = (c % ivec2(n) + ivec2(n)) % ivec2(n);
	vec2 a = ng_h2(c + ivec2(o * 1201));
	vec2 b = ng_h2(c + ivec2(o * 1201) + ivec2(433, 2087));
	float u = b.x * b.x * b.x;
	float r = o == 0 ? 0.055 + 0.145 * u : (o == 1 ? 0.024 + 0.040 * u : (o == 2 ? 0.009 + 0.014 * u : 0.15 + 0.33 * u));
	float on = step(b.y, many * (o == 0 ? 0.55 : (o == 1 ? 0.62 : (o == 2 ? 0.80 : 0.26)))) * step(0.004, many);
	return vec4(0.5 + (a - 0.5) * 0.80, r * on, fract(a.y * 13.7 + b.x * 5.9));
}
