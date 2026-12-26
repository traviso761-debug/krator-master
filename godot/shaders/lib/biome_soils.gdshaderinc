// THE BIOMES' SOILS (terrain rules: godot/data/xanadu-sphere/terrain_rules.json; krator/biome_soils.gd binds everything here;
// the plan: openworld/xanadu-sphere/PLAN-TERRAIN-ROLLOUT.md). What the ground is made of comes from a table, one row a biome and
// one row a border, so a new biome is a new row and never a new block in this file.
//
// At each pixel: the control map says which two biomes are nearest and how far their line is; each biome shares the pixel among
// its soils by slope, height, hollows and rain. Near the eye the two soils that matter most, seen from above, and the rock, seen
// from its side, are read from the two texture stacks, laid in the biome's own colours, and meet grain by grain: where two overlap,
// the higher relief shows. Far off each soil is its mean colour, by its share, and no picture is read.
//
// WHAT IT COSTS is the pictures' reads and how much a pixel must hold at once: one that holds twice the numbers runs with half as many
// beside it (the plan's T1). So the rock is worked out once, for one biome; one soil is read after another; nothing is kept in a list.
uniform sampler2DArray bs_c : source_color, filter_linear_mipmap_anisotropic, repeat_enable;     // hue times tone, a: relief
uniform sampler2DArray bs_n : filter_linear_mipmap_anisotropic, repeat_enable;                   // lean u, lean v, roughness, occlusion
uniform sampler2D bs_map_id : filter_nearest, repeat_disable;     // the control map: r the border's row, g the distance to the line
uniform sampler2D bs_map : filter_linear, repeat_disable;         // the same map: b dished, a rain
uniform sampler2D bs_climate : filter_linear, repeat_disable;     // over the same box: r the height snow lies from, g the woods' share, b how high they reach, a 1 where they keep off the lake's flats
uniform sampler2D bs_ice_map : filter_linear, repeat_disable;     // and r how much of the year-round snow is a glacier's, g the ore in its ice
uniform vec4 bs_box = vec4(0.0, 0.0, 1.0, 1.0);                   // where it begins in the scene frame, and 1 over its size
uniform sampler2D bs_rules : filter_nearest, repeat_disable;      // the table (krator/biome_soils.gd table())
uniform float bs_cell = 64.0;                                     // the map's cell, metres
uniform int bs_pairs = 0;                                         // the table's row where the borders begin
uniform int bs_wide_at = -1;                                      // the pictures' layer with the scanned rock wall, the next two a meadow and a stony slope; -1: none
uniform float bs_open_from = 24.0;                                // metres: from here on open ground is read from the wide pictures too, wholly at 3.3 times as far
uniform float bs_sheen = 0.35;                                       // how much of its sheen a dry soil keeps, and how much brighter it gets as it turns its edge to an eye
uniform float bs_back = 0.25;                                        // with the sun behind it: es_ground.gdshader's light() (--old-ground-light: 1 and 2, a smooth sheet's)
uniform float bs_crumbs = 1.0;                                    // near the eye the soils' edges crumble by their reliefs; 0: cut clean, as they were (--hard-edges)
#ifdef BIOME_SOILS_MAPS
uniform int bs_debug = 0;                                         // 1 the biomes and their line, 2 the soils' slots, 3 dished
#endif

const vec3 BS_LUM = vec3(0.2126, 0.7152, 0.0722);
const float BS_SPREAD = 0.0793;      // of the far woods' three octaves: 0.5 + this times log((1 - s) / s) is over in s of the ground
const float BS_PATCH = 0.085;        // the same of the patches (krator/biome_soils.gd patch_level), and of the grass, each with its edge
const float BS_GRASS = 0.100;
const float BS_TONES = 0.10;         // half as far, at least, as one tone of a jointed or a banded rock turns into the next (of the whole rock's 1)

struct BsGround {
	vec3 alb;
	vec3 lean;      // how the soils' grain and the rock's own ledges and blocks turn the light, world: +y where a lip turns up to it
	float rough;
	float occ;
	float rock;     // how much of the pixel is rock
	vec3 rockc;     // the rock's colour here
	float sward;    // how much of it is grass
	float lush;
	float woods;    // the share of the ground under far woods
	float snow_y;   // the height snow lies from, and how much of it the year's rain can keep
	float snow_k;
	float grain;    // the rock picture's light and dark, about 1
	float slow;     // slow light and dark from 40 m down to one, about 0: it breaks up the snow's edge too
	float shelf;    // how much of a shelf the rock makes here, for snow to lie on; none where a ledge is a pixel or two tall
#ifdef BIOME_SOILS_MAPS
	vec3 dbg;
#endif
#ifdef NEAR_LIE
	int s1;         // the two soils that lie here (a row times 64 and a column), how much of the second, how much of it shows at this very place, and their relief
	int s2;
	float share;
	float over;
	float h;
	float trod;     // how trodden the place is, and the metres to a way's middle as its worn edge has them (99: none near; a track's as if it were a trail's width)
	float way;
	int row_a;      // the two biomes, and how much of the place each of their soils would have if its edge were a stride wide (floor, patches, hollow, slope;
	int row_b;      // scree, high ground, rock, grass): what stands or sinks with its soil goes by these, for cut off at the soil's own edge it is a wall
	vec4 wide_a[2];
	vec4 wide_b[2];
#endif
};

vec4 bs_t(int col, int row) { return texelFetch(bs_rules, ivec2(col, row), 0); }

// a field finer than the pixels (pxm metres each) is its mean, .5: otherwise it glitters
float bs_vn(vec2 p, float per_px) { return per_px > 0.7 ? 0.5 : mix(vn(p), 0.5, smoothstep(0.30, 0.70, per_px)); }
// a noise of two sizes, for what a whole wall is stained with: its small cells until a pixel is `turn` of one, down to its mean there, and then up out
// of it with cells `big` times the size. (From a kilometre off the small ones alone were a speckle, and with none the wall was one flat paint)
float bs_vn2(vec2 p, float per_px, float turn, vec2 big) {
	bool large = per_px > turn;
	float k = large ? smoothstep(turn, 1.7 * turn, per_px) * (1.0 - smoothstep(0.30, 0.70, per_px / big.x)) : 1.0 - smoothstep(0.55 * turn, turn, per_px);
	return mix(0.5, vn(large ? p / big + vec2(3.1, 7.7) : p), k);
}
// the same in x, to the bit, and in yz how it rises along p. (A slope told from one pixel to the next is no slope on a hillside running away
// from the eye: the two steps lie almost along each other there, and it stood on its head from one row of pixels to the next, a comb)
vec3 bs_vng(vec2 p, float per_px) {
	if (per_px > 0.7) {
		return vec3(0.5, 0.0, 0.0);
	}
	vec2 i = floor(p);
	vec2 f = p - i;
	vec2 u = f * f * (3.0 - 2.0 * f);
	uint x0 = uint(int(i.x) * 73856093);
	uint x1 = x0 + 73856093u;
	uint z0 = uint(int(i.y) * 19349663);
	uint z1 = z0 + 19349663u;
	float a = hsh_fin(x0 ^ z0);
	float b = hsh_fin(x1 ^ z0);
	float c = hsh_fin(x0 ^ z1);
	float d = hsh_fin(x1 ^ z1);
	vec2 e = vec2(mix(a, b, u.x), mix(c, d, u.x));
	float gone = smoothstep(0.30, 0.70, per_px);
	return vec3(mix(mix(e.x, e.y, u.y), 0.5, gone), 6.0 * (1.0 - gone) * f * (1.0 - f) * vec2(mix(b - a, d - c, u.y), e.y - e.x));
}

// a crack's dark line, d metres from it, w metres wide: never drawn thinner than the pixels (px metres each), only fainter
float bs_crack(float d, float w, float px) {
	float s = max(w, px);
	return w / s * (1.0 - smoothstep(0.3 * s, s, d));
}

