// The rim's ground: a grid that follows the camera, its height read from the baked maps (rings of doubling cells whose
// outer cells slide onto the next ring's posts). Turf, straw, earth, gravel and moss lie over one another by their own
// relief, and rock comes through them: the shelf at the lip and the bare backs inland. Past the shelf's edge nothing is
// drawn: the wall stands there (rock_wall).
shader_type spatial;
render_mode specular_disabled;

#include "ground_light.gdshaderinc"
#include "ground_maps.gdshaderinc"
#include "ground_sward.gdshaderinc"
#include "ground_scatter.gdshaderinc"
#include "rock_strata.gdshaderinc"

uniform vec2 eye_xz;
instance uniform float cell = 1.0;
instance uniform float half_ = 128.0;   // cells from a grid's middle to its edge
instance uniform float sink = 0.0;      // metres the grid that throws the shadows lies under the drawn one
// 0 turf, 1 thatch, 2 path, 3 gravel, 4 moss, 5 fines: colour + relief, normal.xy + roughness + occlusion
// (soil_c and soil_n, declared in rock_strata; the rock's own maps there too)
uniform float blades = 1.0;            // 1 when grass is drawn, 0 without
uniform float blade_reach = 60.0;      // metres to where the ground stands in for the last of the blades
uniform float tuft_shadow = 9.0;       // metres to which the tussocks throw real shadows; past it they are drawn here
uniform float stones = 1.0;            // 1 when the loose stones are drawn
uniform float debug_view = 0.0;

varying vec3 v_w;
varying float v_grass;
varying float v_bare;
varying float v_sun;                   // the low sun past the soil's own clods, the small stones and the far tussocks

const float CRAG = 4.6;                 // metres a repeat of the slab picture covers

// each picture's tile in metres; a kind's lookup is moved by its number times 3.1, so no two repeat together
const float TILE[6] = { 2.5, 2.7, 2.15, 1.7, 1.15, 1.6 };
const float SHARP = 0.62;              // the pictures are read this much finer than the pixel asks: there is no blur to hide in

float relief(vec2 p, float k) {
	// what the finest rings raise: the very stones and crumbs the pictures show, as finely as the grid can hold them
	float path = hg_cover(p, k, 0.0), stone = hg_cover(p, k, 4.0), bare = hg_cover(p, k, 1.0);
	float lod = max(log2(cell * 950.0) - 0.4, 0.0);
	float a = textureLod(soil_c, vec3((p + 6.2) / TILE[2], 2.0), lod).a, b = textureLod(soil_c, vec3((p + 9.3) / TILE[3], 3.0), lod).a;
	float slab = hg_cover(p, k, 9.0), r = textureLod(rock_c, vec3(p / CRAG, 2.0), 2.0).a;
	return ((a - 0.40) * 0.030 * max(path, bare * 0.8) + (b - 0.45) * 0.045 * stone * (1.0 - path * 0.6)) * (1.0 - slab) + (r - 0.5) * 0.16 * slab;
}

void vertex() {
	vec2 o = MODEL_MATRIX[3].xz;
	vec2 g = VERTEX.xz;
	vec2 d = abs(o + g * cell - eye_xz) / cell;
	float m = clamp((max(d.x, d.y) / half_ - 0.8125) / 0.156, 0.0, 1.0);
	g -= fract(g * 0.5) * 2.0 * m;
	vec2 p = o + g * cell;
	float y = hg_height(p);
	if (cell < 0.2) y += relief(p, hg_core(p)) * (1.0 - smoothstep(9.0, 14.0, distance(p, eye_xz)));
	y -= sink;
	VERTEX = vec3(g.x, y, g.y);
	NORMAL = vec3(0.0, 1.0, 0.0);
	v_w = vec3(p.x, y, p.y);
}

