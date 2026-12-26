// The near ground's first pass (krator/near_ground.gd): what lies at each place round the walker, worked out once a tile as they come
// upon it, from the same rules, the same maps and the same pictures the ground's own shader reads (lib/biome_soils), so a stone lies
// where its soil is painted. Out: r the relief in metres about the land's own surface, g the part of it that is the soil's shape and
// not its picture's, b how stony the place is, a the grass there: whole steps of a fifteenth, how much of the place is grass, and between them
// (0.02 to 0.97) how lush it is. Only a texel read by itself holds the two apart (near_grass).
shader_type canvas_item;
render_mode unshaded, blend_disabled;
#define NEAR_LIE
#define NG_WAYS 96
//@noise@ (krator/near_ground.gd puts the ground's own noise here: esper/es_ground.gdshader hsh_fin, hsh and vn)

#include "res://shaders/lib/biome_soils.gdshaderinc"
#include "res://shaders/lib/near_ground.gdshaderinc"

uniform sampler2D ng_soils : filter_nearest, repeat_disable;     // a column a soil. Row 0: its picture's relief, metres; its shape's height, metres, cells of it in 256 m, kind. Row 1: how stony; how high a layer of it stands, metres; how much its ground heaves, metres. (Row 2: its grass, near_grass.) Row 3: the dry tussocks that stand on it; how deep rain cuts it
uniform ivec3 ng_window = ivec3(0, 0, 4);                        // the first tile of the window, in tiles of .z metres of the scene
uniform float ng_meadow = 1.0;                                    // 0: a soil's tussocks as half balls, as they were (--old-meadow)
uniform float macro_scale = 0.0035;
uniform float snow_soft = 140.0;

// gradient noise about 0 (some half either way), the same again after n cells
vec2 ng_dir(ivec2 i, int n, int seed) {
	i = (i % ivec2(n) + ivec2(n)) % ivec2(n);
	float a = 6.2831853 * float(ng_h(i + ivec2(seed * 57, seed * 131)) >> 8u) / 16777216.0;
	return vec2(cos(a), sin(a));
}
float ng_gn(vec2 u, int n, int seed) {
	vec2 f = floor(u);
	ivec2 i = ivec2(f);
	f = u - f;
	vec2 w = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	float a = dot(ng_dir(i, n, seed), f);
	float b = dot(ng_dir(i + ivec2(1, 0), n, seed), f - vec2(1.0, 0.0));
	float c = dot(ng_dir(i + ivec2(0, 1), n, seed), f - vec2(0.0, 1.0));
	float d = dot(ng_dir(i + ivec2(1, 1), n, seed), f - vec2(1.0, 1.0));
	return mix(mix(a, b, w.x), mix(c, d, w.x), w.y);
}

// the same on a lattice turned by the angle of (a, b), its cells d / |(a, b)| metres, and coming round only after
// 4096 of them: X the place's whole metres in the scene, f what is left of it. (Noises laid one on another along the same two axes drew the ground in rows and squares)
float ng_tn(ivec2 X, vec2 f, int a, int b, int d, int seed) {
	ivec2 k = ivec2(X.x * a + X.y * b, X.y * a - X.x * b);
	ivec2 i = k / d;
	k -= i * d;
	vec2 u = (vec2(k) + vec2(f.x * float(a) + f.y * float(b), f.y * float(a) - f.x * float(b))) / float(d);
	vec2 c = floor(u);
	i += ivec2(c);
	u -= c;
	vec2 w = u * u * u * (u * (u * 6.0 - 15.0) + 10.0);
	vec4 g;
	for (int q = 0; q < 4; q++) {
		ivec2 o = ivec2(q & 1, q >> 1);
		float h = 6.2831853 * float(ng_h(i + o + ivec2(seed * 57, seed * 131)) >> 8u) / 16777216.0;
		float v = dot(vec2(cos(h), sin(h)), u - vec2(o));
		g = q == 0 ? vec4(v, g.yzw) : (q == 1 ? vec4(g.x, v, g.zw) : (q == 2 ? vec4(g.xy, v, g.w) : vec4(g.xyz, v)));
	}
	return mix(mix(g.x, g.y, w.x), mix(g.z, g.w, w.x), w.y);
}