// the bed, the sheet or the band at this place of a rock face: its colour (linear), w: 1 where the row's second picture shows; face: how
// its ledges and slabs lean out of the wall, so a cliff takes the light in steps (it stands in for the ground's own bump of a sheer face)
// pxm, pxy: the metres in a pixel along the ground and up a face
vec4 bs_bed(int row, vec3 ps, vec3 nrm, float pxm, float pxy, out vec3 face, out float shelf) {
	vec4 rk = vec4(bs_t(19, row).r, 0.0, bs_t(32, row).zw);                // the second picture's share, a bed's height, the style
	float cap = smoothstep(bs_t(19, row).g, bs_t(19, row).b, ps.y);       // how much of the wall is the first bed's here: a cap over the rest
	float u;
	float m = rk.z;
	float far = smoothstep(0.35, 0.95, (rk.w > 0.5 ? pxy : pxm) / m);      // a bed under a pixel or two: the beds' mean
	// along the wall: of two level directions the nearer one, so a face is crossed by one set of joints and never swims with its normal
	// (where a wall turns from one to the other the two sets meet on a line that wanders, not on a plumb one)
	bool one_way = abs(nrm.z * 0.77 - nrm.x * 0.64) - abs(nrm.x * 0.77 + nrm.z * 0.64) > 0.26 * vn(vec2((ps.x + ps.z) / (2.2 * m), ps.y / (1.6 * m))) - 0.13;
	float as = one_way ? dot(ps.xz, vec2(0.77, 0.64)) : dot(ps.xz, vec2(-0.64, 0.77));
	float wob = bs_vn(vec2(as / (0.80 * m) + 3.0, ps.y / (1.1 * m)), pxm / (0.80 * m)) - 0.5;      // what no joint and no ledge runs straight through
	face = vec3(0.0);
	shelf = 1.0 - smoothstep(0.04, 0.14, pxy / m);
	// what the water leaves: dark streaks its whole height down a face, and the colour of a bed over the one below it
	float run = bs_vn(vec2(as * 0.86 + 3.0, ps.y * 0.047), pxm * 0.86);
	float streaks = 1.0 - 0.20 * smoothstep(0.27, 0.56, bs_vn(vec2(as * 0.33, ps.y * 0.021), pxm * 0.33) * run);
	float shade;
	float lean;      // along the wall
	float u_over = -1.0;
	float wash = 0.0;
	float dike = 0.0;
	if (rk.w > 0.5) {
		// beds: uneven in thickness (the warp of the height stays rising, so none doubles back), dipping a little, some joined to the
		// one below; a dark parting between them near the eye
		float y = ps.y + 0.013 * (0.6 * ps.x - 0.8 * ps.z) + m * (1.2 * vn(vec2(ps.y / (m * 3.1), 11.0)) + 2.6 * vn(vec2(ps.y / (m * 13.0), 23.0)));
		y += (vn(ps.xz * 0.009 + vec2(7.9, 1.3)) - 0.5) * 1.6 * m + (vn(ps.xz * 0.043 + vec2(3.3, 8.3)) - 0.5) * 0.5 * m + wob * 0.10 * m;
		float ph = y / m;
		float ui = floor(ph);
		float bf = ph - ui;
		bool j0 = hsh(vec2(ui, 29.0)) < 0.40;
		bool j1 = hsh(vec2(ui + 1.0, 29.0)) < 0.40;
		float bi = j0 ? ui - 1.0 : ui;
		// steep joints cut a hard bed at its own places, a few close together and then none for a while, with the bed's own lean (here for
		// their noise: what follows is only sums)
		float wd = m * (0.5 + 1.3 * hsh(vec2(bi, 61.0)));
		float jx = (as + wob * 0.30 * m + (0.385 * wd / m - 0.442) * ps.y) / wd + 40.0 * hsh(vec2(bi, 83.0));
		jx += 0.85 * vn(vec2(jx * 0.71, bi * 3.7));
		u = hsh(vec2(bi, 41.0));
		u_over = hsh(vec2(ui + 1.0, 41.0));
		// (the cap comes in by whole beds, more and more of them)
		u *= step(cap, hsh(vec2(bi, 47.0)) - 1.0e-4);
		u_over *= step(cap, hsh(vec2(ui + 1.0, 47.0)) - 1.0e-4);
		wash = j1 ? 0.0 : 0.62 * smoothstep(0.35, 1.0, bf) * smoothstep(0.25, 0.70, run + 0.5 * wob);
		shade = 0.86 + 0.26 * hsh(vec2(bi, 17.0));
		shade = mix(shade, 0.98, max(far, 0.5 * smoothstep(0.05, 0.20, pxy / m)));
		// a hard bed stands out of the wall, a soft one slopes back under it: its slope takes the light, its top lies in the shade of the
		// bed above, and a hard bed's lip is worn round. By fives they make benches, which still show from afar
		float hard = hsh(vec2(bi, 71.0));
		float over = j1 ? 0.0 : hsh(vec2(ui + 1.0, 71.0)) - hard;
		over += 0.30 * sign(over);
		float near = 1.0 - smoothstep(0.15, 0.50, pxy / m);
		float top = smoothstep(0.62, 1.0, bf);
		face.y = (0.70 * (1.0 - smoothstep(0.10, 0.60, hard)) + 1.50 * max(-over, 0.0) * top - 0.80 * max(over, 0.0) * top - (j0 ? 0.0 : 0.40 * hard * (1.0 - smoothstep(0.0, 0.22, bf)))) * near;
		shade *= 1.0 - 0.72 * min(max(over, 0.0), 1.0) * top * near;
		float bg = fract(ph / 5.0);
		// (each comes and goes along its wall: every one of them drawn from end to end, with the snow on it, a cliff was a striped awning. And its
		// lip is a step: three pixels a bench it was a hatching of lit and dark ones)
		float ledge = 1.25 * smoothstep(0.26, 0.66, vn(vec2(as / (18.0 * m) + 5.0, floor(ph / 5.0) * 0.73)));
		face.y += (0.50 * smoothstep(0.66, 1.0, bg) - 0.40 + 0.40 * smoothstep(0.0, 0.30, bg)) * ledge * (1.0 - smoothstep(0.08, 0.26, pxy / (5.0 * m)));
		// (the snow on it goes by the time it is some lines of pixels: ruled across a rib of coloured beds they cut it into tiles)
		shelf = 1.50 * max(-over, 0.0) * top * shelf + 0.50 * ledge * smoothstep(0.66, 1.0, bg) * (1.0 - smoothstep(0.02, 0.07, pxy / (5.0 * m)));
		float ji = floor(jx);
		float r = hsh(vec2(ji, bi)) - 0.5;
		float fd = smoothstep(0.25, 0.75, hard) * (1.0 - smoothstep(0.20, 0.70, pxm / wd));
		lean = r * 0.34 * fd + wob * 0.50 * near;
		float crack = max(j0 ? 0.0 : bs_crack(bf * m, 0.05 * m, pxy), j1 ? 0.0 : bs_crack((1.0 - bf) * m, 0.05 * m, pxy));
		// (a third of them gape, and seldom from the bed's foot to its lip: all drawn, end to end and evenly, they were posts in a wall)
		float jn = floor(jx + 0.5);
		float gape = smoothstep(-0.02, 0.20, wob + 0.5 * hsh(vec2(jn, bi)) - 0.25);
		crack = max(crack, 0.9 * fd * gape * bs_crack(abs(jx - jn) * wd, 0.04 * m, pxm));
		shade *= (1.0 + 0.10 * r * fd) * (1.0 - (bs_wide_at < 0 ? 0.40 : 0.16) * crack);
	} else {
		// (a round noise cut at a level draws rings on a face, so both of these are drawn out long, two of them across each other so a
		// face that runs along one still has the other)
		float f;
		if (rk.w < -0.5) {
			// banded: light and dark lenses along one dip, folded a little
			float v = ps.y + 0.30 * ps.x - 0.20 * ps.z + (vn(ps.xz * 0.35 / m + vec2(3.7, 6.1)) - 0.5) * 1.5 * m;
			float w = 0.80 * ps.x + 0.60 * ps.z;
			f = 0.46 * bs_vn(vec2(w / (6.0 * m), v / (0.90 * m)), pxy / (0.90 * m)) + 0.32 * bs_vn(vec2(w / (2.6 * m) + 9.1, v / (0.30 * m)), pxy / (0.30 * m))
				+ 0.22 * bs_vn(vec2(w / (0.9 * m) + 4.3, v / (0.10 * m)), pxy / (0.10 * m));
		} else {
			// jointed: steep sheets and dikes, each face of them stained its whole height
			float a = 0.77 * ps.x + 0.64 * ps.z + 0.16 * ps.y;
			float c = 0.77 * ps.z - 0.64 * ps.x - 0.11 * ps.y;
			f = 0.42 * bs_vn2(vec2(a / (0.90 * m), ps.y / (5.0 * m) + 5.3), pxm / (0.90 * m), 0.24, vec2(4.6, 5.2))
				+ 0.36 * bs_vn2(vec2(c / (0.40 * m), ps.y / (2.8 * m) + 2.7), pxm / (0.40 * m), 0.24, vec2(4.2, 6.0))
				+ 0.22 * bs_vn2(vec2((a + c) / (0.12 * m) + 7.7, ps.y / (0.9 * m)), pxm / (0.12 * m), 0.60, vec2(17.0, 14.0));
		}
		// steep joints in uneven sheets, some joined, that wander and die out; here and there a slab has broken off and left a ledge
		float own = rk.w < -0.5 ? 0.55 : 1.0;
		float wd = 0.62 * m / own;
		float jx = (as + 0.16 * ps.y + wob * 0.30 * m) / wd + 0.24 * abs(fract(ps.y / (1.7 * m) + 2.6 * wob) - 0.5);      // (and jogs)
		jx += 1.9 * vn(vec2(jx * 0.23, ps.y / (11.0 * m) + 4.0));
		float ji = floor(jx);
		float jf = jx - ji;
		bool g0 = hsh(vec2(ji, 19.0)) < 0.36;
		bool g1 = hsh(vec2(ji + 1.0, 19.0)) < 0.36;
		float si = g0 ? ji - 1.0 : ji;
		// (a joint opens, closes and opens again on its way up, and a ledge breaks off before it has crossed its slab: outlined all
		// round, every slab was a block in a wall)
		float gone = smoothstep(0.38, 0.80, vn(vec2(ji * 3.1 + 0.5, ps.y / (1.3 * m))));
		if (rk.w > -0.5) {
			// the second rock of a jointed one (the marble, the ore, the polished fault) also runs in broken sheets, as dikes and veins do
			dike = hsh(vec2(si, 33.0)) < rk.x ? smoothstep(0.42, 0.58, vn(vec2(si * 3.7 + 0.5, ps.y / (3.0 * m))) + 0.35 * wob) : 0.0;
		}
		float hs = hsh(vec2(si, 7.0));
		float tall = (1.6 + 3.4 * hs) * m;
		float jy = (ps.y + (hs - 0.5) * 1.1 * as + wob * 0.35 * m) / tall + 7.0 * hsh(vec2(si, 5.0));
		float ki = floor(jy);
		float kf = jy - ki;
		float r = hsh(vec2(si, ki)) - 0.5;
		float rs = hsh(vec2(si, 77.0)) - 0.5;
		// (each slab leans its own way and takes the light so: a cliff's grain from its foot, and from a kilometre off a mosaic of tiles. There the
		// wall's own ribs carry it, and the slabs only a third)
		float fd = own * (1.0 - smoothstep(0.20, 0.70, pxm / wd)) * mix(1.0, 0.34, smoothstep(0.03, 0.13, pxm / wd));
		float fe = own * (1.0 - smoothstep(0.05, 0.20, pxm / wd));      // (a slab's worn edge is a tenth of it: thinner than a pixel it was drawn in dots)
		float fl = own * (1.0 - smoothstep(0.06, 0.22, pxy / m));
		float edge = 1.0 - smoothstep(0.0, 0.30, g0 ? 1.0 : jf) + (g1 ? 0.0 : smoothstep(0.70, 1.0, jf));      // each slab is worn round toward its joints
		float cut = hsh(vec2(si + 9.0, ki)) < 0.45 ? smoothstep(1.0 - 0.45 * m / tall, 1.0, kf) : 0.0;          // a ledge at its top, or none
		float cut0 = hsh(vec2(si + 9.0, ki - 1.0)) < 0.45 ? 1.0 - smoothstep(0.0, 0.22 * m / tall, kf) : 0.0;     // the shade over the ledge below
		// (from a kilometre off the uneven face is the land's own, not this one's: it was a knitted cloth)
		lean = (0.42 * rs + 0.26 * r) * fd + (jf - 0.5) * edge * 0.75 * fe + wob * 0.62 * (1.0 - far) * mix(1.0, 0.22, smoothstep(0.045, 0.15, pxm / m));
		face.y = (0.75 * cut - 0.30 * cut0) * fl + 0.24 * r * fd;
		shelf *= 0.75 * cut * own;
		float crack = max((g0 && jf < 0.5) || (g1 && jf >= 0.5) ? 0.0 : gone * bs_crack(min(jf, 1.0 - jf) * wd, (0.02 + 0.05 * gone) * m, pxm),
			0.5 * cut0 * step(0.001, fd) * smoothstep(-0.10, 0.25, wob + 0.7 * (hs - 0.5)) * bs_crack(kf * tall, 0.07 * m, pxy));
		shade = (1.0 + (0.16 * rs + 0.08 * r) * fd) * (1.0 - (bs_wide_at < 0 ? 0.55 : 0.18) * fd * crack);     // (a scanned face has its own)
		u = smoothstep(0.22, 0.78, f + rs * 0.12 * fd);
	}
	face.xz = one_way ? vec2(0.77, 0.64) * lean : vec2(-0.64, 0.77) * lean;
	vec4 upto = bs_t(39, row);      // the shares added up: the first bed's, two's, three's; w: the bed the second picture lies on
	int at = u < upto.x ? 0 : (u < upto.y ? 1 : (u < upto.z ? 2 : 3));
	vec3 c;
	if (rk.w > 0.5) {
		c = bs_t(27 + at, row).rgb;
		if (wash > 0.0) {
			c = mix(c, bs_t(u_over < upto.x ? 27 : (u_over < upto.y ? 28 : (u_over < upto.z ? 29 : 30)), row).rgb, wash);
		}
	} else {
		// (no steps in these two: a colour turns slowly into the next, dark to light, the order krator/biome_soils.gd bed_order() gives
		// them, and as far on one side of its limit as on the other, so a twentieth of blue stays a twentieth)
		vec4 s = vec4(upto.x, upto.y - upto.x, upto.z - upto.y, 1.0 - upto.z);
		vec3 half_w = max(0.5 * min(s.xyz, s.yzw), vec3(BS_TONES));
		vec3 k = clamp((vec3(u) - upto.xyz) / (2.0 * half_w) + 0.5, 0.0, 1.0);
		c = mix(bs_t(27, row).rgb, bs_t(28, row).rgb, k.x);
		c = mix(c, bs_t(29, row).rgb, k.y);
		c = mix(c, bs_t(30, row).rgb, k.z);
		if (dike > 0.0) {
			c = mix(c, bs_t(27 + int(upto.w + 0.5), row).rgb, 0.5 * dike);
		}
	}
	// (one rock's own tones differ less than two rocks' do: a jointed one keeps two thirds of the difference)
	bool jointed = rk.w <= 0.5 && rk.w > -0.5;
	vec3 mean = mix(bs_t(40, row).rgb, bs_t(27, row).rgb, cap);
	c = mix(c, mean, max(far, jointed ? 0.33 : 0.0));
	if (jointed) {
		// (its stains stand upright on a wall; on a slope they cross the fall of the land, and from a kilometre off they were blots, a leopard's
		// coat: there they keep their hue and nearly lose their dark, and the slope's own gullies draw it)
		c *= mix(1.0, dot(mean, BS_LUM) / max(dot(c, BS_LUM), 0.001), 0.80 * smoothstep(0.045, 0.15, pxm / m) * smoothstep(0.22, 0.46, nrm.y));
	}
	return vec4(c * shade * streaks, (jointed ? dike > 0.5 : at == int(upto.w + 0.5)) && far < 0.5 ? 1.0 : 0.0);
}