struct Lay { vec3 c; float h; vec3 d; float ao; };
// a scan laid on the land from above and, where the land is steep, from its sides (w: the share of each plane). d: how
// its relief leans the ground's normal, in the world
Lay soil(float id, vec3 q, vec3 qx, vec3 qy, float tile, float far, vec3 w) {
	Lay o; o.c = vec3(0.0); o.h = 0.0; o.d = vec3(0.0); o.ao = 0.0;
	q /= tile; qx *= SHARP / tile; qy *= SHARP / tile;
	if (w.y > 0.01) {
		vec4 c = textureGrad(soil_c, vec3(q.xz, id), qx.xz, qy.xz), n = textureGrad(soil_n, vec3(q.xz, id), qx.xz, qy.xz);
		vec2 l = vec2(n.x, 1.0 - n.y) * 2.0 - 1.0;
		if (far > 0.01) {
			// near scale and one three times as wide, traded by distance, so neither repeats in view
			mat2 r = mat2(vec2(0.83, 0.557), vec2(-0.557, 0.83)) * (1.0 / 3.37);
			vec4 c2 = textureGrad(soil_c, vec3(r * q.xz, id), r * qx.xz, r * qy.xz), n2 = textureGrad(soil_n, vec3(r * q.xz, id), r * qx.xz, r * qy.xz);
			c = mix(c, c2, far * 0.6);
			n.a = mix(n.a, n2.a, far * 0.6);
			l = mix(l, (vec2(n2.x, 1.0 - n2.y) * 2.0 - 1.0) * r * 3.37, far * 0.6);
		}
		o.c += c.rgb * w.y; o.h += c.a * w.y; o.ao += n.a * w.y; o.d += vec3(l.x, 0.0, l.y) * w.y;
	}
	if (w.x > 0.01) {
		vec2 u = vec2(q.z, -q.y), ux = vec2(qx.z, -qx.y), uy = vec2(qy.z, -qy.y);
		vec4 c = textureGrad(soil_c, vec3(u, id), ux, uy), n = textureGrad(soil_n, vec3(u, id), ux, uy);
		o.c += c.rgb * w.x; o.h += c.a * w.x; o.ao += n.a * w.x; o.d += vec3(0.0, n.y * 2.0 - 1.0, n.x * 2.0 - 1.0) * w.x;
	}
	if (w.z > 0.01) {
		vec2 u = vec2(q.x, -q.y), ux = vec2(qx.x, -qx.y), uy = vec2(qy.x, -qy.y);
		vec4 c = textureGrad(soil_c, vec3(u, id), ux, uy), n = textureGrad(soil_n, vec3(u, id), ux, uy);
		o.c += c.rgb * w.z; o.h += c.a * w.z; o.ao += n.a * w.z; o.d += vec3(n.x * 2.0 - 1.0, n.y * 2.0 - 1.0, 0.0) * w.z;
	}
	return o;
}

// the sun along the ground past the soil's own clods: dir the way to it, rise how fast its ray climbs off the ground
float clod_sun(float id, vec2 q, vec2 dx, vec2 dy, float tile, float h0, vec2 dir, float rise, float amp) {
	float s = 0.0, reach = min(amp / max(rise, 0.05), 0.16);
	for (int i = 1; i <= 6; i++) {
		float x = reach * float(i * i + i) / 42.0;
		float h = textureGrad(soil_c, vec3((q + dir * x) / tile, id), dx / tile, dy / tile).a;
		s = max(s, ((h - h0) * amp - x * rise) / (0.0012 + 0.030 * x));
	}
	return 1.0 - clamp(s, 0.0, 1.0);
}

// the shade the loose stones throw and the dark line at their feet: x sun, y sky
vec2 stone_shade(vec2 p, int o, float many, vec2 dir, float rise, float px) {
	float s = PB_CELL[o];
	ivec2 c = ivec2(floor(p / s));
	vec2 a = vec2(1.0);
	for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
		vec4 t = pb_stone(c + ivec2(i, j), o, many);
		if (t.z <= 0.0) continue;
		vec2 e = p - t.xy;
		float along = -dot(e, dir), side = abs(dot(e, vec2(-dir.y, dir.x))), r = t.z;
		float hi = r * 0.62;
		// its shadow narrows as it runs out to where the ray clears its top
		float run = clamp(along * rise / hi, 0.0, 1.0);
		float sh = smoothstep(r * (1.02 - 0.55 * run) + px, r * (0.80 - 0.55 * run) - px, side) * step(-r * 0.5, along) * (1.0 - smoothstep(0.75, 1.0, run));
		a.x *= 1.0 - 0.85 * sh;
		a.y *= 1.0 - 0.72 * exp(-max(length(e) - r * 0.80, 0.0) / (r * 0.30));
	}
	return a;
}

