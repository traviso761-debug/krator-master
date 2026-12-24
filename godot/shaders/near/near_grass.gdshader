// THE NEAR GROUND's grass (krator/near_ground.gd): the hero slice's tussocks and the short growth between them (krator/hero/ground/
// hero_ground.gd _tussock and _sward, shaders/hero/grass_blades), standing wherever the biome's own soils have grass, as thick as they have
// it and in its two colours. One instance is one cell of the land: level 0 and up are the tussocks, -1 and down the short growth. Where,
// how tall and of what kind is read in the vertex stage off the maps the ground under it is laid with (near_lie: a is the grass's share
// and how lush it is), so the blades cannot stand where the ground is bare. Every blade is then bent, turned, cut short, laid over or
// broken by its own number, so no two tussocks are alike though they share a mesh.
// VERTEX: the blade's midline from its foot, at height 1, the wind blowing along +x; NORMAL: the way across the blade; UV: half its width
// (signed, metres), the place up it; UV2: its foot; COLOR: its number, 1 on a seed head (0.5 its stalk), how limp it is, how far out it grows.
shader_type spatial;
render_mode cull_disabled, skip_vertex_transform, specular_disabled;

#include "res://shaders/lib/klight.gdshaderinc"
#include "res://shaders/lib/near_ground.gdshaderinc"

uniform sampler2D bs_map_id : filter_nearest, repeat_disable;      // the biomes' map and their table (krator/biome_soils.gd)
uniform sampler2D bs_rules : filter_nearest, repeat_disable;
uniform sampler2D ng_soils : filter_nearest, repeat_disable;       // a column a soil (krator/near_ground.gd soils_table). Row 1: .g how many set seed. Row 2: a tussock's height, how many of them, the short growth's height, how thick it is
uniform vec4 bs_box = vec4(0.0, 0.0, 1.0, 1.0);
uniform int bs_pairs = 0;
uniform vec2 noise_off = vec2(0.0);      // the local frame's zero in the scene's
uniform vec3 ng_eye = vec3(0.0);
uniform vec3 sun_w = vec3(0.0, 1.0, 0.0);
uniform float px_angle = 0.0013;         // radians a pixel covers at the middle of the frame
instance uniform vec2 reach = vec2(-1.0, 9.0);      // metres from the eye this level is drawn over
instance uniform float level = 0.0;
instance uniform float last = 0.0;       // 1 on the level past which there are no more blades

const float NEAR_TUFT = 0.4;             // metres a tussock has to itself: 640 of them in 256 m
const float NEAR_TURF = 0.32;            // a square of the short growth: 800

varying vec3 v_n;
varying vec3 v_c;
varying vec4 v_k;        // open to the sky, sun reaching it past the others, light it lets through, the gleam along it
varying float v_far;     // the sun past the ranges and the clouds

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