// rills, the small channels rain cuts down a slope: waves across the fall line, one from each point of a strewn lattice (as ng_tn's) and laid
// into one another by nearness, so they turn with the slope and part and join. down: the fall line; apart: metres from one to the next.
// Out: 1 on a rib to -1 in a channel's bed, and which way that rises
vec3 ng_rills(ivec2 X, vec2 f, vec2 down, int a, int b, int d, float apart, int seed) {
	ivec2 k = ivec2(X.x * a + X.y * b, X.y * a - X.x * b);
	ivec2 i = k / d;
	k -= i * d;
	vec2 r = vec2(float(a), float(b));
	float len = length(r);
	r /= len;
	vec2 u = (vec2(k) + vec2(f.x * float(a) + f.y * float(b), f.y * float(a) - f.x * float(b))) / float(d);
	vec2 c = floor(u);
	i += ivec2(c);
	u -= c;
	vec2 side = vec2(-down.y * r.x + down.x * r.y, down.x * r.x + down.y * r.y);
	float turn = 6.2831853 * float(d) / (len * apart);
	vec3 sum = vec3(0.0);
	float all = 1.0e-5;
	for (int q = 0; q < 9; q++) {
		ivec2 o = ivec2(q % 3 - 1, q / 3 - 1);
		vec2 e = u - vec2(o) - 0.15 - 0.70 * ng_h2(i + o + ivec2(seed * 57, seed * 131));
		float w = max(1.0 - dot(e, e) / 1.3, 0.0);
		w *= w * w;
		float ph = dot(e, side) * turn;
		sum += w * vec3(cos(ph), -sin(ph) * side);
		all += w;
	}
	sum /= all;
	return vec3(sum.x, sum.y * r.x - sum.z * r.y, sum.z * r.x + sum.y * r.y);
}

// hummocks out of a noise about 0, -0.32 to 0.7: round tops, and wide lanes between them that are as round below. (A lane with a narrow bed had one
// side in black shade under a low sun: a field of burrows)
float ng_domes(float t) {
	return 2.6 * (sqrt(t * t + 0.03) - 0.103) - 0.50;
}