// the same for the tussocks: their darkness at the foot, and past the shadow maps the shade they lay toward the east
vec2 tuft_shade(vec2 p, float g, float th, vec2 dir, float rise, float cast) {
	ivec2 c = ivec2(floor(p / GR_CELL));
	vec2 a = vec2(1.0);
	for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
		vec4 t = gr_tuft(c + ivec2(i, j), g, th);
		if (t.z <= 0.0) continue;
		float w = 0.27 * t.z + 0.015, e = length(p - t.xy) / w;
		a.y *= 1.0 - 0.74 * exp(-0.55 * e * e);
	}
	if (cast > 0.01) {
		bool ew = abs(dir.x) > abs(dir.y);
		int step_ = (ew ? dir.x : dir.y) > 0.0 ? 1 : -1;
		float lean = ew ? dir.y / dir.x : dir.x / dir.y;
		for (int i = 0; i < 5; i++) for (int j = -1; j <= 1; j++) {
			int m = i * step_, q = int(round(lean * float(m))) + j;
			vec4 t = gr_tuft(c + (ew ? ivec2(m, q) : ivec2(q, m)), g, th);
			if (t.z <= 0.0) continue;
			vec2 e = t.xy - p;
			float along = dot(e, dir), side = dot(e, vec2(-dir.y, dir.x)) / (0.50 * t.z);
			a.x *= 1.0 - 0.80 * cast * exp(-side * side) * smoothstep(1.0, 0.35, along * rise / t.z) * smoothstep(-0.25 * t.z, 0.15 * t.z, along);
		}
	}
	return a;
}

// the field past the last drawn blade. Seen as flat as one sees it from the path, a picture on the ground runs into streaks;
// grass stands. Rows of it stand here across the look, on upright planes of the land half a metre or more apart: low growth
// with tussocks over it. A look is stopped by the nearest row that reaches higher than it passes
const float CLUMP = 1.1;               // metres of a row one tussock has to itself
// a tussock: x its middle along the row, y half its width, z its height (0: none)
vec3 gr_clump(float i, float m, float dens, float high) {
	vec2 a = hl_hash2(ivec2(int(i), int(m))), b = hl_hash2(ivec2(int(i) + 977, int(m) + 311));
	float r = mix(0.13, 0.33, a.x);
	return vec3((i + 0.5) * CLUMP + (a.y - 0.5) * (CLUMP - 2.0 * r), r, step(b.x, dens) * high * mix(1.0, 2.4, b.y * b.y));
}
// what the look meets of rows a gap apart, on planes of z (zx) or of x. climb: metres it rises over the ground for each metre
// back toward the eye, counted across the planes; g: how tall and how thick with tussocks the grass is there, how dry, and
// whether low growth stands between them (0 on bare rock); pw: a pixel, metres. rgb times a, the share of the pixel it covers
vec4 gr_rows(vec2 p, vec3 look, bool zx, float gap, float climb, vec4 g, float pw) {
	float high = g.x, dens = g.y * 0.62 * gap;
	float run = zx ? look.z : look.x, a0 = zx ? p.y : p.x, u0 = zx ? p.x : p.y, du = (zx ? look.x : look.z) / abs(run);
	float way = run > 0.0 ? -1.0 : 1.0, m0 = way > 0.0 ? ceil(a0 / gap) : floor(a0 / gap);
	float tone = 0.0, most = 0.0, fine = 1.0 - smoothstep(0.03, 0.10, pw);
	float sunx = zx ? hl_sun.x : hl_sun.z, fall = hl_sun.y / max(abs(sunx), 0.05);       // how fast a shade sinks along the row
	float cover = 0.0, tuss = 0.0; vec2 at = p;                    // how much of the pixel is met, how much of that is tussock, and where
	for (int k = 9; k >= 0; k--) {
		float m = m0 + way * float(k), t = abs(m * gap - a0), y = t * climb;
		if (y > high * 2.8) continue;
		float u = u0 - du * t;
		float many = clamp(dens * smoothstep(0.30, 0.74, hl_vnoise(vec2(u, m * gap) * 0.27 + 61.0)), 0.0, 0.74);        // they gather
		u += 31.0 * hl_hash2(ivec2(int(m), 7703)).x;                    // each row its own way along, or they stand in file
		float i = floor(u / CLUMP);
		float b = mix(0.5, hl_vnoise(vec2(u * 13.0, m + 0.5)), fine);
		float low = high * (0.20 + 0.36 * hl_vnoise(vec2(u * 1.7, m))) * (0.70 + 0.60 * b) * g.w;
		vec3 q = gr_clump(i, m, many, high);
		float e = (u - q.x) / q.y, tus = q.z * sqrt(max(1.0 - e * e, 0.0)) * (0.62 + 0.76 * b), h = max(low, tus);
		float s = clamp((h - y) / pw + 0.5, 0.0, 1.0) * (1.0 - cover);
		if (s <= 0.0 || h < 0.01) continue;
		float f = clamp(y / max(h, 0.02), 0.0, 1.0);
		float l = tus > low ? (0.30 + 1.06 * f) * (1.0 - 0.34 * e * sign(-sunx)) : 0.48 + 0.42 * f;       // its far side from the sun is the darker
		if (fall < 1.5) for (float o = 1.0; o < 2.5; o++) {
			vec3 r = gr_clump(i + o * sign(sunx), m, many, high);
			l *= 1.0 - 0.52 * smoothstep(-0.04, 0.05, r.z * 0.8 - abs(r.x - u) * fall - y) * step(0.01, r.z);
		}
		tone += s * l * (0.84 + 0.36 * hl_vnoise(vec2(u * 0.9, m + 40.0))) * mix(1.0, 0.74 + 0.52 * b, fine);
		if (s > most) { most = s; at = p - look.xz / abs(run) * t; }
		cover += s; tuss += s * step(low, tus);
		if (cover > 0.97) break;
	}
	vec3 c = gr_colour(gr_drift(at, g.z));
	vec3 met = mix(mix(c, gr_sage * 0.98, 0.22), mix(c, gr_straw, 0.42), tuss / max(cover, 1e-3));          // the tussocks are the older growth
	return vec4(met * tone, cover);
}
// rows for this look: the farther apart the lower it passes. From one spacing to the next, and where x takes over from z, the
// two are laid over one another, so that nothing changes in a line as one walks
vec4 gr_stand(vec2 p, vec3 n, vec3 look, vec4 g, float pw) {
	vec4 c = vec4(0.0);
	float z = smoothstep(-0.05, 0.05, abs(look.z) - abs(look.x)), drop = max(dot(n.xz, -look.xz) / max(n.y, 0.2) - look.y, 1e-4);
	for (int k = 0; k < 2; k++) {
		float w = k == 0 ? z : 1.0 - z;
		if (w <= 0.0) continue;
		float climb = max(drop / max(abs(k == 0 ? look.z : look.x), 1e-3), 0.003);
		float l = log2(max(0.055 / climb, 0.5)), up = ceil(l), f = up < -0.5 ? 1.0 : smoothstep(0.0, 0.30, l - up + 1.0);
		if (f > 0.0) c += w * f * gr_rows(p, look, k == 0, exp2(up), climb, g, pw);
		if (f < 1.0) c += w * (1.0 - f) * gr_rows(p, look, k == 0, exp2(up - 1.0), climb, g, pw);
	}
	return c;
}