void vertex() {
	bool turf = level < -0.5;
	float cs = turf ? NEAR_TURF : NEAR_TUFT;
	float id = COLOR.r;
	float at = UV.y;
	ivec2 c = ivec2(floor((MODEL_MATRIX[3].xz + ng_shift) / cs));
	ivec2 n = ivec2(turf ? 800 : 640);
	ivec2 cw = (c % n + n) % n;
	vec2 a = ng_h2(cw + (turf ? 517 : 3307));
	vec2 b = ng_h2(cw + ivec2(911, 357));
	vec2 toe = vec2(c) + 0.5;
	float num;
	if (turf) {
		vec2 f = a.y > 0.5 ? UV2.yx : UV2;
		toe += f * vec2(fract(a.x * 5.3) > 0.5 ? 1.0 : -1.0, fract(a.y * 7.1) > 0.5 ? 1.0 : -1.0);
		num = a.x;
	} else {
		// (they draw together in clumps, four cells to a clump, with lanes between)
		vec2 m = ng_h2((cw >> ivec2(2)) + 4111);
		toe += (a - 0.5) * 0.96;
		toe += (vec2(c - (cw & ivec2(3))) + (0.2 + 0.6 * m) * 4.0 - toe) * (0.10 + 0.34 * fract(m.x * 9.7));
		num = fract(a.x * 17.31 + b.x * 7.13);
	}
	toe *= cs;
	float g = texelFetch(ng_wide, ivec2(floor(toe * 8.0)) & ivec2(1023), 0).a;
	float lush = clamp((fract(g) - 0.02) / 0.95, 0.0, 1.0);
	g = floor(g) / 15.0;
	// the biome whose ground this is, and its grass
	vec2 w = toe - ng_shift;
	vec2 pair = textureLod(bs_map_id, (w + noise_off - bs_box.xy) * bs_box.zw, 0.0).rg * 255.0;
	vec4 pr = texelFetch(bs_rules, ivec2(0, bs_pairs + int(pair.x + 0.5)), 0);
	int row = int((pair.y < 128.0 ? pr.x : pr.y) + 0.5);
	int soil = int(texelFetch(bs_rules, ivec2(24, row), 0).x + 0.5);
	vec4 kind = texelFetch(ng_soils, ivec2(soil, 2), 0);
	float thick = smoothstep(0.24, 0.76, 0.6 * ng_vn(toe, 74, 17) + 0.4 * ng_vn(toe, 222, 3));      // the field's own patches, rank and thin
	float H;
	float many;
	if (turf) {
		// (where there is little of it, it stands in tufts with bare ground between, not as a blade here and a blade there)
		H = kind.z * mix(0.55, 1.35, thick) * (0.70 + 0.30 * g);
		many = kind.w * mix(0.66, 1.08, thick) * smoothstep(-0.10, 0.14, 1.45 * g - 0.12 - 0.65 * ng_vn(toe, 600, 43) - 0.35 * ng_vn(toe, 1500, 57)) * step(0.02, g);
	} else {
		H = kind.x * mix(0.26, 1.12, pow(b.x, 1.9)) * (0.60 + 0.40 * g) * mix(0.76, 1.18, thick);
		H *= step(b.y, min(g * mix(0.45, 1.55, thick), 0.96) * kind.y) * step(0.05, g);
		many = clamp(0.34 + 1.5 * H, 0.0, 1.0);             // a tussock keeps as many of its blades as its size asks
	}
	float head = step(0.75, COLOR.g);
	float stalk = step(0.25, COLOR.g);
	float b1 = fract(id * 43.17 + num * 17.71);
	float b2 = fract(b1 * 91.7 + id * 3.3);
	// the blades thin out toward the next level, which has two in five of them, and each grows broader for it
	float d = distance(w, ng_eye.xz) * (0.94 + 0.12 * (turf ? id : num));
	float s = clamp((d - max(reach.x, 0.0)) / max(reach.y - max(reach.x, 0.0), 0.1), 0.0, 1.0);
	many *= last > 0.5 ? 1.0 - smoothstep(0.35, 1.0, s) : mix(1.0, 0.42, s);
	float own = stalk > 0.5 ? 1.0 : 1.0 - smoothstep(many, many + 0.10, b2 * 1.08);
	H *= step(reach.x, d) * step(d, reach.y) * (last > 0.5 ? 1.0 - smoothstep(0.62, 1.0, s) : 1.0) * smoothstep(0.0, 0.2, ng_reach.y - d);
	float dry = 1.0 - lush;
	// only tall, dry grass sets seed
	float seed = texelFetch(ng_soils, ivec2(soil, 1), 0).g * smoothstep(0.10, 0.70, dry + 0.5 * (fract(num * 3.3) - 0.5)) * smoothstep(0.35, 0.60, H / max(kind.x, 0.01));
	if (H * own < 0.008 || (stalk > 0.5 && seed < b1)) {
		VERTEX = vec3(0.0);
		NORMAL = vec3(0.0, 1.0, 0.0);
		v_n = NORMAL;
		v_c = vec3(0.0);
		v_k = vec4(0.0);
		v_far = 1.0;
	} else {
		vec2 blow = normalize(atm_wind + vec2(1.0e-3, 0.0));
		// how the wind has laid the grass: turned in slow eddies, and flat in the few places it has given way
		float turn = (ng_vn(toe, 54, 31) - 0.5) * 2.4 + (ng_vn(toe, 169, 5) - 0.5) * 1.4;
		vec3 lie = vec3(blow.x * cos(turn) - blow.y * sin(turn), blow.x * sin(turn) + blow.y * cos(turn), smoothstep(0.60, 0.80, ng_vn(toe, 87, 77)));
		// its frame: x downwind, more or less
		float t0 = (num - 0.5) * (turf ? 1.2 : 2.6);
		float t1 = t0 + (b1 - 0.5) * 1.3;
		float mir = fract(num * 3.9) > 0.5 ? 1.0 : -1.0;
		vec2 e0 = vec2(lie.x * cos(t0) - lie.y * sin(t0), lie.x * sin(t0) + lie.y * cos(t0));
		vec2 e1 = vec2(lie.x * cos(t1) - lie.y * sin(t1), lie.x * sin(t1) + lie.y * cos(t1));
		vec3 v = VERTEX * mix(0.60, 1.16, stalk > 0.5 ? 0.8 : fract(b2 * 13.7)) * own;
		vec3 x = NORMAL;
		v.z *= mir;
		x.z *= mir;
		vec3 r = vec3(e1.x * v.x - e1.y * v.z, v.y, e1.y * v.x + e1.x * v.z);
		vec3 sd = vec3(e1.x * x.x - e1.y * x.z, x.y, e1.y * x.x + e1.x * x.z);
		vec2 foot = turf ? vec2(0.0) : (e0 * UV2.x + vec2(-e0.y, e0.x) * UV2.y * mir) * H;
		// wind: what has bent it for good, a gust front walking over the field, and a shiver of its own; some have fallen
		float gust = ng_vn(toe - blow * atm_time * 2.6, 12, 91) * 0.65 + ng_vn(toe - blow * atm_time * 2.6, 34, 4) * 0.35;
		float over = (0.10 + 0.42 * fract(num * 6.7) + 0.95 * lie.z + (0.25 + 0.4 * clamp(atm_gust_amp, 0.0, 1.5)) * gust * gust) * (0.55 + 0.90 * COLOR.b);
		if (stalk < 0.5 && b2 > 0.94) {
			over += 0.9;
		}
		float phi = over * (0.35 + 0.65 * at) + 0.045 * at * sin(atm_time * (2.3 + 2.0 * id) + id * 40.0 + toe.x * 0.7);
		float al = dot(r.xz, lie.xy);
		float R = length(vec2(al, r.y));
		float a0 = atan(al, r.y + 1.0e-5);
		float a1 = a0 + phi * clamp(1.0 - max(a0, 0.0) / 1.5, 0.0, 1.0);
		r.xz += lie.xy * (R * sin(a1) - al);
		r.y = R * cos(a1);
		// and some are broken: past the kink they hang to the ground
		if (stalk < 0.5 && b1 > 0.95) {
			r.y *= 1.0 - smoothstep(0.45, 1.0, at);
		}
		vec3 p = vec3(foot.x, 0.0, foot.y) + r * H;
		// it stands on the slope, not in it, and on the lump, not under it
		vec3 gn;
		float leave;
		vec4 k;
		float land = ng_land(toe, gn, leave, k) + ng_relief(toe, w, d);
		p.y -= dot(gn.xz, p.xz) / max(gn.y, 0.3);
		// whoever walks through it
		vec2 aside = w + p.xz - ng_feet.xy;
		float push = smoothstep(0.42, 0.10, length(aside)) * at * ng_feet.z;
		p.xz += normalize(aside + 1.0e-4) * push * 0.18;
		p.y *= 1.0 - 0.65 * push;
		vec3 wpos = vec3(w.x, land, w.y) + p;
		vec3 eye = ng_eye - wpos;
		float dist = length(eye);
		eye /= dist;
		// a blade thinner than a pixel is drawn as a thread that faces the eye
		vec3 along = normalize(r + vec3(0.0, 0.04, 0.0));
		float hw = abs(UV.x) * mix(1.0, 1.5, s);
		float px = dist * px_angle;
		vec3 across = normalize(cross(along, eye) + vec3(1.0e-5));
		across *= sign(dot(across, sd) + 1.0e-4);
		sd = normalize(mix(sd, across, smoothstep(1.4, 0.5, hw / px)));
		wpos += sd * sign(UV.x) * max(hw, px * (0.32 + 0.05 * abs(level)) * step(1.0e-5, hw));
		// the light on it: a blade turns its own way, but a tussock is round and is lit as one
		vec3 bn = normalize(cross(along, sd));
		bn *= sign(dot(bn, eye) + 1.0e-4);
		vec3 q = p / H;
		vec3 mid = vec3(lie.x, 0.0, lie.y) * 0.34 * min(over, 1.2);
		vec3 en = normalize(vec3(q.x - mid.x, (q.y - 0.22) * 0.9 + 0.18, q.z - mid.z));
		v_n = normalize(mix(bn, turf ? vec3(0.0, 1.0, 0.0) : en, turf ? 0.30 : clamp(0.42 + 0.012 * dist, 0.42, 0.80)) + vec3(0.0, 0.22, 0.0));
		float sun;
		float open;
		if (turf) {
			// a low sun reaches only the tops: it has crossed the more blades the deeper it comes, and the tussocks before them
			sun = exp(-max(1.0 - q.y, 0.0) * H * 7.5) * mix(1.0, 0.62, smoothstep(0.15, 0.70, g * kind.y * mix(0.45, 1.5, thick)));
			open = mix(0.42, 1.0, smoothstep(0.0, 0.75, q.y));
		} else {
			// the sun's way out through the tussock, a flattened ball of blades
			vec3 rad = vec3(0.62, 0.56, 0.62);
			vec3 e = (q - mid - vec3(0.0, 0.36 - 0.12 * min(over, 1.0), 0.0)) / rad;
			vec3 l = sun_w / rad;
			float A = dot(l, l);
			float B = dot(e, l);
			float C = dot(e, e) - 1.0;
			float D = B * B - A * C;
			sun = 1.0;
			if (D > 0.0) {
				float out_ = (-B + sqrt(D)) / A;
				float in_ = max((-B - sqrt(D)) / A, 0.0);
				sun = exp(-max(out_ - in_, 0.0) * (level < 0.5 ? 1.0 : 1.5) * (0.5 + 0.5 * many));
			}
			sun *= mix(1.0, smoothstep(-0.20, 0.55, q.y), smoothstep(0.30, 0.75, g * kind.y) * (level < 0.5 ? 0.40 : 0.70));
			open = mix(0.26, 1.0, smoothstep(0.02, 0.80, q.y + 0.42 * length(q.xz)));
		}
		// what the lumps and the stones round its foot throw on it
		vec4 shade = textureLod(ng_wide_shade, toe / NG_WIDE, 0.0);
		sun *= mix(mix(0.45, 1.0, shade.r), 1.0, smoothstep(0.02, 0.22, p.y));
		v_far = shade.b;
		// straw and green in one tussock: the old blades hang outside, the new stand in the middle and dry from the tip
		float drift = 0.5 * ng_vn(toe, 18, 23) + 0.3 * ng_vn(toe, 41, 61) + 0.2 * ng_vn(toe, 120, 9);
		float straw = clamp(0.04 + 0.92 * clamp(dry + 0.6 * (drift - 0.5), 0.0, 1.0) + 0.40 * (fract(num * 9.1) - 0.5) + 0.42 * (COLOR.a - 0.45), 0.03, 0.97);
		float old = smoothstep(straw + 0.10, straw - 0.10, fract(id * 3.7 + num));
		vec3 green = texelFetch(bs_rules, ivec2(38, row), 0).rgb * (1.45 + 0.85 * fract(id * 11.9));
		vec3 pale = texelFetch(bs_rules, ivec2(37, row), 0).rgb;
		pale = mix(pale, vec3(dot(pale, vec3(0.30, 0.55, 0.15))) * vec3(1.30, 1.02, 0.60), 0.45) * (1.90 + 1.10 * fract(id * 13.3));
		green = mix(green, pale, smoothstep(0.55, 1.05, at + 0.25 * (fract(id * 17.0) - 0.5)) * 0.65);
		vec3 col = mix(green, pale, old);
		col = mix(col, pale * (1.10 + 0.4 * id), head);
		col *= (0.84 + 0.32 * drift) * (0.88 + 0.24 * fract(num * 23.1));
		col = mix(col * vec3(0.72, 0.66, 0.56), col, smoothstep(0.0, 0.35, at));
		// (far off a blade is a pixel's worth of the field: it takes the colour the ground has there, or the meadow ends in a ring)
		vec3 field = mix(texelFetch(bs_rules, ivec2(37, row), 0).rgb, texelFetch(bs_rules, ivec2(38, row), 0).rgb, lush);
		col = mix(col, field * (1.15 + 0.35 * at + 0.30 * (fract(id * 11.9) - 0.5)), 0.85 * smoothstep(7.0, 34.0, dist));
		v_c = col * mix(0.62, 1.0, open);
		// a dry blade is glossy along its length
		vec3 hv = normalize(sun_w + eye);
		float gl = dot(along, hv);
		gl = 1.0 - gl * gl;
		gl *= gl;
		gl *= gl;
		gl *= gl;
		v_k = vec4(open * mix(shade.g, 1.0, smoothstep(0.0, 0.3, p.y)), sun, mix(0.55, 1.0, old) * (0.75 + 0.5 * at), gl * gl * smoothstep(0.1, 0.5, at) * mix(0.4, 1.0, old));
		VERTEX = (VIEW_MATRIX * vec4(wpos, 1.0)).xyz;
		NORMAL = (VIEW_MATRIX * vec4(v_n, 0.0)).xyz;
	}
}