// GULLIES down a slope: a wave from each corner of the cell, all with their crests down the fall line and each begun where chance has it, blended as
// the noise blends its corners: where two disagree a gully forks or ends. p: the place in cells one gully wide, ac: the way across the slope.
// Gives the wave's cosine (1 on the spur, -1 in the gully's floor) and its sine
vec2 bs_gully(vec2 p, vec2 ac) {
	vec2 i = floor(p);
	vec2 f = p - i;
	vec2 u = f * f * (3.0 - 2.0 * f);
	uint x0 = uint(int(i.x) * 73856093);
	uint x1 = x0 + 73856093u;
	uint z0 = uint(int(i.y) * 19349663);
	uint z1 = z0 + 19349663u;
	vec4 turn = 6.2831853 * (vec4(hsh_fin(x0 ^ z0), hsh_fin(x1 ^ z0), hsh_fin(x0 ^ z1), hsh_fin(x1 ^ z1)) + dot(f, ac) - vec4(0.0, ac.x, ac.y, ac.x + ac.y));
	vec4 w = vec4((1.0 - u.x) * (1.0 - u.y), u.x * (1.0 - u.y), (1.0 - u.x) * u.y, u.x * u.y);
	vec2 cs = vec2(dot(cos(turn), w), dot(sin(turn), w));
	return cs / (0.25 + 0.75 * length(cs));
}

// a slope's gullies, three sets of them. (A ridged noise cut at its middle was loops, their rims a razor's edge that broke up in steps. Water runs
// down: each set here lies along the fall of the land as the wider sets have already cut it, so the small ones run into the large from both
// sides, deep on their spurs and all but filled in their floors, and whole stretches are cut deeper than others.) q: the scene's place, macro:
// the ground's broadest light and dark, px: the pixel's size along the ground, has: x and z how far the two wider sets and the small one stand here in
// the land itself (krator/land_shape.gd), y how deep in those the place lies. xy: which way they tilt the slope, z: how far down one the place lies
vec3 bs_gullies(vec2 q, vec3 nrm, float macro, float px, vec3 has) {
	float cav = has.y - 0.15;
	vec2 way = nrm.xz / max(nrm.y, 0.2);
	vec2 cut = vec2(0.0);
	float spur = 0.62 * (0.35 + 0.81 * smoothstep(0.30, 0.62, macro));
	for (int oc = 0; oc < 3; oc++) {
		float wl = oc == 0 ? 180.0 : (oc == 1 ? 64.0 : 24.0);   // 24 m: the rills a walker crosses
		float raa = 1.0 - smoothstep(0.12, 0.4, px / wl);
		if (raa <= 0.0) {
			break;
		}
		raa *= 1.0 - (oc < 2 ? has.x : has.z);
		if (raa <= 0.0) {
			continue;   // (what stands need not be painted)
		}
		vec2 ac = normalize(vec2(-way.y, way.x) + vec2(1e-5, 0.0));
		vec2 cs = bs_gully(q / wl + vec2(41.0, 3.0) * float(oc + 1) + (macro - 0.5) * vec2(1.1, -0.85), ac);
		vec2 d = ac * (cs.y / (1.25 + cs.x) * raa * spur * (oc == 0 ? 1.1 : (oc == 1 ? 0.74 : 0.44)));
		cut += d;
		way += d;
		cav += (0.5 - 0.5 * cs.x) * (oc == 0 ? 0.55 : (oc == 1 ? 0.35 : 0.18)) * raa;
		spur *= oc == 0 ? 0.775 + 0.225 * cs.x : 0.725 + 0.275 * cs.x;
	}
	return vec3(cut, cav);
}

// THE WIDE PICTURES (tools/hero_ground/bake_wide.py): what the ground has between the grain of its pictures and the land's own posts, 16 m apart. With
// nothing there a cliff was a curtain with beds painted on it, and a hillside past the last drawn blade was airbrushed. Layers: 0 a rock wall, the hero
// slice's own scanned cliff, 1 a meadow's hummocks and tussocks, 2 a stony slope. One picture at four sizes, a tile of it 43 m across, 168, 654 and
// 2550, three of them at a time by the metres in a pixel: so a wall has its blocks at one's feet and its buttresses from over a valley, and nothing
// swells or shrinks as one walks. Each a lean, a light and dark, and how open to the sky it lies, all of them round their own means.

// the open ground's reading: from above where it is level. (Seen along its valley a hillside is four times foreshortened and more, and what is round on
// the map is a brush stroke there. So on a slope the picture lies by its height and along its contours, drawn out twice as long as high, as a
// hillside's own ledges and sheep walks run.) One passes into the other over some ten degrees, and one that looks between two sides is read from both.
// (And at the size at which its hummocks and stones are a few pixels wide: as large as its own pixels allow they were forty, one to a run of rubble, so
// red screes lay flat on the hill and turf was painted with a broad brush)
// xy: how it leans, as the world lies (x, z), z its light and dark, w how open it lies; all of them round 0
vec4 bs_open(int layer, vec3 ps, vec3 nrm, uvec3 grad) {
	float level = smoothstep(0.89, 0.965, nrm.y);
	float turn = smoothstep(-0.13, 0.13, abs(nrm.x) - abs(nrm.z));      // 1: from the east
	vec3 way = vec3(level, (1.0 - level) * vec2(1.0 - turn, turn));
	way /= length(way);      // (two laid over each other blur: so much stronger each)
	vec4 s = vec4(0.0);
	for (int k = 0; k < 9; k++) {
		int side = k / 3;
		float w = side == 0 ? way.x : (side == 1 ? way.y : way.z);
		if (w < 0.02) {
			continue;
		}
		vec2 at = ps.xz;
		vec2 gx = unpackHalf2x16(grad.x);
		vec2 gy = unpackHalf2x16(grad.y);
		if (side > 0) {
			vec2 up2 = unpackHalf2x16(grad.z);
			at = vec2(side == 2 ? at.y : at.x, ps.y) * vec2(0.6, 1.2);
			gx = vec2(side == 2 ? gx.y : gx.x, up2.x) * vec2(0.6, 1.2);
			gy = vec2(side == 2 ? gy.y : gy.x, up2.y) * vec2(0.6, 1.2);
		}
		float l = clamp((0.5 * log2(max(length(gx) * length(gy), 1.0e-6)) + 0.55) / 1.963, 0.0, 1.999);
		int n = k - 3 * side;
		w *= n == 0 ? 1.0 - fract(l) : (n == 1 ? 1.0 : fract(l));
		// (and what is still drawn out thin, the level ground far off, only hints at it)
		w *= 0.3 + 0.7 * smoothstep(0.10, 0.45, 2.0 * abs(gx.x * gy.y - gx.y * gy.x) / (dot(gx, gx) + dot(gy, gy)));
		// (rubble's broadest reading is drawn out down the slope instead, in runs, as it comes down)
		vec2 per = exp2(-1.963 * (float(n) + floor(l))) / 43.0 * (side > 0 && layer + n == 4 ? vec2(7.0, 0.6) : vec2(1.0));
		vec4 v = (textureGrad(bs_n, vec3(at * per + vec2(0.37, 0.61) * float(n), float(bs_wide_at + layer)), gx * per, gy * per)
			- vec4(0.5, 0.5, 0.5, layer == 1 ? 0.600 : 0.698)) * w;
		if (side == 0) {
			s.xy += 2.0 * v.xy;
		} else {
			s.xy += (side == 2 ? vec2(0.0, v.x) : vec2(v.x, 0.0)) - 2.0 * v.y * normalize(nrm.xz);
		}
		s.zw += v.zw;
	}
	return s;
}

// the wall's reading: from the side it looks to. One that looks between the two is read from both, and over some fifteen degrees the one passes into the
// other: cut from one to the other a wall that runs just there hung in strips, like torn posters. What it finds, packed: how it leans, as the world lies
// (x, z; y), and its light, 1 on the whole
uvec2 bs_face(vec3 ps, vec3 nrm, uvec3 grad, float much) {
	float turn = smoothstep(-0.13, 0.13, abs(nrm.x) - abs(nrm.z));      // 1: from the east
	vec2 way = vec2(1.0 - turn, turn) * (much / length(vec2(1.0 - turn, turn)));      // (two laid over each other blur: so much stronger each)
	vec3 lean = vec3(0.0);
	vec2 rest = vec2(0.0);
	for (int k = 0; k < 6; k++) {
		bool east = k > 2;
		float w = east ? way.y : way.x;
		if (w < 0.01) {
			continue;
		}
		vec2 gx = vec2(east ? unpackHalf2x16(grad.x).y : unpackHalf2x16(grad.x).x, -unpackHalf2x16(grad.z).x);
		vec2 gy = vec2(east ? unpackHalf2x16(grad.y).y : unpackHalf2x16(grad.y).x, -unpackHalf2x16(grad.z).y);
		float l = clamp((0.5 * log2(max(length(gx) * length(gy), 1.0e-6)) + 2.55) / 1.963, 0.0, 1.999);
		int n = east ? k - 3 : k;
		w *= n == 0 ? 1.0 - fract(l) : (n == 1 ? 1.0 : fract(l));
		float per = exp2(-1.963 * (float(n) + floor(l))) / 43.0;
		vec4 v = (textureGrad(bs_n, vec3(vec2(east ? ps.z : ps.x, -ps.y) * per + vec2(0.37, 0.61) * float(n), float(bs_wide_at)), gx * per, gy * per)
			- vec4(0.5, 0.5, 0.5, 0.568)) * w;
		lean += 2.0 * vec3(east ? 0.0 : v.x, v.y, east ? v.x : 0.0);
		rest += v.zw;
	}
	return uvec2(packHalf2x16(lean.xz), packHalf2x16(vec2(lean.y, clamp(1.0 + 0.95 * rest.y, 0.30, 1.35) * (1.0 + 1.5 * rest.x))));
}

struct BsSoil {
	vec3 c;      // its colour
	float h;     // its relief here, 0 to 1
	vec4 g;      // its grain's lean along the picture, roughness, occlusion
};

// one soil's picture at a place: rgb its tone and hue, a its relief. t0: its row's first texel (picture, tiles a metre, how much of the
// picture's own hue stays, tiles a metre of the wide reading); gx, gy: the place's screen derivatives
vec4 bs_read(vec4 t0, vec2 uv, vec2 gx, vec2 gy, float eye) {
	float wide = smoothstep(6.0, 40.0, eye) * 0.5 + 0.5 * smoothstep(160.0, 300.0, eye);
	vec4 c = vec4(0.0);
	if (wide < 1.0) {
		c = textureGrad(bs_c, vec3(uv * t0.y, t0.x), gx * t0.y, gy * t0.y) * (1.0 - wide);
	}
	if (wide > 0.0) {
		c += textureGrad(bs_c, vec3(uv * t0.w + vec2(0.37, 0.61), t0.x), gx * t0.w, gy * t0.w) * wide;
	}
#ifdef NEAR_GROUND
	// (at one's feet a picture's own pixels show: its smaller self, a third as wide and turned about, is laid into it)
	float close = 1.0 - smoothstep(2.2, 5.5, eye);
	if (close > 0.0) {
		vec4 f = textureGrad(bs_c, vec3(vec2(-uv.y, uv.x) * t0.y * 3.0 + vec2(0.21, 0.73), t0.x), vec2(-gx.y, gx.x) * t0.y * 3.0, vec2(-gy.y, gy.x) * t0.y * 3.0);
		c.rgb *= mix(1.0, clamp(dot(f.rgb, BS_LUM) / 0.42, 0.40, 1.90), 0.55 * close);
		c.a += (f.a - 0.5) * 0.30 * close;
	}
#endif
	return c;
}