void fragment() {
	vec2 p = v_w.xz;
	vec3 eye = CAMERA_POSITION_WORLD;
	float dist = distance(v_w, eye);
	float k = hg_core(p);
	float lip = (hg_cover(p, k, 7.0) - 0.5) * 16.0;
	if (lip < -0.42 + 0.35 * hl_vnoise(p * 1.7) || p.x < outer_win.x + 1.0 || p.y < outer_win.y + 1.0 || p.x > outer_win.x + outer_win.z - 2.0 || p.y > outer_win.y + outer_win.w - 2.0) discard;
	float path = hg_cover(p, k, 0.0), bare = hg_cover(p, k, 1.0), tall = hg_cover(p, k, 2.0), dry = hg_cover(p, k, 3.0);
	float slab = hg_cover(p, k, 9.0), crack = hg_cover(p, k, 10.0);
	float stone = hg_cover(p, k, 4.0), moss = hg_cover(p, k, 5.0), touch = hg_cover(p, k, 6.0), sky = hg_cover(p, k, 8.0);
	vec3 dxw = dFdx(v_w), dyw = dFdy(v_w);
	vec2 dx = dxw.xz, dy = dyw.xz;
	float px = max(length(dx), length(dy));
	vec3 n = hg_normal(p, clamp(px * 1.5, 0.25, 6.0));
	float slope = 1.0 - n.y;
	v_sun = 1.0;

	// how much each kind covers, before their relief decides the edges
	float brk = hl_fbm(p * 0.9, 3) - 0.5;
	float w_path = smoothstep(0.30, 0.70, path + brk * 0.35);
	float w_bare = smoothstep(0.35, 0.65, bare + brk * 0.45);
	// between the slabs lie their crumbs, and turf where those have lain long enough
	float w_stone = smoothstep(0.35, 0.75, stone + brk * 0.3 + smoothstep(0.18, 0.35, slope) * 0.8 + 0.75 * slab * smoothstep(-0.16, 0.10, brk));
	float w_moss = smoothstep(0.42, 0.66, moss + brk * 0.4) * (1.0 - w_path);
	vec4 dr = gr_drift(p, dry);
	// under the grass lies what fell of it
	float th = gr_thick(p);
	vec2 sw = gr_sward(tall, th, path, bare, slab, stone, lip);
	float w_thatch = smoothstep(0.22, 0.60, dr.x * 0.7 + 0.55 * tall + brk * 0.5 + 0.58 * sw.y);
	float far = smoothstep(6.0, 40.0, dist);
	// seen from above a picture smears down a bank: past thirty degrees it is laid on from the side instead
	vec3 lay = vec3(0.0, 1.0, 0.0);
	float side = max(abs(n.x), abs(n.z)) / max(n.y, 0.05);
	if (side > 0.42) {
		float s = smoothstep(0.46, 0.74, side + brk * 0.30);
		vec2 h = abs(n.xz); h *= h; h *= h; h += 1e-5;
		h = smoothstep(vec2(0.25), vec2(0.75), h / (h.x + h.y) + vec2(brk, -brk) * 0.5);
		lay = vec3(s * h.x, 1.0 - s, s * h.y);
		lay /= lay.x + lay.y + lay.z;
	}

	float w[6];
	w[0] = 1.0; w[1] = w_thatch; w[2] = w_path; w[3] = w_stone; w[4] = w_moss; w[5] = max(w_bare, w_path * smoothstep(0.75, 0.95, path));
	// a kind on top hides what lies under it, by its own relief
	w[0] *= (1.0 - 0.85 * w[1]) * (1.0 - w[4]);
	float soilw = max(w[2], w[5]);
	w[0] *= 1.0 - soilw; w[1] *= (1.0 - soilw) * (1.0 - 0.8 * w[4]);
	w[2] *= 1.0 - 0.55 * w[5]; w[5] *= 1.0 - 0.35 * w[2];
	w[0] *= 1.0 - 0.7 * w[3]; w[1] *= 1.0 - 0.6 * w[3];
	const float RISE[6] = { 0.012, 0.018, 0.022, 0.034, 0.034, 0.012 };       // metres of relief in each picture
	vec3 c = vec3(0.0); vec3 tn = vec3(0.0); float ao = 0.0, hsum = 0.0, wsum = 0.0;
	Lay l[6]; float best = 0.0; int top = 0;
	for (int i = 0; i < 6; i++) {
		if (w[i] > 0.02) {
			l[i] = soil(float(i), v_w + float(i) * 3.1, dxw, dyw, TILE[i], far, lay);
			w[i] = w[i] * (0.25 + 1.5 * l[i].h);
			if (w[i] > best) { best = w[i]; top = i; }
		}
	}
	for (int i = 0; i < 6; i++) {
		if (w[i] > 0.02) {
			float q = max(w[i] - best + 0.28, 0.0); q *= q;
			c += l[i].c * q; tn += l[i].d * q; ao += l[i].ao * q; hsum += l[i].h * q; wsum += q;
		}
	}
	c /= wsum; tn /= wsum; ao /= wsum; hsum /= wsum;

	// one palette: the scan keeps its own light and dark and how its colours differ, the place gives the colour they have
	// on the whole
	float veg = clamp((w[0] + w[1] + w[4]) / max(w[0] + w[1] + w[2] + w[3] + w[4] + w[5], 1e-3), 0.0, 1.0);
	vec3 field = gr_colour(dr), fallen = gr_colour(vec4(max(dr.x, 0.72 * w_thatch), dr.y * (1.0 - 0.7 * w_thatch), dr.zw));
	vec3 whole = textureLod(soil_c, vec3(0.5, 0.5, float(top)), 11.0).rgb;
	c = mix(c, fallen * pow(max(c / max(whole, vec3(0.02)), vec3(0.0)), vec3(1.12)), veg * 0.70);
	c *= 0.80 + 0.40 * hl_fbm(p * 0.035 + 5.0, 3);

	// the rock coming through: slabs seen from above, banded along the strike, turf and moss in the hollows between them
	float w_rock = smoothstep(0.62, 0.86, slab + brk * 0.9 - 0.8 * path);
	v_bare = max(soilw, w_rock);
	if (w_rock > 0.01) {
		vec4 cr = textureGrad(rock_c, vec3(p / CRAG, 2.0), dx / CRAG, dy / CRAG), cn = textureGrad(rock_n, vec3(p / CRAG, 2.0), dx / CRAG, dy / CRAG);
		vec4 bl = textureGrad(rock_c, vec3(p / 7.7 + 0.3, 0.0), dx / 7.7, dy / 7.7), bn = textureGrad(rock_n, vec3(p / 7.7 + 0.3, 0.0), dx / 7.7, dy / 7.7);
		mat2 q = mat2(vec2(0.42, 0.907), vec2(-0.907, 0.42));      // the gneiss picture's bands laid along the strike
		vec2 gu = q * p / 2.3, gx = q * dx / 2.3, gy = q * dy / 2.3;
		vec4 gn = textureGrad(rock_c, vec3(gu, 1.0), gx * SHARP, gy * SHARP), gm = textureGrad(rock_n, vec3(gu, 1.0), gx * SHARP, gy * SHARP);
		vec3 rl = vec3(cn.xy * 2.0 - 1.0, 0.0) * 1.3 + vec3(bn.xy * 2.0 - 1.0, 0.0) * 0.9;      // how its relief leans it, in the world
		rl = vec3(rl.x, 0.0, -rl.y);
		if (lay.y < 0.98) {
			// the same three from the side where the bank is steep, or they run down it in streaks
			Rk s2 = rk_tri(2.0, v_w, v_w.y, n, CRAG, dxw, dyw, dxw.y, dyw.y), s0 = rk_tri(0.0, v_w, v_w.y, n, 7.7, dxw, dyw, dxw.y, dyw.y), s1 = rk_tri(1.0, v_w, v_w.y, n, 2.3, dxw, dyw, dxw.y, dyw.y);
			float e = 1.0 - lay.y;
			cr = mix(cr, vec4(s2.c, s2.h), e); cn.a = mix(cn.a, s2.ao, e);
			bl = mix(bl, vec4(s0.c, s0.h), e); bn.a = mix(bn.a, s0.ao, e);
			gn = mix(gn, vec4(s1.c, s1.h), e); gm.xy = mix(gm.xy, vec2(0.5), e);
			rl = mix(rl, s2.n * 1.3 + s0.n * 0.9 + s1.n * 0.8, e);
		}
		float fold = 2.6 * (hl_vnoise(p * 0.12) - 0.5) + 0.7 * (hl_vnoise(p * 0.45 + 5.0) - 0.5);
		vec4 band = rk_bands(v_w, p.x * 0.86 + p.y * 0.25 + v_w.y * 0.5 + fold, px);
		float la = dot(cr.rgb, vec3(0.333)), lb = dot(bl.rgb, vec3(0.333)), lg = dot(gn.rgb, vec3(0.333));
		float mk = smoothstep(0.86, 0.58, cr.b / max(cr.g, 0.01));          // what the slab picture holds of moss and turf
		vec3 rc = band.rgb * mix(1.0, la / 0.30, 0.55) * mix(1.0, lb / 0.30, 0.55) * mix(1.0, lg / 0.28, 0.42 * (1.0 - far * 0.5));
		rc = mix(rc, gn.rgb * (dot(rc, vec3(0.333)) / max(lg, 0.02)), 0.25);
		float lm = hl_fbm(p * 0.9 + 3.0, 4);
		rc = mix(rc, rk_lichen * (0.45 + 0.9 * lb), smoothstep(0.52, 0.66, lm + 0.10 * (cr.a - 0.5)) * 0.60);
		rc = mix(rc, rk_gold * (0.45 + 0.9 * lb), smoothstep(0.66, 0.74, hl_vnoise(p * 3.7) * 0.45 + lm * 0.6) * 0.5 * (1.0 - far));
		float gro = clamp(mk * (0.35 + 0.65 * moss) + smoothstep(0.30, 0.75, crack + 0.4 * (0.5 - cr.a)) * 0.9, 0.0, 1.0) * (1.0 - 0.8 * path);
		vec3 gc = mix(gr_green, gr_sage, hl_vnoise(p * 1.3 + 8.0)) * (0.35 + 0.75 * la / 0.2) * 0.62;
		gc = mix(gc, field * 0.55, smoothstep(0.4, 0.7, hl_vnoise(p * 0.7)) * 0.6);
		// close by, the stone shows its grain and crusts of lichen, and the moss its own clumps, thick in the hollows
		float by = 1.0 - smoothstep(7.0, 15.0, dist);
		vec3 fine = vec3(0.0); float mao = 1.0;
		if (by > 0.01) {
			mat2 q2 = q * (1.0 / 0.58);
			vec4 fc = textureGrad(rock_c, vec3(q2 * p, 1.0), q2 * dx * SHARP, q2 * dy * SHARP), fn = textureGrad(rock_n, vec3(q2 * p, 1.0), q2 * dx * SHARP, q2 * dy * SHARP);
			float up = by * smoothstep(0.35, 0.8, lay.y);
			rc *= mix(1.0, clamp(dot(fc.rgb, vec3(0.333)) / 0.28, 0.45, 1.8), 0.60 * up);
			vec2 f2 = (vec2(fn.x, 1.0 - fn.y) * 2.0 - 1.0) * q;
			fine = vec3(f2.x, 0.0, f2.y) * 1.1 * up;
			vec2 cru = rk_crust(p + 17.0, 0.55 * smoothstep(0.42, 0.66, lm + 0.10 * (cr.a - 0.5)), px) * up * (1.0 - 0.8 * path);
			rc = mix(rc, mix(rk_lichen * 0.92, mix(vec3(0.50, 0.50, 0.44), rk_gold, step(0.72, hl_vnoise(p * 5.3))), step(0.55, hl_vnoise(p * 3.1 + 40.0))) * (0.55 + 1.3 * lb), cru.x * 0.70);
			rc *= 1.0 - 0.28 * cru.y;
			if (gro > 0.02) {
				Lay m = soil(4.0, v_w + 5.7, dxw, dyw, 0.92, 0.0, lay);
				float mean = dot(textureLod(soil_c, vec3(0.5, 0.5, 4.0), 11.0).rgb, vec3(0.333));
				gro = mix(gro, smoothstep(0.24, 0.62, gro + 0.70 * (m.h - 0.5)), by);
				gc *= mix(1.0, clamp(dot(m.c, vec3(0.333)) / max(mean, 0.02), 0.25, 2.4), 0.9 * by);
				fine = mix(fine, m.d * 1.3 * by, gro);
				mao = mix(1.0, m.ao, by * gro);
			}
		}
		rc = mix(rc, gc, gro);
		rc = mix(rc, c, 0.45 * path);
		c = mix(c, rc, w_rock);
		vec2 rg = vec2(gm.x, 1.0 - gm.y) * 2.0 - 1.0;
		rg = (rg * q) * 1.3 * (1.0 - gro) * (1.0 - far);
		tn = mix(tn, rl * (1.0 - 0.4 * gro) + vec3(rg.x, 0.0, rg.y) + fine, w_rock);
		ao = mix(ao, cn.a * mix(1.0, bn.a, 0.6) * (1.0 - 0.5 * crack) * mao, w_rock);
	}

	// the way to the sun along the ground, and how fast its ray climbs off it
	vec3 sl = hl_sun - n * dot(hl_sun, n);
	vec2 sd = normalize(hl_sun.xz + vec2(1e-5));
	float rise = max(dot(hl_sun, n), 0.0) / max(length(sl), 0.05);
	float close = 1.0 - smoothstep(9.0, 16.0, dist);
	if (close > 0.01 && lay.y > 0.4 && rise > 0.02) {
		float s = clod_sun(float(top), p + float(top) * 3.1, dx, dy, TILE[top], l[top].h, sd, rise, RISE[top]);
		v_sun *= mix(1.0, s, 0.85 * close * (1.0 - 0.7 * w_rock) * smoothstep(0.4, 0.8, lay.y));
	}
	float foot = 1.0;                                       // what the things standing on it take of the sky
	if (stones > 0.5 && dist < 14.0) {
		float many = pb_many(p, path, bare, stone, slab, crack);
		if (many > 0.03) {
			vec2 a = stone_shade(p, 0, many, sd, max(rise, 0.08), px);
			a = mix(a, vec2(1.0), smoothstep(9.0, 14.0, dist));
			foot *= a.y; v_sun *= a.x;
			if (dist < 7.0) {
				a = stone_shade(p, 1, many, sd, max(rise, 0.08), px);
				a = mix(a, vec2(1.0), smoothstep(4.5, 7.0, dist));
				foot *= a.y; v_sun *= a.x;
			}
			if (dist < 3.8) {
				a = stone_shade(p, 2, many, sd, max(rise, 0.08), px);
				a = mix(a, vec2(1.0), smoothstep(2.4, 3.8, dist));
				foot *= a.y; v_sun *= a.x;
			}
		}
	}

	// the ground among the tussocks: dark at each one's foot, striped by their shade; past their reach it takes the
	// field's look
	float stand = blade_reach * (0.75 + 0.5 * hl_vnoise(p * 0.23));
	float gone = mix(1.0, smoothstep(stand * 0.55, stand, dist), blades) * tall;
	if (blades > 0.5) {
		sw.y *= (1.0 - smoothstep(20.0, 60.0, dist)) * smoothstep(0.02, 0.11, sw.x);
		foot *= 1.0 - 0.50 * sw.y; v_sun *= 1.0 - 0.60 * sw.y;
	}
	if (blades > 0.5 && tall > 0.05) {
		float seen = 1.0 - smoothstep(0.10, 0.42, px);
		float cast = mix(0.55, 1.0, smoothstep(tuft_shadow * 0.75, tuft_shadow, dist));     // near, the shadow maps draw half of it
		vec2 a = vec2(1.0);
		if (seen > 0.01) a = tuft_shade(p, tall, th, sd, max(rise, 0.10), cast);
		a = mix(vec2(1.0 - 0.62 * cast * smoothstep(0.1, 0.6, tall), 1.0 - 0.42 * smoothstep(0.05, 0.6, tall)), a, seen);
		a = mix(a, vec2(1.0), gone);
		foot *= a.y; v_sun *= a.x;
	}
	float tf = gr_tufts(p);
	float tk = 1.0 - smoothstep(0.35, 1.6, px * 2.3);
	vec3 crop = field * mix(0.80, 0.30 + 1.06 * tf, tk);
	float past = blades > 0.5 ? smoothstep(stand * 0.55, stand, dist) * (1.0 - smoothstep(0.12, 0.45, path)) : 0.0;
	vec4 up = vec4(0.0);
	if (past > 0.01) {
		vec3 look = (v_w - eye) / max(dist, 1e-3);
		float pw = max(min(length(dxw), length(dyw)), 1e-3), sod = smoothstep(0.02, 0.14, tall);
		past *= (1.0 - smoothstep(0.16, 0.42, pw)) * (1.0 - smoothstep(0.16, 0.34, dot(n, -look)));
		if (past > 0.01) up = past * gr_stand(p, n, look, vec4((0.17 + 0.17 * th) * (0.55 + 0.60 * max(tall, 0.35)), (0.45 + 0.75 * th) * mix(0.75, 1.0, sod), dry, sod), pw);
		crop = mix(crop, field * 0.52, past * sod);           // the dark between them
	}
	c = mix(c, crop, clamp(gone * 1.35, 0.0, 0.92));
	c = c * (1.0 - up.a) + up.rgb;
	v_bare *= 1.0 - up.a;
	v_grass = max(clamp(gone * 1.2, 0.0, 1.0), up.a);
	c *= mix(0.62, 1.0, foot);
	ao *= foot;

	float bump = mix(1.45, 0.9, far);
	vec3 wn = normalize(n + (tn - n * dot(tn, n)) * bump);
	if (v_grass > 0.01) {
		// blades stand up: the field leans its light toward the sky, and tufts turn it
		float e = 0.22;
		vec2 gt = vec2(gr_tufts(p + vec2(e, 0.0)) - tf, gr_tufts(p + vec2(0.0, e)) - tf) / e;
		vec3 fn = normalize(vec3(-gt.x * 0.55 * tk, 1.0, -gt.y * 0.55 * tk) + (n - vec3(0.0, 1.0, 0.0)) * 0.8);
		wn = normalize(mix(wn, fn, v_grass));
	}
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	ALBEDO = c * (1.0 - 0.35 * touch);
	ROUGHNESS = 0.96;
	SPECULAR = 0.0;
	vec3 amb = hl_shade(wn, sky * (0.35 + 0.65 * ao) * (1.0 - 0.75 * touch), 0.10 * (1.0 - touch) + 0.18 * (1.0 - sky));
	IRRADIANCE = vec4(amb * hl_multi(clamp(ao * (1.0 - 0.6 * touch), 0.0, 1.0), ALBEDO) / max(clamp(ao * (1.0 - 0.6 * touch), 0.05, 1.0), 0.05) , 1.0);
	FOG = hl_haze(v_w, eye);
	if (debug_view > 0.5) { ALBEDO = vec3(0.0); EMISSION = debug_view < 1.5 ? c : (debug_view < 2.5 ? wn * 0.5 + 0.5 : vec3(path, tall, slab)); IRRADIANCE = vec4(0.0, 0.0, 0.0, 1.0); }
}

void light() {
	float nl = dot(NORMAL, LIGHT);
	float wrap = 0.06 + 0.24 * v_grass;
	float d = clamp((nl + wrap) / (1.0 + wrap), 0.0, 1.0);
	// standing grass lets the low sun through toward the eye
	float thru = v_grass * 0.55 * pow(max(dot(-VIEW, LIGHT), 0.0), 5.0);
	// dust and worn rock throw the low sun forward: a glare on the ground toward it
	float graze = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float glare = v_bare * 1.1 * pow(max(dot(-VIEW, LIGHT), 0.0), 7.0) * graze * graze * graze;
	DIFFUSE_LIGHT += (d * (1.0 + glare) + thru) * v_sun * ATTENUATION * LIGHT_COLOR / PI;
}