// a soil's own shape at s, metres about 0; p: its row. tx: a texel, metres. X, f: the same place as ng_tn has it
float ng_shape(vec2 s, ivec2 X, vec2 f, vec4 p, float tx) {
	int n = int(p.z + 0.5);
	int kind = int(p.w + 0.5);
	vec2 u = s * (p.z / 256.0);
	float fade = 1.0 - smoothstep(0.30, 0.65, tx * p.z / 256.0);      // (a shape a texel or two wide is its mean)
	if (p.y == 0.0 || fade <= 0.0) {
		return 0.0;
	}
	float wide = 256.0 / p.z;      // metres of one of it
	float h;
	if (kind == 1) {
		// ripples: the wind's, gentle on the side it comes from and steep on the other, forking and dying out. (Whole counts of them each way
		// in 256 m, so they too come round again)
		vec2 cyc = round(vec2(0.913, 0.407) * p.z);
		int m = 128;
		float ph = dot(s, cyc) / 256.0 + 2.6 * ng_gn(s * 0.5, m, 3) + 0.9 * ng_gn(s * 1.5, 3 * m, 5);
		float r = fract(ph);
		r = r < 0.70 ? r / 0.70 : (1.0 - r) / 0.30;
		h = (r * r * (3.0 - 2.0 * r) - 0.5) * clamp(0.75 + 1.3 * ng_gn(s * 0.25 + 7.0, 64, 9), 0.15, 1.2);
		h += 1.6 * ng_gn(s * 0.75, 192, 11);
	} else if (kind == 2) {
		// plates: a drying pan's polygons. Their edges stand up where salt grows in the cracks, and gape where mud shrinks (a height under 0)
		vec2 w = u + 0.22 * vec2(ng_gn(u * 2.0, 2 * n, 13), ng_gn(u * 2.0 + 5.0, 2 * n, 17));
		vec2 e0 = floor(w);
		ivec2 i = ivec2(e0);
		vec2 f0 = w - e0;
		vec2 near = vec2(0.0);
		float best = 9.0;
		for (int k = 0; k < 9; k++) {
			ivec2 o = ivec2(k % 3 - 1, k / 3 - 1);
			vec2 e = vec2(o) + 0.12 + 0.76 * ng_h2(((i + o) % ivec2(n) + ivec2(n)) % ivec2(n) + ivec2(4111)) - f0;
			float d = dot(e, e);
			if (d < best) {
				best = d;
				near = e;
			}
		}
		float edge = 9.0;
		for (int k = 0; k < 25; k++) {
			ivec2 o = ivec2(k % 5 - 2, k / 5 - 2);
			vec2 e = vec2(o) + 0.12 + 0.76 * ng_h2(((i + o) % ivec2(n) + ivec2(n)) % ivec2(n) + ivec2(4111)) - f0;
			vec2 q = e - near;
			if (dot(q, q) > 1.0e-5) {
				edge = min(edge, dot(0.5 * (near + e), normalize(q)));
			}
		}
		float crack = max(p.y > 0.0 ? 0.13 : 0.06, 1.2 * tx * p.z / 256.0);
		h = 1.0 - smoothstep(0.0, crack, edge);
		h = (p.y > 0.0 ? h * h : h) - 0.14 + 0.35 * ng_gn(u * 3.0, 3 * n, 19);
	} else if (kind == 3) {
		// tussocks and cushions: bells, some joined, the small ones low, with the bare ground low between them. (As half balls they stood straight up from
		// their rims, and under a low sun each had a black pit behind it: --old-meadow)
		vec2 e0 = floor(u);
		ivec2 i = ivec2(e0);
		vec2 f0 = u - e0;
		float top = 0.0;
		for (int k = 0; k < 9; k++) {
			ivec2 o = ivec2(k % 3 - 1, k / 3 - 1);
			ivec2 c = ((i + o) % ivec2(n) + ivec2(n)) % ivec2(n);
			vec2 a = ng_h2(c + 911);
			vec2 b = ng_h2(c + ivec2(357, 1777));
			float r = mix(0.26, 0.62, b.x);
			vec2 e = (vec2(o) + 0.5 + (a - 0.5) * 0.8 - f0) / r;
			float in_ = max(1.0 - dot(e, e), 0.0);
			top = max(top, step(b.y, 0.80) * mix(0.5, 1.15, a.x) * mix(sqrt(in_), in_ * in_ * (0.40 + 1.15 * r), ng_meadow));
		}
		h = top - mix(0.42, 0.22, ng_meadow) + 0.30 * ng_gn(u * 3.0, 3 * n, 23);
	} else if (kind == 4) {
		// clinker and rubble: ridges and pits with hard edges
		h = 0.62 - 1.9 * abs(ng_tn(X, f, 16, 12, int(20.0 * wide + 0.5), 29)) + 0.5 * (0.5 - 1.9 * abs(ng_tn(X, f, 7, 24, int(12.5 * wide + 0.5), 31)))
			+ 0.24 * (0.5 - 1.9 * abs(ng_tn(X, f, 48, -14, int(10.0 * wide + 0.5), 37)));
		h -= 0.42;
	} else {
		// lumps: heave, tread and hummocks
		vec2 w = 0.35 * wide * vec2(ng_tn(X, f, 15, 20, int(12.5 * wide + 0.5), 41), ng_tn(X, f, 15, 20, int(12.5 * wide + 0.5), 43));
		h = 1.05 * ng_tn(X, f + w, 16, 12, int(20.0 * wide + 0.5), 1) + 0.55 * ng_tn(X, f, 7, 24, int(12.5 * wide + 0.5), 2) + 0.28 * ng_tn(X, f, 48, -14, int(10.0 * wide + 0.5), 4);
	}
	return h * abs(p.y) * (kind == 2 && p.y < 0.0 ? -1.0 : 1.0) * fade;
}

// sun cups, the bowls the sun melts into old snow, one against the next with a sharp rim between: n of them in 256 m. 0 in a bowl's middle, 1 on a rim
float ng_cups(vec2 s, int n) {
	vec2 u = s * (float(n) / 256.0);
	vec2 e0 = floor(u);
	float best = 9.0;
	for (int k = 0; k < 9; k++) {
		ivec2 o = ivec2(k % 3 - 1, k / 3 - 1);
		vec2 e = vec2(o) + 0.12 + 0.76 * ng_h2(((ivec2(e0) + o) % ivec2(n) + ivec2(n)) % ivec2(n) + ivec2(2711)) - (u - e0);
		best = min(best, dot(e, e));
	}
	return min(1.8 * best, 1.0);
}