void fragment() {
	k_sun_shade = clamp(v_far, 0.0, 1.0);
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(v_n), 0.0)).xyz);
	ALBEDO = clamp(v_c, vec3(0.0), vec3(1.0));
	ROUGHNESS = 0.95;
	SPECULAR = 0.0;
	AO = clamp(v_k.x, 0.0, 1.0);           // (read outside a blade thinner than a pixel, a varying runs away)
}

void light() {
	float nl = dot(NORMAL, LIGHT);
	float d = clamp(nl * 0.80 + 0.20, 0.0, 1.0);
	// a dry blade is a thin window: it glows with the sun behind it
	float b = max(dot(-VIEW, LIGHT), 0.0);
	float thru = clamp(v_k.z, 0.0, 1.3) * (0.30 * clamp(-nl * 0.8 + 0.35, 0.0, 1.0) + 1.05 * b * b * b * b);
	float att = klight_att(ATTENUATION, LIGHT_IS_DIRECTIONAL, LIGHT, VIEW_MATRIX, k_sun_shade);
	DIFFUSE_LIGHT += (vec3(d) + vec3(1.0, 0.88, 0.60) * thru + 0.55 * clamp(v_k.w, 0.0, 1.0)) * clamp(v_k.y, 0.0, 1.0) * att * LIGHT_COLOR / PI;
}