// the biome's colours, dk to lt, over the picture's tone, a share of its own hue left in; linear, so its mips keep its mean
vec3 bs_dye(vec3 c, vec3 dk, vec3 lt, float keep) {
	float t = dot(c, BS_LUM);
	vec3 g = mix(dk, lt, t);
	return mix(g, c / max(t, 1.0e-3) * dot(g, BS_LUM), keep * smoothstep(0.0, 0.05, t));
}

// its grain: the lean along the picture, roughness, occlusion
vec4 bs_grain(vec4 t0, float rough, vec2 uv, vec2 gx, vec2 gy, float eye, float detail) {
	vec4 g = vec4(0.0, 0.0, rough, 1.0);
	if (detail > 0.0) {
		vec4 n = textureGrad(bs_n, vec3(uv * t0.y, t0.x), gx * t0.y, gy * t0.y);
		g = vec4(clamp(n.rg * 2.0 - 1.0, vec2(-1.0), vec2(1.0)) * detail, mix(g.zw, n.ba, detail));
#ifdef NEAR_GROUND
		// (and its lean with it, 5 mm of ground to a pixel or less)
		float close = 1.0 - smoothstep(0.0022, 0.0060, max(length(gx), length(gy)));
		if (close > 0.0) {
			vec4 f = textureGrad(bs_n, vec3(vec2(-uv.y, uv.x) * t0.y * 3.0 + vec2(0.21, 0.73), t0.x), vec2(-gx.y, gx.x) * t0.y * 3.0, vec2(-gy.y, gy.x) * t0.y * 3.0);
			vec2 l = f.rg * 2.0 - 1.0;
			g.xy += vec2(l.y, -l.x) * 0.55 * close * detail;
			g.w *= mix(1.0, f.a, 0.5 * close);
		}
#endif
	}
	// (and the wide reading's, whose stones are hummocks and whose cracks are runnels: what a plain has between the last blade that is drawn
	// and where it all runs together. Without it that stretch was painted on)
	float wide = smoothstep(16.0, 60.0, eye) * (1.0 - smoothstep(260.0, 620.0, eye));
	if (wide > 0.0) {
		vec4 n = textureGrad(bs_n, vec3(uv * t0.w + vec2(0.37, 0.61), t0.x), gx * t0.w, gy * t0.w);
		g.xy += (n.rg * 2.0 - 1.0) * wide;
		g.w *= mix(1.0, n.a, wide);
	}
	return g;
}

// a soil by its number (its row times 64 and its column), seen from above; the grass between dry and lush
BsSoil bs_soil(int s, float lush, vec2 uv, uvec3 grad, float eye, float detail) {
	int row = s >> 6;
	int at = s & 63;
	vec4 t0 = bs_t(at, row);
	vec2 gx = unpackHalf2x16(grad.x);
	vec2 gy = unpackHalf2x16(grad.y);
	BsSoil o;
	vec4 c = bs_read(t0, uv, gx, gy, eye);
	o.h = c.a;
	vec4 t2 = bs_t(at + 2, row);
	o.g = bs_grain(t0, t2.a, uv, gx, gy, eye, detail);
	if (at == 24) {
		// (the biome's two greens; what is far from the picture's mean hue, t2, keeps its own: krator/biome_soils.gd table)
		vec3 g = mix(bs_t(37, row).rgb, bs_t(38, row).rgb, lush);
		o.c = bs_dye(c.rgb, g * 0.34, g * 1.92, mix(0.12, t0.z, smoothstep(0.10, 0.55, length(c.rgb / max(dot(c.rgb, BS_LUM), 1.0e-3) - t2.rgb))));
	} else {
		o.c = bs_dye(c.rgb, bs_t(at + 1, row).rgb, t2.rgb, t0.z);
	}
	return o;
}

// where two grounds overlap the one that stands higher shows, grain by grain: how much of the second, by the odds of its share (bs_odds). Its mean is
// the share at any distance: the reliefs of every picture are spread alike (tools/pack_biome_soils.py by_rank), and rough is how much of that spread is
// left in a pixel (grad: the place's derivatives). (By the higher of share times relief, as it was, a soil with a third of the ground showed on a tenth
// of it, and far off on none, and where the second soil changed from one to another the first ran through alone, a thin line)
// crumbs: 1 where the share is one torn into patches already. Its odds climb so fast that the reliefs had a say on two fingers' width of an edge, and
// soils lay on each other like cut paper: there they climb slower, a hand's breadth of the edge crumbles, and a crumb or two lies farther out. (By the
// pixel's metres and not the eye's: a number more held through the reading of the second soil, and the ground at one's feet is past its 95 registers)
float bs_over(float odds, float ha, float hb, uvec3 grad, float crumbs) {
	// (the pictures are read four times finer along a slanting view than across it: the pixel's metres as they see them)
	vec2 foot = vec2(length(unpackHalf2x16(grad.x)), length(unpackHalf2x16(grad.y)));
	float px = max(min(foot.x, foot.y), 0.25 * max(foot.x, foot.y));
	float near = 1.0 - smoothstep(0.015, 0.09, px);      // (past that a stone is no longer seen, and what the relief would draw is its picture's own repeat, a weave)
	float rough = 4.83 * near / (1.0 + 3.2 * px);       // how far two reliefs differ, in the .06 over which one gives way
	odds = mix(clamp(odds, -9.21, 9.21) * sqrt(1.0 + rough * rough), odds / (1.0 + 0.02 * abs(odds)), near * crumbs);
	return 1.0 / (1.0 + exp(-(odds + 28.4 * near * (hb - ha))));
}

// the metres to the line of the pair pr (a, b) at cell coordinates g, by hand: a cell of another pair signs its metres for its
// own two biomes, so a plain filter would draw a line that is not there wherever the pair changes. Its metres are signed again for
// this pair, and a cell of a third biome is left out
float bs_line(vec2 g, int pr, vec2 ab) {
	ivec2 n = textureSize(bs_map_id, 0);
	ivec2 i = ivec2(floor(g - 0.5));
	vec2 f = g - 0.5 - vec2(i);
	float sum = 0.0;
	float got = 0.0;
	for (int k = 0; k < 4; k++) {
		ivec2 o = ivec2(k & 1, k >> 1);
		vec4 t = texelFetch(bs_map_id, clamp(i + o, ivec2(0), n - 1), 0);
		float w = (o.x == 1 ? f.x : 1.0 - f.x) * (o.y == 1 ? f.y : 1.0 - f.y) + 1.0e-4;
		float d = (t.g * 255.0 - 128.0) * 8.0;
		int kr = bs_pairs + int(t.r * 255.0 + 0.5);
		if (kr != pr) {
			vec4 e = bs_t(0, kr);
			float own = d < 0.0 ? e.x : e.y;
			d = own == ab.x ? -abs(d) : abs(d);
			w *= own == ab.x || own == ab.y ? 1.0 : 0.0;
		}
		sum += d * w;
		got += w;
	}
	return got > 0.0 ? sum / got : 0.0;
}

// the two soils that matter, and the share of the next: a number is the soil's row times 64 and its first column
struct BsPick { float w1; float w2; float w3; int s1; int s2; };

void bs_offer(inout BsPick k, float w, int s) {
	if (w > k.w1) {
		k.w3 = k.w2; k.w2 = k.w1; k.s2 = k.s1; k.w1 = w; k.s1 = s;
	} else if (w > k.w2) {
		k.w3 = k.w2; k.w2 = w; k.s2 = s;
	} else {
		k.w3 = max(k.w3, w);
	}
}

// a soil's mean colour, by its number: a border's own soil, the grass between its dry and its lush, or one of the six
vec3 bs_mean(int s, float lush) {
	int row = s >> 6;
	int col = s & 63;
	vec3 m = bs_t(row >= bs_pairs ? 5 : (col == 24 ? 37 : 41 + col / 3), row).rgb;
	return row < bs_pairs && col == 24 ? mix(m, bs_t(38, row).rgb, lush) : m;
}

// how much of the ground the biome's second soil takes here, in patches: drawn out along the wind, its share the rules' at any distance.
// Below nothing (less by the same) where its high soil has none of its scree in them
float bs_patches(int row, vec2 qw, float pxm, float fray
#ifdef NEAR_LIE
		, out float wide
#endif
		) {
	vec4 p3 = bs_t(34, row);
	if (abs(p3.w) > 1.0) {
		float a = bs_t(35, row).w;
		vec2 wn = vec2(cos(a), sin(a));
		qw = vec2(dot(qw, wn) / abs(p3.w), dot(qw, vec2(-wn.y, wn.x)));
	}
	// (its three sizes stand turned against each other, each bent by the next finer one: all three squared to one grid, a plain seen from
	// kilometres off was laid with slabs, straight sides and flat ends)
	vec2 at = qw * p3.z;
	float p8 = bs_vn(mat2(vec2(8.148, 1.584), vec2(-1.584, 8.148)) * at + vec2(7.0, 61.0), pxm * p3.z * 8.3) - 0.5;
	float p2 = bs_vn(mat2(vec2(2.689, -1.086), vec2(1.086, 2.689)) * at + vec2(41.0, 3.0) + p8 * vec2(0.56, -0.42), pxm * p3.z * 2.9) - 0.5;
	float pn = 0.5 * vn(mat2(vec2(0.799, 0.602), vec2(-0.602, 0.799)) * at + vec2(13.0, 29.0) + p2 * vec2(0.56, -0.42)) + 0.25 + 0.30 * p2 + 0.20 * p8;
	float soft = 0.08 * smoothstep(0.2, 0.9, pxm * p3.z * 8.3);      // (the finest noise under a pixel is a softer edge, not a cleaner one)
	float pa = smoothstep(p3.x - soft, p3.y + soft, pn + fray * 0.30);
#ifdef NEAR_LIE
	wide = sign(p3.w) * smoothstep(-0.10, 0.10, pn + fray * 0.30 - 0.5 * (p3.x + p3.y));
#endif
	float pf = smoothstep(0.25, 0.80, pxm * p3.z);
	return sign(p3.w) * (pf > 0.0 ? mix(pa, 1.0 / (1.0 + exp((0.5 * (p3.x + p3.y) - 0.5) / BS_PATCH)), pf) : pa);
}

// (the maps are read again here, a hair to the side of where bs_ground() read them: read at the same place the compiler makes one read of the
// two and holds what the second wants through all that lies between. What is worked out twice in es_ground.gdshader's soils is so for the same)
vec2 bs_again(vec2 q) { return (q + vec2(0.03, 0.05) - bs_box.xy) * bs_box.zw; }

// 1 where the far woods keep off the lake's flats: Xanadu's ground (Erehwon's parkland). The Rift's floor lies lower still, and is all jungle
float bs_flats(vec2 q) { return textureLod(bs_climate, bs_again(q), 0.0).a; }

// the glacier here: x how much of the year-round snow is one, y the ore in it, z how dished the land is (it runs lower down a hollow)
vec3 bs_glacier_at(vec2 q) { return vec3(textureLod(bs_ice_map, bs_again(q), 0.0).rg, textureLod(bs_map, bs_again(q), 0.0).b * 2.0 - 1.0); }

