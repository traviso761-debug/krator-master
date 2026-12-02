// A live fire's trail, and the burn-regrowth cycle after it, on every surface it touched (krator/fire/kfire_fx.gd,
// krator/fire/BURN-CYCLE.md; the page's 89-host-fire.js shader patches and KFIRE's stages, biomes/crater-drylands).
// One map for the whole fire, a texel a cell (20 m):
//   R  the seconds after ignition the front reached the cell (60000: it never does)
//   G  the ground's height there
//   B  the world year the cell finished burning (-1e5: not burnt by this fire; the export's own plants show their history)
// read against the fire's clock (fire_t, seconds) and the world's (fire_year, years). Off while fire_on is 0, so a world
// with no fire draws exactly as before.
//   during the fire  the ground: a flickering flame line at the front, char behind it, embers; leaves below the flame
//                    height (fire_flame_h) glow, blacken and burn away, above it the heat browns the crown; wood blackens
//   the cycle        (KFIRE.stages: char under ~0.75 years, bloom 0.3 to 2.9, regrowth 2 to 8, mature after 6)
//                    char: black ground going to ash; bloom: a green flush with flower flecks over the ash, the low plants
//                    still gone (the bloom's own plants are instances: kburn_cycle.gd); regrowth: the low plants back,
//                    the char on the trunks weathering; mature: as it was
global uniform sampler2D fire_map : filter_linear, repeat_disable;
global uniform vec4 fire_grid;        // x0, z0, the cell (m), N (cells a side)
global uniform float fire_t;          // the fire's clock: seconds since ignition
global uniform float fire_on;
global uniform float fire_flame_h;
global uniform float fire_year;       // the world's clock in years (the cycle's)

// the map at `q` in cell units (a cell's centre at i + 0.5), bilinear by hand: a global sampler's filter hint is not kept
// (it samples nearest, and every 20 m cell would be one step of arrival time, the flame line a whole cell wide)
vec4 fire_tex(vec2 q) {
	int n = int(fire_grid.w);
	vec2 p = q - 0.5;
	ivec2 i0 = ivec2(floor(p));
	vec2 f = p - floor(p);
	ivec2 a = clamp(i0, ivec2(0), ivec2(n - 1));
	ivec2 b = clamp(i0 + ivec2(1), ivec2(0), ivec2(n - 1));
	vec4 t00 = texelFetch(fire_map, ivec2(a.x, a.y), 0);
	vec4 t10 = texelFetch(fire_map, ivec2(b.x, a.y), 0);
	vec4 t01 = texelFetch(fire_map, ivec2(a.x, b.y), 0);
	vec4 t11 = texelFetch(fire_map, ivec2(b.x, b.y), 0);
	return mix(mix(t00, t10, f.x), mix(t01, t11, f.x), f.y);
}

// (seconds since the front reached the point, below 0 not yet, -1e9 never; its ground's height; years since it finished
// burning, -1 not yet or never)
vec3 fire_cell(vec3 wp) {
	if (fire_on < 0.5 || fire_grid.w < 1.0) {
		return vec3(-1e9, 0.0, -1.0);
	}
	vec2 q = (wp.xz - fire_grid.xy) / fire_grid.z + 0.5;
	if (q.x < 0.0 || q.y < 0.0 || q.x > fire_grid.w || q.y > fire_grid.w) {
		return vec3(-1e9, 0.0, -1.0);
	}
	vec4 m = fire_tex(q);
	float age = m.b < -1e4 ? -1.0 : max(0.0, fire_year - m.b);
	return vec3(m.r > 50000.0 ? -1e9 : fire_t - m.r, m.g, age);
}