// loose stones lie in drifts, not strewn evenly: how many times its soil's share a place has
float ng_drift(ivec2 X, vec2 f) {
	return 0.25 + 1.50 * smoothstep(-0.18, 0.24, 0.40 * ng_tn(X, f, 4, 3, 38, 59) + 0.30 * ng_tn(X, f, 5, -12, 49, 61) + 0.40 * ng_tn(X, f, 15, 8, 23, 47) + 0.26 * ng_tn(X, f, 24, 7, 11, 53));
}

// how stony a place is w metres from a trail's middle, where it would be `many`: the wash has bared the trail's own stones (own: how many its soil
// has) and feet have kicked them aside, so they lie heaped in drifts along its edges, and a few of them trodden into it. (By the turf beside it
// alone, a meadow's trail had none. And a drift is a heap, 2 and not 1 at its thickest: one stone in two squares of a hand's breadth was a few dots)
float ng_kicked(float many, float own, float w, float drift) {
	float trod = 1.0 - smoothstep(0.70, 1.55, w);
	float edge = smoothstep(0.35, 0.95, w) * (1.0 - smoothstep(1.25, 2.3, w));
	return clamp(many * (1.0 - 0.70 * trod) + (1.0 - exp(-6.0 * own)) * (edge * (0.62 + 1.90 * smoothstep(0.22, 1.12, drift)) + 0.50 * trod * smoothstep(0.25, 1.30, drift)), 0.0, 2.0);
}

// how far inside its own ground the soil of a slot of the rules' table lies (BsGround wide_a), 0 on its edge: its tussocks and its waves run out there and
// are not cut in half
float ng_inside(int slot, BsGround g) {
	int k = slot & 63;
	int i = k == 24 ? 7 : (k < 18 && k % 3 == 0 ? k / 3 : 9);
	if (i > 7 || ng_meadow < 0.5) {
		return 1.0;
	}
	return smoothstep(0.40, 0.85, (slot >> 6) == g.row_a ? g.wide_a[i >> 2][i & 3] : g.wide_b[i >> 2][i & 3]);
}