// its look: white firn on the gentle ground, blue ice where it steepens, broken there by cracks across the fall, and in ore country thin
// wandering veins of malachite and azurite in the bared ice. rgb, and how rough. px: the metres in a pixel
vec4 bs_glacier(vec3 ps, vec3 nrm, float up, float ore, float px) {
	vec2 q = ps.xz;
	float drift = 0.65 * vn(q * 0.011 + vec2(8.4, 21.6)) + 0.35 * bs_vn(q * 0.057 + vec2(2.3, 13.7), px * 0.057);
	float bare = clamp(0.85 * smoothstep(0.965, 0.80, up) + 0.35 * smoothstep(0.62, 0.86, drift), 0.0, 1.0);
	vec3 c = mix(vec3(0.66, 0.72, 0.79) * (0.88 + 0.18 * drift), vec3(0.23, 0.43, 0.58) * (0.78 + 0.42 * drift), bare);
	if (ore > 0.0) {
		float v = abs(vn(q * vec2(0.0031, 0.0052) + vec2(41.0, 7.0)) - 0.5);
		vec3 m = mix(vec3(0.05, 0.36, 0.24), vec3(0.05, 0.17, 0.46), smoothstep(0.35, 0.65, vn(q * 0.0017 + vec2(5.0, 29.0))));
		c = mix(c, m, 0.6 * ore * bare * (1.0 - smoothstep(0.010, 0.045, v)));
	}
	// (the cracks follow the contours, in fields, each as long as the ice breaks there)
	float ph = ps.y / 4.5 + 3.0 * vn(q * 0.013 + vec2(1.0, 31.0)) + 0.9 * bs_vn(q * 0.061 + vec2(17.0, 5.0), px * 0.061);
	float field = smoothstep(0.50, 0.70, vn(q * 0.0083 + vec2(12.0, 3.0))) * smoothstep(0.985, 0.93, up);
	float part = smoothstep(0.35, 0.55, bs_vn(q * 0.045 + 13.7 * floor(ph), px * 0.045));
	c = mix(c, vec3(0.045, 0.12, 0.20), 0.8 * field * part * bs_crack(abs(fract(ph) - 0.5) * 4.5 / max(length(nrm.xz), 0.12), 1.1, px));
	return vec4(c, mix(0.62, 0.30, bare));
}

// Soils that share a place lie there in patches, all of one or all of the other: a share laid on as it is, is a wash, an airbrush's, wherever
// the stones are too small to show. So it is torn by a field about 0 (rag), torn times as hard as its own softness: 2.5 near the eye. What of the
// field is finer than a pixel softens the edges instead (left out, they are drawn with a pen, a camouflage), and past it all the share
// itself is laid on. Its mean is the share
// (Its odds first: 0 on a drift's edge, and more the farther in)
float bs_odds(float s, float rag, float torn) {
	s = clamp(s, 1.0e-4, 0.9999);
	return log(s / (1.0 - s)) * sqrt(1.0 + torn * torn) + 9.2 * torn * rag;
}
float bs_torn(float s, float rag, float torn) { return 1.0 / (1.0 + exp(-bs_odds(s, rag, torn))); }

// the same for a share whose limit is broken up by its own noise: only its ramp is made short
float bs_short(float s, float torn) { return clamp((s - 0.5) * (1.0 + 0.67 * torn) + 0.5, 0.0, 1.0); }

// THE SNOW, one for what is painted (esper/es_ground) and for what stands (shaders/near/near_lie). x its odds: 0 on a drift's edge and more the farther
// in; y its share of the country round, before it is torn into drifts. ps: the place in the scene's frame, up: how level it lies, lay: the metres
// of ground in a pixel, far: metres to the eye, soft: half the height the line comes in over, slow: bs_ground's, hollow: more of it in a rill's floor
vec2 bs_snow(vec3 ps, vec3 nrm, float up, float lay, float far, float line, float soft, float k, float slow, float shelf, float hollow) {
	// (four noises, each lying turned against the others and in the scene's own frame: a noise cut at a level shows its grid, and patches had
	// straight sides and flat ends, all one way; and at a rebase every patch moved. The drifts are drawn out along the wind, the small ones bent.
	// And a noise cut at a level breaks into dots, rows of them on ground flat to the eye, once it is but a few pixels long: each goes long before)
	slow *= 1.0 - smoothstep(2.0, 7.0, lay);
	vec2 sway = slow * vec2(0.9, -0.7);
	float broad = vn(mat2(vec2(0.003429, -0.002060), vec2(0.002060, 0.003429)) * ps.xz + vec2(3.0, 9.0));
	float sn = (broad + 0.5 * bs_vn(mat2(vec2(0.008626, 0.016929), vec2(-0.016929, 0.008626)) * ps.xz + vec2(13.0, 5.0) + sway, lay * 0.057) - 0.75) * soft * 1.8;
	// (and the drifts bend with the broad one and are made of two, turned against each other: from kilometres off nothing else is left of the
	// noises, and a drift of one was a slab with square ends)
	vec2 at = mat2(vec2(0.003197, -0.003864), vec2(0.001424, 0.008679)) * ps.xz + vec2(29.0, 3.0) + 0.5 * sway + (broad - 0.5) * vec2(1.6, 1.2);
	float patchy = (bs_vn(at, lay * 0.008) + bs_vn(mat2(vec2(1.0008, 0.7819), vec2(-0.7819, 1.0008)) * at + vec2(7.3, 2.9), lay * 0.0102)) * 0.46 - 0.135
		+ bs_vn(mat2(vec2(0.009456, -0.020932), vec2(0.007388, 0.026792)) * ps.xz + vec2(5.0, 31.0) + sway, lay * 0.10) * 0.35;
	// its edge breaks up from sixteen metres down to one, it stays longest between the swells and in the rills' floors, more of it lies on the
	// side the sun leaves in the shade (the sun stands north, -z), and far off or flat to the eye, where the drifts themselves are a few
	// pixels wide, the edge softens; a dry year keeps none
	patchy += 0.30 * clamp(nrm.z, -0.6, 0.6) - 0.75 * slow + hollow;
	float blur = smoothstep(24.0, 70.0, lay);
	float se = mix(0.05, 0.34, max(smoothstep(1200.0, 6000.0, far), blur));
	float over = ps.y - line;
	float deep = clamp(over / 500.0, 0.0, 1.0);
	// (by the ground's smooth slope: a triangle's own, which up takes on steep land, laid it in panels, a triangle each)
	float su = mix(up, max(nrm.y, 0.0), smoothstep(0.30, 0.53, up));
	float snow = smoothstep(-soft, soft, over + sn) * smoothstep(0.68 - deep * 0.45 - se, 0.68 - deep * 0.45 + se, patchy)
		* pow(smoothstep(0.30, 0.97, su + 0.5 * shelf), 1.6) * k;      // (and on a cliff's ledges)
	// where the rules say it is a glacier it lies whole from the line up, lower down a hollow and higher on a rib, on all but the walls
	vec3 ice = bs_glacier_at(ps.xz);
	if (ice.x > 0.0) {
		// (it breaks off ragged at the wall's lip and at its foot: a slope's own slow ramp drew it as mist)
		float lie = (over + 0.45 * sn) / soft + 0.9 * ice.z - slow + 0.5 * (patchy - 0.5);
		float hang = su - 0.40 * slow + 0.14 * (patchy - 0.5) + 0.05 * ice.z + 0.30 * shelf;
		snow = mix(snow, smoothstep(-1.3 * se, 1.3 * se, lie) * smoothstep(0.545, 0.605, hang), ice.x);
	}
	return vec2(snow > 0.0 ? bs_odds(snow, patchy - 0.5 - 0.6 * slow, 2.2 * (1.0 - smoothstep(3000.0, 12000.0, far)) * (1.0 - blur)) : -99.0, snow);
}

// THE WAYS (krator/land_ways.gd): where feet have worn the turf off. way: 1000 and the metres to the middle of a trail, + on its one hand and - on the
// other, as the land's vertices know them (UV2.y); 0: none comes near this piece of land. fray: how the soils' edges fray at this place. Half
// a way is BS_WAY metres; its edge is as soft as BS_WORN near the eye, and from afar as a pixel, so it thins out there and does not break up.
// 3000 and the metres: a track that beasts have worn (lib/near_ground ng_track), BS_TRACK of that wide and for its width BS_HOOF times as ragged: the turf
// closes over it here and there, and they step off it. (With a trail's own fray in small it was a runner of carpet, one width from end to end)
const float BS_WAY = 1.12;
const float BS_WORN = 0.85;
const float BS_TRACK = 0.17;
const float BS_HOOF = 3.4;
float bs_trod(float way, float fray, vec3 dx, vec3 dy) {
	if (way < 1.0) {
		return 0.0;
	}
	float slim = way > 2000.0 ? BS_TRACK : 1.0;
	float soft = BS_WORN * slim;
#ifndef NEAR_LIE
	// (the metres change by one a metre and no faster. Where they jump, from one arm of a bend to the other or past a trail's end, none runs between)
	// (a track's change up to six a metre: so it narrows where it is lost)
	vec2 g = vec2(abs(dFdx(way)), abs(dFdy(way)));
	float most = (slim < 1.0 ? 6.0 : 1.6) / NG_SHARP;
	if (g.x > most * length(dx.xz) + 3.0e-4 || g.y > most * length(dy.xz) + 3.0e-4) {
		return 0.0;
	}
	soft = max(soft, g.x + g.y);
#endif
	float a = abs(way - (slim < 1.0 ? 3000.0 : 1000.0)) + fray * (slim < 1.0 ? BS_TRACK * BS_HOOF : 1.0);
	float all = slim < 1.0 ? 0.80 : 1.0;      // (beasts leave tufts standing in it)
	slim *= BS_WAY;
	return all * (clamp((slim - a) / soft + 0.5, 0.0, 1.0) - clamp((-slim - a) / soft + 0.5, 0.0, 1.0));
}

// how far a hillside is seen as from afar, its rock, rubble and turf in tongues down the slope (bs_ground)
float bs_aslant(float up, float pxm) {
#ifdef NEAR_LIE
	return 0.0;
#else
	return bs_wide_at < 0 ? 0.0 : smoothstep(0.25, 1.1, pxm) * smoothstep(0.95, 0.88, up);
#endif
}