float fire_hash(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

// smooth value noise on the ground (no blocky hash squares)
float fire_vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = fire_hash(vec3(i, 1.0));
	float b = fire_hash(vec3(i + vec2(1.0, 0.0), 1.0));
	float c = fire_hash(vec3(i + vec2(0.0, 1.0), 1.0));
	float d = fire_hash(vec3(i + vec2(1.0, 1.0), 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

// round flecks: a jittered dot in some cells of a grid `per` a metre; x its weight 0..1, y a hash to pick its colour
vec2 fire_fleck(vec3 wp, float per, float share, float salt) {
	vec2 q = wp.xz * per;
	vec2 cell = floor(q);
	vec2 ctr = vec2(fire_hash(vec3(cell, 5.0 + salt)), fire_hash(vec3(cell, 9.0 + salt))) * 0.6 + 0.2;
	float d = length(fract(q) - ctr);
	float on = step(1.0 - share, fire_hash(vec3(cell, 3.0 + salt)));
	return vec2(on * (1.0 - smoothstep(0.1, 0.2, d)), fire_hash(vec3(cell, 11.0 + salt)));
}

// metres behind the front (below 0 ahead of it): seconds since it arrived over the arrival time's slope, so the flame line
// is as deep on the ground where the front races as where it crawls
float fire_front_m(vec3 wp, vec3 fc) {
	// (the slope of the bilinear patch the point is in, from its four cells; a cell the fire never reaches is no slope)
	int n = int(fire_grid.w);
	vec2 p = (wp.xz - fire_grid.xy) / fire_grid.z;
	ivec2 i0 = ivec2(floor(p));
	vec2 f = p - floor(p);
	ivec2 a = clamp(i0, ivec2(0), ivec2(n - 1));
	ivec2 b = clamp(i0 + ivec2(1), ivec2(0), ivec2(n - 1));
	float t00 = texelFetch(fire_map, ivec2(a.x, a.y), 0).r;
	float t10 = texelFetch(fire_map, ivec2(b.x, a.y), 0).r;
	float t01 = texelFetch(fire_map, ivec2(a.x, b.y), 0).r;
	float t11 = texelFetch(fire_map, ivec2(b.x, b.y), 0).r;
	float slope = 0.3;                                   // s/m: a fair spread where the patch has an edge of the burn
	if (max(max(t00, t10), max(t01, t11)) < 50000.0) {
		float gx = mix(t10 - t00, t11 - t01, f.y);
		float gz = mix(t01 - t00, t11 - t10, f.x);
		slope = clamp(length(vec2(gx, gz)) / fire_grid.z, 0.02, 3.0);
	}
	return fc.x / slope;
}

float fire_flicker(vec3 wp) {
	return 0.6 + 0.4 * sin(TIME * 12.0 + wp.x * 1.3 + wp.y * 0.7) * sin(TIME * 8.0 + wp.z * 1.1);
}

// how much of the burn still shows: 1 while it burns and in the char, falling through the bloom and the regrowth
float fire_left(vec3 fc, float from_y, float to_y) {
	if (fc.z < 0.0) {
		return fc.x > 0.0 ? 1.0 : 0.0;
	}
	return 1.0 - smoothstep(from_y, to_y, fc.z);
}

// a leaf: blackened, burnt away below the flames (true: discard it), browned above; low plants back in the regrowth
bool fire_leaf(vec3 wp, inout vec3 c) {
	vec3 fc = fire_cell(wp);
	if (fc.x <= 0.0) {
		return false;
	}
	float hA = wp.y - fc.y;
	float low = 1.0 - smoothstep(fire_flame_h - 2.0, fire_flame_h + 2.0, hA);
	float burnt = fc.z < 0.0 ? smoothstep(0.0, 18.0, fc.x) : fire_left(fc, 2.0, 7.0);
	if (low > 0.0) {
		if (fire_hash(wp * 2.0) < burnt * low * 0.97) {
			return true;
		}
		float black = fc.z < 0.0 ? smoothstep(0.0, 8.0, fc.x) : fire_left(fc, 0.75, 3.5);
		c = mix(c, vec3(0.05, 0.03, 0.02), black * low);
	}
	float sc = (fc.z < 0.0 ? smoothstep(0.0, 40.0, fc.x) : fire_left(fc, 1.0, 3.0)) * (1.0 - low)
		* (1.0 - smoothstep(fire_flame_h * 1.4, fire_flame_h * 1.9, hA));
	c = mix(c, c * vec3(0.8, 0.5, 0.22), sc * 0.85);
	return false;
}

vec3 fire_leaf_glow(vec3 wp) {
	vec3 fc = fire_cell(wp);
	if (fc.x < -3.0 || fc.z >= 0.0) {
		return vec3(0.0);
	}
	float low = 1.0 - smoothstep(fire_flame_h - 2.0, fire_flame_h + 2.0, wp.y - fc.y);
	// (in metres behind the front, as the ground's line: a carpet of lit ground cover where the front races otherwise)
	float dm = fire_front_m(wp, fc);
	float g = smoothstep(-1.0, 0.0, dm) * (1.0 - smoothstep(1.0, 4.5, dm)) * smoothstep(-3.0, 0.0, fc.x) * (1.0 - smoothstep(4.0, 18.0, fc.x));
	return vec3(1.0, 0.42, 0.08) * g * fire_flicker(wp) * low * 1.6;
}

// wood: blackened below the flames (a little higher than the leaves: the heat climbs a trunk); the char weathers but a
// scar stays
vec3 fire_wood(vec3 wp, vec3 c) {
	vec3 fc = fire_cell(wp);
	if (fc.x <= 0.0) {
		return c;
	}
	float low = 1.0 - smoothstep(fire_flame_h * 1.3 - 2.0, fire_flame_h * 1.3 + 2.0, wp.y - fc.y);
	float k = fc.z < 0.0 ? smoothstep(0.0, 14.0, fc.x) : 1.0 - 0.6 * smoothstep(3.0, 9.0, fc.z);
	return mix(c, c * 0.1 + vec3(0.01), k * low);
}

vec3 fire_wood_glow(vec3 wp) {
	vec3 fc = fire_cell(wp);
	if (fc.x <= 0.0 || fc.z >= 0.0) {
		return vec3(0.0);
	}
	float low = 1.0 - smoothstep(fire_flame_h * 1.3 - 2.0, fire_flame_h * 1.3 + 2.0, wp.y - fc.y);
	float streak = smoothstep(0.55, 0.9, 0.5 + 0.5 * sin(wp.y * 3.1 + 2.0 * sin(wp.x * 2.3 + wp.z * 1.7)));
	float g = smoothstep(0.0, 2.0, fc.x) * (1.0 - smoothstep(10.0, 80.0, fc.x)) * 0.9 * streak;
	return vec3(1.0, 0.42, 0.08) * g * fire_flicker(wp) * low * 2.0;
}

// the ground through the cycle: char behind the front, ash as it cools, then the bloom's green flush and its flower
// flecks (fire lily orange, fireweed magenta, ash poppy, lupine blue, goldfields), then the ground it was
vec3 fire_ground(vec3 wp, vec3 c) {
	vec3 fc = fire_cell(wp);
	if (fc.x <= 0.0) {
		return c;
	}
	float speck = fire_vnoise(wp.xz * 1.3) * 0.6 + fire_vnoise(wp.xz * 5.0) * 0.4;
	vec3 charc = mix(vec3(0.025, 0.02, 0.018), vec3(0.06, 0.05, 0.045), speck);
	vec3 ash = mix(vec3(0.09, 0.085, 0.08), vec3(0.16, 0.15, 0.14), speck);
	if (fc.z < 0.0) {
		vec3 burnt = mix(charc, ash, smoothstep(300.0, 1400.0, fc.x) * 0.55);
		return mix(c, burnt, smoothstep(0.0, 6.0, fc.x));
	}
	float a = fc.z;
	vec3 g = mix(charc, ash, smoothstep(0.05, 0.6, a));
	// the bloom (KFIRE.stages: smooth(.3, .6, a) * smooth(2.9, 2.0, a)): a green flush over the ash, and flowers
	float bloom = smoothstep(0.3, 0.6, a) * (1.0 - smoothstep(2.0, 2.9, a));
	// (the flush comes up in patches over the ash, not as a lawn)
	float patch = smoothstep(0.35, 0.7, fire_vnoise(wp.xz * 0.15) * 0.65 + fire_vnoise(wp.xz * 0.9) * 0.35);
	vec3 flush = mix(vec3(0.10, 0.16, 0.05), vec3(0.17, 0.24, 0.07), fire_vnoise(wp.xz * 2.3));
	vec2 fl = fire_fleck(wp, 2.2, 0.4, 0.0);
	float pick = fl.y;
	vec3 flower = pick < 0.22 ? vec3(0.85, 0.22, 0.03) : pick < 0.42 ? vec3(0.6, 0.08, 0.32) : pick < 0.6 ? vec3(0.85, 0.42, 0.04)
		: pick < 0.78 ? vec3(0.16, 0.18, 0.6) : vec3(0.8, 0.65, 0.08);
	vec3 bloomc = mix(flush, flower, fl.x * patch);
	g = mix(g, mix(ash, bloomc, 0.25 + 0.65 * patch), bloom);
	// the regrowth: the ground it was, the ash and the bloom grown over
	return mix(g, c, smoothstep(2.0, 6.0, a));
}

vec3 fire_ground_glow(vec3 wp) {
	vec3 fc = fire_cell(wp);
	if (fc.x < -4.0 || fc.x > 600.0 || fc.z >= 0.0) {
		return vec3(0.0);
	}
	// the flame line a few metres deep, measured on the ground (a window of seconds would be a wide band where it races)
	float dm = fire_front_m(wp, fc);
	float line = smoothstep(-1.0, 0.0, dm) * (1.0 - smoothstep(0.5, 3.5, dm)) * (0.5 + 0.5 * fire_vnoise(wp.xz * 0.7));
	float ember_spots = fire_fleck(wp, 1.3, 0.12, 4.0).x;
	float embers = smoothstep(4.0, 12.0, fc.x) * (1.0 - smoothstep(60.0, 420.0, fc.x)) * ember_spots * (0.65 + 0.35 * sin(TIME * 3.0 + wp.x * 2.0 + wp.z));
	// (a deep orange, not so bright that AgX bleaches it to cream)
	return vec3(1.0, 0.3, 0.04) * line * 1.3 * fire_flicker(wp) + vec3(1.0, 0.36, 0.06) * embers * 0.9;
}