void fragment() {
	ivec2 px = ivec2(floor(FRAGCOORD.xy));
	ivec2 t = ng_window.xy + ((px / 128 - ng_window.xy) & ivec2(7));
	float tx = float(ng_window.z) / 128.0;
	vec2 at = (vec2(px & ivec2(127)) + 0.5) * tx;
	vec2 s = vec2((t * ng_window.z) & ivec2(255)) + at;      // the place, whole 256 m left out: the pictures lie there as they do in the ground's shader
	vec2 q = vec2(t * ng_window.z) + at;              // and in the scene's frame, where its noise is read
	vec3 n;
	float leave;
	vec4 w;
	float y = ng_land(s, n, leave, w);
	vec2 rills;
	vec4 post = ng_air(s, w, rills);
	float macro = vn(q * macro_scale) * 0.6 + vn(q * macro_scale * 3.7) * 0.4;
	// a trail, where one runs here (krator/land_ways.gd): the metres to its middle, and the way they grow
	vec2 here = vec2((t - ng_window.xy) * ng_window.z) + at;
	vec2 across = vec2(0.0);
	float way = ng_ways > 0 ? ng_way_at(here, across) : 99.0;
	float told = way > 98.0 ? 0.0 : 1000.0 + way;
	// or a track, a fifth as wide (ng_track)
	float slim = 1.0;
	if (abs(way) > 7.0) {
		vec2 up;
		float k = ng_track(s, y, n, leave, post, up);
		if (k < 98.0) {
			slim = BS_TRACK;
			across = up;
			way = k;
			told = 3000.0 + k;
		}
	}
	BsGround g = bs_ground(vec3(s.x, y, s.y), vec3(q.x + 0.004, y, q.y + 0.004), vec3(tx, 0.0, 0.0), vec3(0.0, 0.0, tx), n, n.y,
		clamp(post.x, 0.0, 1.0), 0.0, 0.0, vec3(macro, 0.0, 0.0), told);
	int la = int(bs_t(g.s1 & 63, g.s1 >> 6).x + 0.5);
	int lb = int(bs_t(g.s2 & 63, g.s2 >> 6).x + 0.5);
	vec4 a = texelFetch(ng_soils, ivec2(la, 0), 0);
	vec4 b = texelFetch(ng_soils, ivec2(lb, 0), 0);
	float bare = 1.0 - smoothstep(0.15, 0.75, ng_meadow > 0.5 ? g.wide_a[1].z + g.wide_b[1].z : g.rock);      // (a rock face is no heap of soil)
	ivec2 X = t * ng_window.z + ivec2(floor(at));
	vec2 f = fract(at);
	float shape = mix(ng_shape(s, X, f, a, tx) * ng_inside(g.s1, g), g.share > 0.003 ? ng_shape(s, X, f, b, tx) * ng_inside(g.s2, g) : 0.0,
		smoothstep(0.15, 0.85, g.share)) * bare;
	float grain = mix(a.x, b.x, g.over) * (g.h - 0.5) * bare;
	vec4 more = mix(texelFetch(ng_soils, ivec2(la, 1), 0), texelFetch(ng_soils, ivec2(lb, 1), 0), vec4(g.share, g.share, smoothstep(0.38, 0.62, g.share), g.share));
	float lumps = mix(texelFetch(ng_soils, ivec2(la, 3), 0).z, texelFetch(ng_soils, ivec2(lb, 3), 0).z, g.share);
	float rilled = mix(texelFetch(ng_soils, ivec2(la, 3), 0).y, texelFetch(ng_soils, ivec2(lb, 3), 0).y, g.share);      // how deep the rain cuts it
	float grassy = 0.0;
	// (what stands or sinks with its soil goes over from the one to the next within a stride. Cut off where the turf itself ends, a hummock was a wall a hand
	// and a half high, a dune's wave ended in the air over a yard of grit, and a rill's bed began there: seen against the sun, a black pit beside every bare
	// spot. A little of the bank keeps the turf's own edge)
	if (ng_meadow > 0.5) {
		vec4 lies = vec4(0.0);
		float left = 1.0;
		for (int k = 0; k < 16; k++) {
			int i = k & 7;
			float w = k < 8 ? g.wide_a[i >> 2][i & 3] : g.wide_b[i >> 2][i & 3];
			if (w > 0.004 && i != 6) {
				int soil = int(bs_t(i == 7 ? 24 : 3 * i, k < 8 ? g.row_a : g.row_b).x + 0.5);
				lies += w * vec4(texelFetch(ng_soils, ivec2(soil, 1), 0).zw, texelFetch(ng_soils, ivec2(soil, 3), 0).zy);
				left -= w;
			}
		}
		lies += left * vec4(more.zw, lumps, rilled);
		more.z = mix(more.z, lies.x, 0.8);
		more.w = lies.y;
		lumps = lies.z;
		rilled = lies.w;
		grassy = g.wide_a[1].w + g.wide_b[1].w;
	}
	// one soil lies on another: turf stands on its own bank over the bare ground, and the frost and the wash have heaved it all
	shape += (more.z + more.w * (1.35 * ng_tn(X, f, 3, 4, 17, 61) + 0.75 * ng_tn(X, f, 12, -5, 19, 67))) * bare;
	// turf that has grown over its own old tussocks lies in hummocks: round tops a stride or two apart, narrow lanes between, here more and there hardly any
	float lane = 0.0;
	if (lumps > 0.0) {
		float hump = lumps * bare * (0.30 + 1.10 * smoothstep(-0.16, 0.20, ng_tn(X, f, 3, 4, 43, 151)))
			* (ng_domes(ng_tn(X, f, 5, 12, 25, 149)) + 0.45 * ng_domes(ng_tn(X, f, 15, 8, 19, 157)));
		shape += hump;
		lane = smoothstep(-0.004, -0.040, hump);
	}
	float stony = clamp(more.x * ng_drift(X, f), 0.0, 1.0) * bare;
	// on a slope the rain has cut it: large rills, and small ones running down into them, shallow where the grass holds the ground. Stones gather in their beds
	float cut = rilled * bare * mix(1.0 - 0.7 * clamp(g.sward, 0.0, 1.0), 1.0 - 0.8 * smoothstep(0.05, 0.60, grassy), ng_meadow)
		* smoothstep(mix(0.12, 0.18, ng_meadow), mix(0.50, 0.54, ng_meadow), length(n.xz) / max(n.y, 0.05)) * (0.45 + 0.95 * smoothstep(-0.20, 0.25, ng_tn(X, f, 3, -4, 47, 83)));
	if (cut > 0.01) {
		vec2 down = normalize(n.xz);
		vec3 big = ng_rills(X, f, down, 4, 3, 19, 2.1, 89);
		vec3 mid = ng_rills(X, f, normalize(down - 0.8 * big.yz), 12, 5, 21, 0.85, 97);
		vec3 low = ng_rills(X, f, normalize(down - 0.6 * big.yz - 0.6 * mid.yz), 8, -15, 11, 0.34, 101);
		vec3 bed = 0.5 - 0.5 * vec3(big.x, mid.x, low.x);
		bed *= bed;
		shape += cut * (0.05 - 0.21 * bed.x - 0.085 * bed.y - 0.030 * bed.z);
		stony = clamp(stony + cut * 0.35 * bed.x * bed.x * step(0.02, more.x), 0.0, 1.0);
	}
	// THE TRAIL: trodden hard, so its lumps are worn low, and a little hollow; level from side to side on a slope, cut in above and built out below;
	// a bank a hand high along it, with the turf's own edge on top. Most of its stones feet have kicked aside, and they lie along its edges
	float loose = more.x;      // (how stony the ground beside it is)
	if (g.way < 9.0) {
		loose = (g.s1 & 63) == 48 ? (g.share > 0.003 ? texelFetch(ng_soils, ivec2(lb, 1), 0).x : loose) : ((g.s2 & 63) == 48 ? texelFetch(ng_soils, ivec2(la, 1), 0).x : loose);
		// (a beast's track is a line worn smooth, and half as deep: with the trail's own rubble in it, cut as deep, it was a ditch)
		float hoof = slim == 1.0 ? 0.0 : 1.0;
		grain *= 1.0 - 0.35 * hoof * g.trod;
		shape *= 1.0 - mix(0.55, 0.85, hoof) * g.trod;
		shape += clamp(dot(n.xz, across) / max(n.y, 0.3) * way, -0.16, 0.16) * (1.0 - smoothstep(1.2, 2.6, g.way)) * (1.0 - 0.45 * hoof);
		shape += 0.15 * slim * smoothstep(0.75, 1.75, g.way) * (1.0 - smoothstep(3.2, 8.0, g.way)) - 0.045 * (1.0 - smoothstep(0.2, 1.1, g.way)) * (1.0 - 0.5 * hoof);
		float own = 0.0;
		shape += g.trod * 0.045 * ng_tn(X, f, 11, 7, 9, 137);      // (uneven underfoot)
		if (slim == 1.0) {
			own = texelFetch(ng_soils, ivec2(int(bs_t(48, g.s1 >> 6).x + 0.5), 1), 0).x;
			// where rain has run down it a groove that wanders from one side to the other, lost and found
			float run = way - 1.7 * ng_tn(X, f, 5, 2, 23, 131);
			shape -= g.trod * 0.042 * exp(-run * run / 0.020) * smoothstep(-0.10, 0.12, ng_tn(X, f, 3, 5, 17, 139));
		}
		stony = ng_kicked(stony, own, g.way, ng_drift(X, f));
		shape += 0.035 * smoothstep(0.7, 1.9, stony);
	}
	// a boulder lies among its own rubble, with the soil crept up round it
	float foot = 0.0;
	float creep = 0.0;
	ivec2 bc = ivec2(floor(s / 2.0));
	for (int k = 0; k < 9; k++) {
		ivec2 c = bc + ivec2(k % 3 - 1, k / 3 - 1);
		if (ng_stone(c, 3, 1.0).z <= 0.0) {
			continue;
		}
		float many = clamp(loose * ng_drift(X + 2 * c + 1 - ivec2(floor(s)), vec2(0.0)), 0.0, 1.0);
		if (g.way < 6.0 && slim == 1.0) {
			vec2 any;
			many *= step(BS_WAY + 1.1, abs(ng_way_at(here + 2.0 * vec2(c) + 1.0 - s, any)));
		}
		vec4 r = ng_stone(c, 3, many * bare);
		if (r.z > 0.0) {
			float e = distance(s, (vec2(c) + r.xy) * 2.0) / r.z;
			foot = max(foot, 1.0 - smoothstep(0.9, 2.8, e));
			creep = max(creep, r.z * (1.0 - smoothstep(0.6, 2.0, e)));
		}
	}
	shape += 0.20 * creep;
	stony = max(stony, foot * bare * smoothstep(0.02, 0.10, loose) * (1.0 - 0.7 * g.trod));
	// SNOW, where the ground's shader paints it (one function for both): a drift ends in a lip a few fingers high and rises behind it to a hand and a
	// half, fills the hollows and buries the stones. Here the wind has carved it in ripples, there the sun has melted it into cups
	float snow = 0.0;
	float bank = 0.0;
	if (y > g.snow_y - 2.4 * snow_soft) {
		float rs = smoothstep(0.97, 0.80, n.y) * smoothstep(0.30, 0.55, n.y);
		float hollow = rs > 0.001 ? rs * (0.50 * bs_gullies(q, n, macro, tx, vec3(rills, rills.x)).z - 0.22) : 0.0;
		float in_ = bs_snow(vec3(q.x, y, q.y), n, n.y, 0.5 * tx, 0.0, g.snow_y, snow_soft, g.snow_k, g.slow, 0.0, hollow).x;
		snow = 1.0 / (1.0 + exp(-7.0 * in_));
		if (snow > 0.002) {
			in_ = max(in_, 0.0);
			float sun = smoothstep(-0.12, 0.12, ng_tn(X, f, 3, 4, 31, 107) + 0.4 * ng_tn(X, f, 12, -5, 23, 109));
			float cups = sun > 0.0 ? 0.085 * (ng_cups(s + 0.14 * vec2(ng_tn(X, f, 4, 3, 4, 113), ng_tn(X, f, 4, 3, 4, 127)), 480) - 0.42) : 0.0;
			float blown = sun < 1.0 ? ng_shape(s, X, f, vec4(0.0, 0.034, 170.0, 1.0), tx) : 0.0;
			bank = snow * (0.045 + 0.105 * (1.0 - exp(-in_ / 7.0)) + mix(blown, cups, sun) * (1.0 - exp(-in_ / 2.5)));
		}
	}
	// and where the year is too dry for turf, here and there a tussock of dry grass, by the soil: none on salt, few on a dune
	vec4 air = post * vec4(1.0, 4080.0, 63.75, 1.0) - vec4(0.0, 0.0, 40.0, 0.0);      // (rain in millimetres a year, warmth in degrees)
	float scrub = mix(texelFetch(ng_soils, ivec2(la, 3), 0).x, texelFetch(ng_soils, ivec2(lb, 3), 0).x, g.share)
		* smoothstep(40.0, 190.0, air.y) * smoothstep(-9.0, -3.0, air.z) * smoothstep(-0.10, 0.16, ng_tn(X, f, 5, 12, 83, 71) + 0.5 * ng_tn(X, f, 4, -3, 11, 73))
		* (1.0 - g.trod);
	// and the biome's own grass stands thinly on its other soils, in drifts: up through the moss, the lichen and the litter, and here and there on the
	// gravel, and longest in the lanes between the hummocks, where the water stays. (Without a blade on them a mossy heath was green felt, and a meadow
	// ended at its soil's edge as if cut out)
	float thin = mix(texelFetch(ng_soils, ivec2(la, 4), 0).x, texelFetch(ng_soils, ivec2(lb, 4), 0).x, g.share) * smoothstep(60.0, 320.0, air.y)
		* smoothstep(-9.0, -3.0, air.z) * (0.40 + 0.75 * smoothstep(-0.20, 0.22, ng_tn(X, f, 7, 10, 79, 163) + 0.5 * ng_tn(X, f, 5, -2, 13, 167)) + 0.80 * lane) * (1.0 - g.trod);
	float green = max(g.sward, thin);
	float grass = floor(clamp(max(green, scrub), 0.0, 1.0) * mix(0.50, 1.0, smoothstep(0.9, 2.3, g.way)) * bare * (1.0 - snow) * smoothstep(0.3, 0.9, leave) * 15.0 + 0.5);
	shape = shape * (1.0 - 0.62 * snow) + bank;
	// (how stony it is goes under 0 on a trail: there no boulder lies, ng_stone)
	stony *= slim == 1.0 && g.way < BS_WAY + 1.1 ? -1.0 : 1.0;
	COLOR = vec4(vec3(grain * (1.0 - snow) + shape, shape, stony * (1.0 - 0.94 * snow)) * leave,
		grass + (scrub > green ? 0.0 : 0.02 + 0.95 * clamp(g.lush + 0.25 * lane, 0.0, 1.0)));
}