// the pixel's ground. pw: the place for the textures (camera-tiled), ps: the scene frame's place (the noise and the beds stay put
// through a rebase), dx, dy: the place's screen derivatives, up: how level the ground stands (its sheer faces classed by themselves),
// wet: the vertex's own wetness, detail: how much of the soils' grain turns the light here, broad: the ground's broadest light and dark,
// and how it rises along x and z, way: bs_trod's
BsGround bs_ground(vec3 pw, vec3 ps, vec3 dx, vec3 dy, vec3 nrm, float up, float wet, float eye, float detail, vec3 broad, float way) {
	BsGround o;
	vec2 q = ps.xz;
	// (a brow seen edge on has kilometres in a pixel, and half a float ends at 65,504: past that the readings were no numbers, black specks on far ridges)
	dx = clamp(dx, vec3(-4096.0), vec3(4096.0));
	dy = clamp(dy, vec3(-4096.0), vec3(4096.0));
	// (what must wait for the pictures waits in half the room: here the place's derivatives and the pixel's size along the ground and up a face)
	uvec3 grad = uvec3(packHalf2x16(dx.xz), packHalf2x16(dy.xz), packHalf2x16(vec2(dx.y, dy.y)));
	uint px = packHalf2x16(vec2(max(length(dx.xz), length(dy.xz)), max(abs(dx.y), abs(dy.y))));
	float pxm = max(length(dx), length(dy));      // the metres of ground in a pixel
	float far = smoothstep(121.0, 600.0, eye);
	// THE NOISE, all of it here: what follows holds a dozen shares at once, and a noise works in a dozen numbers of its own
	// (One size of drift to the next: 0.3 m at one's feet, 0.8, 3, 6, 16, 42. Each lies turned against the others and is bent by the next finer one: a noise is
	// made on a grid, and cut at a level it shows, as squares like a soldier's coat where one size stands alone, as boxes where two grids agree)
	float macro = broad.x;
	float f3 = 0.0;
	vec2 r3 = vec2(0.0);      // (r: how each rises along x and z, what it is bent by along with it)
	float fray = 0.0;      // the soils' edges at a few metres and at one, where a walker sees them
	if (pxm < 2.0) {
		float f0 = 0.0;
		if (pxm < 0.21) {
			f0 = bs_vn(mat2(vec2(2.30, 2.35), vec2(-2.35, 2.30)) * q + vec2(13.0, 41.0), pxm * 3.29) - 0.5;
		}
		float f1 = bs_vn(mat2(vec2(1.089, -0.532), vec2(0.532, 1.089)) * q + vec2(5.0, 23.0) + f0 * vec2(0.6, -0.5), pxm * 1.21) - 0.5;
		mat2 m3 = mat2(vec2(0.180, -0.312), vec2(0.312, 0.180));
		vec3 v3 = bs_vng(m3 * q + vec2(17.0, 3.0) + f1 * vec2(0.7, -0.55), pxm * 0.36);
		f3 = v3.x - 0.5;
		r3 = v3.yz * m3;
		fray = 0.6 * f3 + 0.4 * f1 + 0.22 * f0;
	}
	mat2 m6 = mat2(vec2(0.096, 0.128), vec2(-0.128, 0.096));
	vec3 v6 = bs_vng(m6 * q + vec2(11.0, 37.0) + f3 * vec2(0.65, -0.5), pxm * 0.16);
	float n6 = v6.x - 0.5;
	vec2 r6 = v6.yz * m6 + dot(v6.yz, vec2(0.65, -0.5)) * r3;
	mat2 m16 = mat2(vec2(0.0496, -0.0372), vec2(0.0372, 0.0496));
	vec3 v16 = bs_vng(m16 * q + vec2(3.0, 71.0) + n6 * vec2(0.65, -0.5), pxm * 0.062);
	float n16 = v16.x - 0.5;
	vec2 r16 = v16.yz * m16 + dot(v16.yz, vec2(0.65, -0.5)) * r6;
	// (and the broad one bends it, which no distance takes away: from a kilometre off, the finer ones gone, its drifts were boxes with square corners)
	mat2 m40 = mat2(vec2(0.0216, 0.0105), vec2(-0.0105, 0.0216));
	vec3 v40 = bs_vng(m40 * q + vec2(31.0, 7.0) + n16 * vec2(0.5, -0.4) + (macro - 0.5) * vec2(1.1, 1.3), pxm * 0.024);
	float n40 = v40.x - 0.5;
	vec2 r40 = v40.yz * m40 + dot(v40.yz, vec2(0.5, -0.4)) * r16 + dot(v40.yz, vec2(1.1, 1.3)) * broad.yz;
	// SWELLS: the land's own posts are smooth from one to the next, and a plain drawn off them alone is a table top. It has low rises here, a
	// foot or a yard high, where its drifts lie (the same noises), and between them hollows. Only how they lean is drawn: a low sun shows it
	vec2 rise = 1.9 * r40 + 0.75 * r16 + 0.22 * r6 + 4.0 * (1.0 - smoothstep(16.0, 48.0, pxm)) * broad.yz;
	uint swell = packHalf2x16(clamp(-rise, vec2(-0.30), vec2(0.30)) * smoothstep(14.0, 60.0, eye) * smoothstep(0.72, 0.94, up));
	// (over it all: past the first metres the grain alone reads as felt, and past the drawn stones the drifts have to say what they are)
	// (What hangs on the eye goes into the colour alone, below: the snow and the wet ground are cut by this one, and their edges crept as one came nearer)
	o.slow = 0.38 * fray + 0.16 * n6 + 0.24 * n16 + 0.18 * n40;
	// (And near the eye the shares fray at two sizes more, a hand's length and three fingers. Where a soil's ramp ends it has no share left at all, so nothing
	// that tears the shares below can move that end: peat lay in lichen like spilled paint, and litter ended beside a beasts' track along a ruled line)
	if (pxm < 0.11) {
		fray += bs_crumbs * (0.22 * bs_vn(q * 6.0 + vec2(3.0, 9.0), pxm * 6.0) + 0.15 * bs_vn(q * 15.0 + vec2(5.0, 2.0), pxm * 15.0) - 0.185);
	}
	float torn = 2.5 * (1.0 - 0.27 * smoothstep(0.0, 11.0, pxm)) * (1.0 - smoothstep(12.5, 29.0, pxm));
#ifndef NEAR_LIE
	// FROM AFAR (past some fifty metres) a hillside is seen aslant: many metres of its fall in a pixel and few of its width. The round drifts that tear the
	// soils' limits are finer than that, and rock, rubble and turf met as an airbrush lays them. There the drifts of sixteen metres make room for others
	// that lie long down the slope: tongues thirty metres wide, ten and three, five times as long. (In their place and not beside them: a number more
	// held from here on, and the shader is past the 95. Which way is down: to an eighth of the circle, and where two eighths meet it wanders with
	// the drifts. Their edges are as sharp as the pixel can show: any sharper is a soldier's coat)
	float aslant = bs_aslant(up, pxm);
	if (aslant > 0.0) {
		float a = floor(atan(nrm.z, nrm.x) * 1.27324 + n40 * 0.9 + 0.5) * 0.785398;
		vec2 dn = vec2(cos(a), sin(a));
		vec4 r = abs(vec4(dot(dx.xz, dn), dot(dy.xz, dn), dn.x * dx.z - dn.y * dx.x, dn.x * dy.z - dn.y * dy.x));      // (a pixel's reach down it, and across)
		float fine = max(max(r.x, r.y) * 0.02, max(r.z, r.w) * 0.10);
		// (each one's end lies a third of its length past its neighbour's: level with each other they were a row of slabs)
		float ac = dn.x * q.y - dn.y * q.x;
		vec2 w = vec2(dot(q, dn) * 0.02 + ac * 0.037, ac * 0.10 + 0.7 * n16);
		float tongue = 0.55 * bs_vn(w * 0.31 + vec2(7.0, 2.0), 0.31 * fine) + 0.50 * bs_vn(w + vec2(3.0, 19.0), 1.4 * fine)
			+ 0.30 * bs_vn(w * 3.1 + vec2(11.0, 5.0), 4.3 * fine) - 0.675;
		n16 = mix(n16, tongue, aslant);
		torn += 1.0 * aslant * (1.0 - smoothstep(0.05, 0.30, fine));
	}
#endif
	// (the field that tears the shares, and how hard: drifts of forty metres, their banks broken at sixteen, at six, and frayed down to one.
	// No size may be left out: where the next finer one falls under a pixel and nothing stands between, the banks are smooth, and drifts are spots. And the
	// finest weigh nearly as much as the broad: with half of it turf ended on gravel, and grass on scree, along a line one could have cut with shears)
	uint tear = packHalf2x16(vec2(0.58 * n40 + 0.41 * n16 + 0.35 * n6 + 0.48 * fray, torn));
	// WHERE: the two biomes, and the metres to their line
	vec2 uv = (q - bs_box.xy) * bs_box.zw;
	vec4 mp = textureLod(bs_map, uv, 0.0);
	// where the pair changes (three biomes meeting) the cell's edge wanders as the soils do. (Broken up by chance it was a row of dots from afar)
	vec2 jit = vec2(1.6, -1.6) * (n40 + 0.5 * n16 + 0.3 * n6 + 0.3 * fray) * bs_cell * bs_box.zw;
	vec2 id = textureLod(bs_map_id, uv + jit, 0.0).rg * 255.0;
	int pr = bs_pairs + int(id.x + 0.5);
	vec4 q0 = bs_t(0, pr);
	vec4 q1 = bs_t(1, pr);
	// A cell's own metres are one number for 64 m of ground, and whatever follows them steps at its edge (the snow line did); filtered
	// they run on, but across a change of pair, where a cell signs them for its own two biomes, they mean nothing
	float d = (id.y - 128.0) * 8.0;
	float run = mp.g * 2040.0 - 1024.0;
	d = abs(run - d) < 2.0 * bs_cell ? run : d;
	float reach = q0.z + 1.55 * q1.x + max(q1.x, q1.z);      // as far as the line's noise carries the two soils and what lies between them: any less is a line of its own
	if (abs(d) < reach + 2.0 * bs_cell) {
		d = bs_line(uv * vec2(textureSize(bs_map_id, 0)), pr, q0.xy);
	}
	float dish = mp.b * 2.0 - 1.0;
	float rain = mp.a * 4080.0;
	int ra = int(q0.x + 0.5);
	int rb = int(q0.y + 0.5);
	float kb = d < 0.0 ? 0.0 : 1.0;      // the second biome's share: of the soils, of the rock
	float kr = kb;
	float line = 1.0e6;
	if (abs(d) < reach) {
		float bn = (0.68 * bs_vn(q * q0.w + vec2(5.1, 9.7), pxm * q0.w) + 0.32 * bs_vn(q * q0.w * 3.3 + vec2(1.7, 4.9), pxm * q0.w * 3.3) - 0.5) * 3.0;
		line = d + q0.z * clamp(bn, -1.0, 1.0) + q1.x * (n16 + 0.8 * n6 + 1.3 * fray);
		kb = bs_short(smoothstep(-q1.x, q1.x, line), unpackHalf2x16(tear).y);
		kr = kb;
		if (up < 0.90) {
			// (between two bedded rocks in level benches 50, 13 and 4 m tall: from afar thinner than a pixel, and then none, or the contact is a row of
			// dashes. Each runs on for thirty times its height and thins out to nothing, one rock's beds let into the other's; ten times, and they were
			// torn patches of old paint. Where either is not laid in beds, in steep tongues of the one up into the other: benches were panels there)
			vec3 lie = min(bs_t(32, ra).w, bs_t(32, rb).w) > 0.5 ? vec3(0.00068, 0.020, 1.0) : vec3(0.0061, 0.0017, 1.35);
			// (the three sizes lean three ways, and the drifts' noise pushes the middle one about: plumb, all of them, they were a row of posts)
			float br = (0.50 * bs_vn(vec2((ps.x - ps.z + 0.27 * ps.y) * lie.x, ps.y * lie.y) + vec2(6.7, 3.1), pxm * max(lie.x, lie.y))
				+ 0.33 * bs_vn(vec2((ps.x + ps.z - 0.41 * ps.y + 44.0 * n40) * 3.1 * lie.z * lie.x, ps.y * 3.75 * lie.y) + vec2(2.3, 0.7), pxm * 3.75 * max(lie.x, lie.y))
				+ 0.17 * bs_vn(vec2((ps.x - ps.z + 0.60 * ps.y) * 9.0 * lie.z * lie.x, ps.y * 12.0 * lie.y) + vec2(8.1, 4.9), pxm * 12.0 * max(lie.x, lie.y)) - 0.5) * 3.8;
			kr = smoothstep(-0.25 * q1.x, 0.25 * q1.x, d + q0.z * clamp(br, -1.0, 1.0));
		}
	}
	// round noise cut at a level is round blobs, a painted cow's: the patches and the grass read theirs from a place these two push about
	vec2 qw = q + vec2(n40 * 26.0 + n16 * 5.0, n16 * 6.0 - n40 * 17.0);
	float gn = 0.55 * vn(qw * 0.017 + vec2(7.0, 2.0)) + 0.45 * bs_vn(qw * 0.075 + vec2(1.0, 8.0), pxm * 0.075);
	// what lies on the line itself: its share of the soils there, in drifts of its own. (Torn by the field that tears the others it was rings
	// round theirs, by its opposite it filled the middle of their holes. The grass's field knows nothing of that one, and the two finest noises,
	// taken crosswise, do not either: gravel lies where the least grows)
	float between = q1.y > 0.0 && abs(line) < q1.z ? bs_torn(q1.y * (1.0 - smoothstep(0.35 * q1.z, q1.z, abs(line))),
		1.08 * (gn - 0.5) + 0.455 * f3 - 0.525 * fray, unpackHalf2x16(tear).y) : 0.0;
#ifdef NEAR_LIE
	float wide_pa = 0.0;
	float wide_pb = 0.0;
	vec2 pat = vec2(0.0);
	pat.x = bs_patches(ra, qw, pxm, fray + 0.7 * n6, wide_pa);
	pat.y = bs_patches(rb, qw, pxm, fray + 0.7 * n6, wide_pb);
	o.row_a = ra;
	o.row_b = rb;
	for (int i = 0; i < 2; i++) {
		o.wide_a[i] = vec4(0.0);
		o.wide_b[i] = vec4(0.0);
	}
#else
	vec2 pat = vec2(min(kb, kr) < 0.997 ? bs_patches(ra, qw, pxm, fray + 0.7 * n6) : 0.0, max(kb, kr) > 0.003 ? bs_patches(rb, qw, pxm, fray + 0.7 * n6) : 0.0);
#endif
	// (how level it lies, for the rock's limit and for the soils': the tongues push the one down where they push the other up, for ribs of rock stand
	// between the runs of rubble. Both one way, and each patch of rock had a ring of rubble round it, a fried egg)
	uint lies = packHalf2x16(clamp(vec2(up + n40 * 0.05 + fray * 0.11) + n16 * mix(vec2(0.05), vec2(-0.20, 0.20), bs_aslant(up, pxm)), 0.0, 1.0));
	float yj = ps.y + (macro - 0.5) * 150.0 + n40 * 40.0;
	float low = smoothstep(0.10, 0.62, dish + n40 * 0.5);
	float bog = smoothstep(0.35, 0.8, wet + n40 * 0.6 + n16 * 0.3 + fray * 0.5);      // (the wetness is the land's cells': bare, a bank is a saw)
	float seam = 0.45 * fray + 0.25 * n6 + 0.25 * n16;      // how two rocks' contact frays, and the seam where a face is read from its other side
	float lush = 0.35 * dish + (gn - 0.5) * 1.1 + fray * 0.5 + wet * 0.4;
	gn -= 0.34 * fray + 0.15 * n6;
	// (a way's share here and now, one number: asked for past the loop, the place's derivatives and the frayed edges waited through it, and it went past
	// the 95. The room is what the seam and the grain gave up by sharing one)
	float trod = bs_trod(way, fray + 0.5 * n16, dx, dy);
	uint edge = packHalf2x16(vec2(detail, seam));
	// THE SHARES: each biome's soils here, the steep ground first (each limit is a pair of cosines, all of it at .y), then the high, the
	// hollow, the patches, the grass
	o.rock = 0.0;
	o.sward = 0.0;
	o.lush = 0.0;
	BsPick pk = BsPick(0.0, 0.0, 0.0, 0, 0);
	vec3 all = vec3(0.0);      // every soil's mean colour by its share: far off the ground itself, near the eye the tint of the two that are drawn
#ifdef BIOME_SOILS_MAPS
	vec3 slot_dbg = vec3(0.0);
#endif
	for (int s = 0; s < 2; s++) {
		float ks = s == 0 ? 1.0 - kb : kb;
		float kf = s == 0 ? 1.0 - kr : kr;
		// (their sum: the larger of the two is what the patches ask above, the compiler made one number of both, and it waited here through the
		// first biome's whole turn: past the 95, a quarter of the shader's speed)
		if (ks + kf <= 0.004) {
			continue;
		}
		int row = s == 0 ? ra : rb;
		// (each part of the row is fetched where it is used: all of it at the top would wait through the lot, twenty numbers)
		vec4 p1 = bs_t(32, row);
		vec2 tr = unpackHalf2x16(tear);
		vec2 up_j = unpackHalf2x16(lies);
		float rk = bs_short(1.0 - smoothstep(p1.y, p1.x, up_j.x), tr.y);
		o.rock += rk * kf;
		float rest = 1.0 - rk;
		vec4 p0 = bs_t(31, row);
		float sc = bs_short(1.0 - smoothstep(p0.w, p0.z, up_j.y), tr.y) * rest;
		rest -= sc;
		float sl = bs_short(1.0 - smoothstep(p0.y, p0.x, up_j.y), tr.y) * rest;
		rest -= sl;
		vec4 p2 = bs_t(33, row);
		float hk = bs_torn(smoothstep(p2.x, p2.y, yj), tr.x, tr.y);
		float hi = (rest + sl) * hk;
		sl *= 1.0 - hk;
		rest *= 1.0 - hk;
		// (a fell-field's fines lie between the rock the frost has broken: up there the patches are the biome's own scree)
		float pa = s == 0 ? pat.x : pat.y;
		float broken = hi * max(pa, 0.0);
		sc += broken;
		hi -= broken;
		float ho = max(low * p2.z, bog);
#ifdef NEAR_LIE
		// the same shares with nothing torn or sharpened
		vec4 w1 = vec4(0.0);      // floor, patches, hollow, slope
		vec4 w2 = vec4(0.0);      // scree, high ground, rock, grass
		float wp = s == 0 ? wide_pa : wide_pb;
		w2.z = 1.0 - smoothstep(p1.y, p1.x, up_j.x);
		w1.x = 1.0 - w2.z;
		w2.x = (1.0 - smoothstep(p0.w, p0.z, up_j.y)) * w1.x;
		w1.x -= w2.x;
		w1.w = (1.0 - smoothstep(p0.y, p0.x, up_j.y)) * w1.x;
		w1.x -= w1.w;
		w2.y = (w1.x + w1.w) * smoothstep(p2.x, p2.y, yj);
		w1.xw *= 1.0 - smoothstep(p2.x, p2.y, yj);
		w2.x += w2.y * max(wp, 0.0);
		w2.y *= 1.0 - max(wp, 0.0);
		w1.z = w1.x * smoothstep(0.30, 0.70, ho) * smoothstep(p2.w, p2.w + 0.0085, up);
		w1.x -= w1.z;
		w1.y = w1.x * abs(wp);
		w1.x -= w1.y;
#endif
		// (what of a hollow grows no grass is its lowest middle, and the grass a ring round it. One share all over, the few stones that stood highest in
		// the picture of its cobbles came through the turf in every tile: a paving, a slab to every step)
		float core = bs_torn(ho * (p2.w < 0.0 ? 1.0 + p2.w : 0.65), tr.x, tr.y);
		ho = bs_torn(ho, tr.x, tr.y) * rest * smoothstep(p2.w, p2.w + 0.0085, up);      // (a salt or a clay pan lies level; the others' limit is under any slope)
		rest -= ho;
		pa = abs(pa) * rest;
		rest -= pa;
		// the grass stands on the gentler soils, by the rain, in patches, as high as the biome's air lets it
		vec4 p4 = bs_t(35, row);
		vec4 p5 = bs_t(36, row);
		float gc = clamp((2.0 * fract(p4.z) * smoothstep(p4.x, p4.y, rain) + 0.12 * dish) * (1.0 - smoothstep(p5.z, p5.w, yj)), 0.004, 0.996);
		float gt = 0.5 + BS_GRASS * log(gc / (1.0 - gc));   // the noise's own spread, so the share is the share
		float ge = 0.06 + 0.09 * smoothstep(0.3, 3.0, pxm);
		float thin = max(0.30, smoothstep(0.25, 0.80, pxm * 0.017));      // (how far the grass is its mean: some grows on the bare spots, or a meadow is a cow)
		float gr = mix(smoothstep(gn - ge, gn + ge, gt), gc, thin);
#ifdef NEAR_LIE
		o.sward += gr * (rest + pa + sl * 0.75 + ho * (1.0 - core)) * ks;      // (what grows: the near ground sows by it)
#endif
		// In dry country it stands in tufts on the biome's own sand or stones, and little of what lies between them is turf: a mat with a cut edge lay on
		// the dunes. Seen aslant from some thirty metres off the tufts hide what lies between; on a slope that faces the eye they do so much farther away.
		// (How much is turf stands before the point of the share, krator/biome_soils.gd table: read from a texel of its own, or with the eye's distance here
		// in place of the pixel's size, it was held through the whole loop, and the ground went past the 95 registers, a quarter dearer)
#ifdef NEAR_LIE
		float wg = mix(smoothstep(gn - 0.14, gn + 0.14, gt), gc, thin) * floor(p4.z) / 63.0;
		vec4 bared = w1 * (1.0 - wg * vec4(1.0, 1.0, 1.0 - core, 0.75));
		w2.w = dot(w1 - bared, vec4(1.0));
		if (s == 0) {
			o.wide_a[0] = bared * ks;
			o.wide_a[1] = w2 * ks;
		} else {
			o.wide_b[0] = bared * ks;
			o.wide_b[1] = w2 * ks;
		}
		gr *= floor(p4.z) / 63.0;
#else
		gr *= mix(floor(p4.z) / 63.0, 1.0, smoothstep(0.03, 0.40, pxm));
#endif
		float hg = gr * (1.0 - core);
		float grass = gr * (rest + pa + sl * 0.75) + ho * hg;
		rest *= 1.0 - gr;
		pa *= 1.0 - gr;
		sl *= 1.0 - gr * 0.75;
		ho *= 1.0 - hg;
		float lu = clamp(smoothstep(p5.x, p5.y, rain) + lush, 0.0, 1.0);
#ifndef NEAR_LIE
		o.sward += grass * ks;
#endif
		o.lush += lu * ks;
		if (far < 1.0) {
			int n = row * 64;
			bs_offer(pk, rest * ks, n);
			bs_offer(pk, pa * ks, n + 3);
			bs_offer(pk, ho * ks, n + 6);
			bs_offer(pk, sl * ks, n + 9);
			bs_offer(pk, sc * ks, n + 12);
			bs_offer(pk, hi * ks, n + 15);
			bs_offer(pk, grass * ks, n + 24);
		}
		all += bs_t(41, row).rgb * (rest * ks);
		all += bs_t(42, row).rgb * (pa * ks);
		all += bs_t(43, row).rgb * (ho * ks);
		all += bs_t(44, row).rgb * (sl * ks);
		all += bs_t(45, row).rgb * (sc * ks);
		all += bs_t(46, row).rgb * (hi * ks);
		all += bs_t(37, row).rgb * (grass * ks * (1.0 - lu));
		all += bs_t(38, row).rgb * (grass * ks * lu);
#ifdef BIOME_SOILS_MAPS
		slot_dbg += ks * (vec3(0.45, 0.33, 0.20) * rest + vec3(0.85, 0.65, 0.30) * pa + vec3(0.15, 0.35, 0.80) * ho + vec3(0.65, 0.45, 0.30) * sl + vec3(0.8, 0.3, 0.2) * sc
			+ vec3(0.9) * hi + vec3(0.2, 0.6, 0.2) * grass) + kf * vec3(0.25) * rk;
#endif
	}
	if (between > 0.003) {
		// (it takes its share out of theirs: laid on top of them it was a wash)
		pk.w1 *= 1.0 - between;
		pk.w2 *= 1.0 - between;
		pk.w3 *= 1.0 - between;
		bs_offer(pk, between * (1.0 - o.rock), pr * 64 + 2);
		all = mix(all, bs_t(5, pr).rgb * (1.0 - o.rock), between);
#ifdef NEAR_LIE
		for (int i = 0; i < 2; i++) {
			o.wide_a[i] *= 1.0 - between;
			o.wide_b[i] *= 1.0 - between;
		}
#endif
	}
	// a way over them all, in the biome's own trodden soil: no grass on it, and most of the rock it crosses worn over
	if (trod > 0.003) {
		float soil = 1.0 - o.rock;
		o.rock *= 1.0 - 0.85 * trod;
		soil = (1.0 - o.rock) / max(soil, 0.004);      // (what lay there takes up the room the rock leaves)
		int row = kb > 0.5 ? rb : ra;
		pk.w1 *= soil * (1.0 - trod);
		pk.w2 *= soil * (1.0 - trod);
		pk.w3 *= soil * (1.0 - trod);
		bs_offer(pk, trod * (1.0 - o.rock), row * 64 + 48);
		all = mix(all * soil, bs_t(57, row).rgb * (1.0 - o.rock), trod);
		o.sward *= 1.0 - trod;
#ifdef NEAR_LIE
		for (int i = 0; i < 2; i++) {
			o.wide_a[i] *= 1.0 - trod;
			o.wide_b[i] *= 1.0 - trod;
		}
#endif
	}
	// (and a hillside's runs of rubble are not of one colour: each brings down its own)
	all *= (1.0 + (mix(0.18, 0.50, bs_aslant(up, pxm)) * n16 + 0.30 * n40) * smoothstep(30.0, 140.0, eye)) / max(1.0 - o.rock, 0.004);
	// THE CLIMATE: the woods and the snow pass over a kilometre and more, not at the line, so they have a smooth map of their own
	vec4 cl = textureLod(bs_climate, uv, 0.0);
	o.snow_y = cl.r;
	uint climate = packHalf2x16(vec2(cl.g * (1.0 - smoothstep(cl.b - 100.0, cl.b + 50.0, yj)), smoothstep(30.0, 120.0, rain)));      // (up there nothing melts: a little snow a year is enough)
	// (the two soils' numbers in one, and how much of the second; the far colour with the slow light and dark)
	int two = pk.s1 | pk.s2 << 13;
	uvec4 held = uvec4(packHalf2x16(vec2((pk.w2 - pk.w3 + 1.0e-4) / (pk.w1 + pk.w2 - 2.0 * pk.w3 + 2.0e-4), o.rock)), packHalf2x16(all.rg),
		packHalf2x16(vec2(all.b, o.slow)), packHalf2x16(vec2(o.sward, o.lush)));
#ifndef NEAR_LIE
	// SEEN FROM AFAR (the wide pictures: bs_face, bs_open): a wall reads as its scan; a meadow, past the drawn grass and the near ground, as hummocks and tussocks,
	// straw where they catch the light; bare broken ground as rubble, as stony as its soil is (its second texel's fourth number: none on a dune or a salt
	// pan). ONE of the three a pixel, whichever it mostly is: asked one by one, in their own places, they cost the shader two registers, and with them a
	// quarter of its speed. So it is done here, with all the rest packed away. What it finds goes on in scan: a wall's lean and light (bs_face), a slope's
	// lean alone (its second number is 0 then)
	uvec2 scan = uvec2(0u);
	if (bs_wide_at >= 0) {
		if (o.rock > 0.5) {
			float sheer = 1.0 - smoothstep(0.78, 0.92, nrm.y);
			if (sheer > 0.01) {
				scan = bs_face(ps, nrm, grad, sheer);
			}
		} else {
			float grass = clamp(o.sward, 0.0, 1.0);
			float broken = (1.0 - grass) * bs_t((two & 63) + 1, (two & 8191) >> 6).a;
			float much = smoothstep(bs_open_from, 3.333 * bs_open_from, eye) * max(grass, broken);
			if (much > 0.01) {
				bool turf = grass > broken;
				vec4 w = bs_open(turf ? 1 : 2, ps, nrm, grad) * much;
				vec3 c = vec3(unpackHalf2x16(held.y), unpackHalf2x16(held.z).x) * (1.0 + w.z * (turf ? vec3(2.2, 1.7, 0.7) : vec3(3.0))) * clamp(1.0 + (turf ? 1.05 : 1.6) * w.w, 0.35, 1.40);
				held.y = packHalf2x16(c.rg);
				held.z = packHalf2x16(vec2(c.b, unpackHalf2x16(held.z).y));
				scan.x = packHalf2x16(0.71 * w.xy);
			}
		}
	}
#endif
	// THE ROCK: one biome's, whose side of the contact this is (two rocks do not fade into each other: the contact frays)
	BsSoil r = BsSoil(vec3(0.2), 0.5, vec4(0.0, 0.0, 0.9, 1.0));
	vec3 face = vec3(0.0);
	o.grain = 1.0;
	o.shelf = 0.0;
	if (o.rock > 0.004) {
		int row = kr + unpackHalf2x16(edge).y > 0.5 ? rb : ra;
		vec4 bd = bs_bed(row, ps, nrm, unpackHalf2x16(px).x, unpackHalf2x16(px).y, face, o.shelf);
		// Read from the side the face looks to
		bool east = abs(nrm.x) + 0.5 * unpackHalf2x16(edge).y > abs(nrm.z);
		vec4 gg = vec4(unpackHalf2x16(grad.x), unpackHalf2x16(grad.y));
		vec2 gh = unpackHalf2x16(grad.z);
		vec2 gx = vec2(east ? gg.y : gg.x, -gh.x);
		vec2 gy = vec2(east ? gg.w : gg.z, -gh.y);
		float open = 1.0;
#ifndef NEAR_LIE
		if (scan.y != 0u) {
			vec2 lit = unpackHalf2x16(scan.y);
			// (the beds keep a third of the ledges that were worked out for them)
			face = face * (0.35 + 0.65 * smoothstep(0.78, 0.92, nrm.y)) + 1.15 * vec3(unpackHalf2x16(scan.x).x, lit.x, unpackHalf2x16(scan.x).y);
			open = lit.y;
			bd.rgb *= open;
			o.shelf = max(o.shelf, 0.9 * smoothstep(0.30, 0.75, lit.x));
		}
#endif
		// (the bed's colour, and as near the eye a share of its picture's own hue left in: without it the redbed cliffs greyed as one walked off)
		int pic = bd.w > 0.5 ? 21 : 18;
		vec4 t0 = bs_t(pic, row);
		vec4 t2 = bs_t(pic + 2, row);
		r.c = mix(bd.rgb, t2.rgb * dot(bd.rgb, BS_LUM), t0.z);
		r.g.z = t2.w;
		if (far < 1.0) {
			// (a bed's own colour is the mean of what is drawn: the pictures' tone has the mean .42)
			vec2 side = vec2(east ? pw.z : pw.x, -pw.y);
			vec4 c = bs_read(t0, side, gx, gy, eye);
			r.h = c.a;
			r.c = mix(bs_dye(c.rgb, bd.rgb * 0.5, bd.rgb * 1.69, t0.z), r.c, far);
			// (without the wide reading's lean: past 16 m a face has its own beds, joints and ledges, and over them it read as laid cobbles)
			r.g = bs_grain(t0, r.g.z, side, gx, gy, min(eye, 16.0), unpackHalf2x16(edge).x);
			face += 0.75 * (east ? vec3(0.0, -r.g.y, r.g.x) : vec3(r.g.x, -r.g.y, 0.0));
			o.grain = dot(r.c, BS_LUM) / max(dot(bd.rgb, BS_LUM), 1.0e-4);
		}
		r.g.z = mix(r.g.z, max(r.g.z, 0.62), smoothstep(30.0, 160.0, eye));      // (far off a glassy face is a thousand small ones)
		r.g.w *= min(open, 1.0);
	}
	uvec4 rock_held = uvec4(packHalf2x16(vec2(o.grain, o.shelf)), packHalf2x16(face.xy), packHalf2x16(vec2(face.z, r.h)), packHalf2x16(r.g.zw));
	// THE SOILS: the first, then the second over it, each less the third's share, so a change of the list is never a step
	o.rock = unpackHalf2x16(held.x).y;
	BsSoil a = BsSoil(vec3(0.0), 0.5, vec4(0.0, 0.0, 0.9, 1.0));
#ifdef NEAR_LIE
	float lie_over = 0.0;
#endif
	if (far < 1.0 && o.rock < 0.996) {
		a = bs_soil(two & 8191, unpackHalf2x16(held.w).y, pw.xz, grad, eye, unpackHalf2x16(edge).x);
		float s2 = unpackHalf2x16(held.x).x;
		if (s2 > 0.012) {
			// (the lesser of the two stands in clumps of a step or two, and the other between them in scars. By their reliefs alone, a third of the ground
			// all over was the same tufts, or the same few stones, of a picture in every tile of it: in rows, or laid as paving. Which of the two a clump
			// is of hangs on their names and not on their order: where the lesser becomes the greater the clumps ran into scars at a ruled line)
			// (from here on it is the odds. A share that all but ends here ends for good: no crumbs along the line where it does)
			float feet = 1.0 - smoothstep(10.0, 45.0, eye);
			s2 = bs_odds(s2, ((two & 8191) < (two >> 13) ? 1.75 : -1.75) * unpackHalf2x16(edge).y, 4.0 * feet) - 8.0 * feet * bs_crumbs * (1.0 - smoothstep(0.012, 0.06, s2));
			uvec2 grain = uvec2(packHalf2x16(a.g.xy), packHalf2x16(a.g.zw));
			BsSoil b = bs_soil(two >> 13, unpackHalf2x16(held.w).y, pw.xz, grad, eye, unpackHalf2x16(edge).x);
			float k = bs_over(s2, a.h, b.h, grad, bs_crumbs);
			a.c = mix(a.c, b.c, k);
			a.h = mix(a.h, b.h, k);
			a.g = mix(vec4(unpackHalf2x16(grain.x), unpackHalf2x16(grain.y)), b.g, k);
#ifdef NEAR_LIE
			lie_over = k;
#endif
		}
	}
	// The two stand for all that lie here, in the mean colour of all: alone they ran a thin line of the first wherever the second changes from
	// one soil to another, for there it counts for nothing
	vec3 mean = vec3(unpackHalf2x16(held.y), unpackHalf2x16(held.z).x);
	if (far < 1.0) {
		vec3 drawn = mix(bs_mean(two & 8191, unpackHalf2x16(held.w).y), bs_mean(two >> 13, unpackHalf2x16(held.w).y), unpackHalf2x16(held.x).x);
		a.c *= clamp(mean / max(drawn, vec3(0.004)), vec3(0.4), vec3(2.5));
	}
	a.c = mix(a.c, mean, far);
	float k = o.rock > 0.004 ? mix(bs_over(bs_odds(o.rock, 0.0, 0.0), a.h, unpackHalf2x16(rock_held.z).y, grad, 0.0), o.rock, far) : 0.0;
	o.slow = unpackHalf2x16(held.z).y;      // (slow light and dark over it all: past the first metres the grain alone reads as felt)
	o.rockc = r.c;
	o.alb = mix(a.c, r.c, k) * (1.0 + o.slow * (1.0 - 0.7 * o.rock));
	o.lean = mix(vec3(a.g.x, 0.0, a.g.y) * 0.75, vec3(unpackHalf2x16(rock_held.y), unpackHalf2x16(rock_held.z).x), k);
	o.lean.xz += unpackHalf2x16(swell) * (1.0 - k);
#ifndef NEAR_LIE
	if (scan.y == 0u) {
		o.lean.xz += unpackHalf2x16(scan.x) * (1.0 - k);
	}
#endif
	o.rough = mix(a.g.z, unpackHalf2x16(rock_held.w).x, k);
	o.occ = mix(a.g.w, unpackHalf2x16(rock_held.w).y, k);
	o.grain = unpackHalf2x16(rock_held.x).x;
	o.shelf = unpackHalf2x16(rock_held.x).y * k;
	o.woods = unpackHalf2x16(climate).x;
	o.snow_k = unpackHalf2x16(climate).y;
	o.sward = unpackHalf2x16(held.w).x;
	o.lush = unpackHalf2x16(held.w).y;
#ifdef NEAR_LIE
	o.s1 = two & 8191;
	o.s2 = two >> 13;
	o.share = clamp(unpackHalf2x16(held.x).x, 0.0, 1.0);
	o.over = lie_over;
	o.h = a.h;
	o.trod = trod;
	o.way = way < 1.0 ? 99.0 : (way > 2000.0 ? abs(way - 3000.0) / BS_TRACK : abs(way - 1000.0)) + (way > 2000.0 ? BS_HOOF : 1.0) * (fray + 0.5 * n16);
#endif
#ifdef BIOME_SOILS_MAPS
	o.dbg = bs_debug == 2 ? slot_dbg : (bs_debug == 3 ? vec3(0.5 + 0.5 * dish) : mix(bs_t(2, ra).rgb + bs_t(1, ra).rgb, bs_t(2, rb).rgb + bs_t(1, rb).rgb, kb));
	if (bs_debug == 1 && abs(line) < 12.0) {
		o.dbg = vec3(1.0, 0.85, 0.2);
	}
#endif
	return o;
}
