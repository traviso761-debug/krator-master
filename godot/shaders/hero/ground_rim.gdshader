// The rim's ground: a grid that follows the camera, its height read from the baked maps (rings of doubling cells whose
// outer cells slide onto the next ring's posts). Turf, straw, earth, gravel and moss lie over one another by their own
// relief, and rock comes through them: the shelf at the lip and the bare backs inland. Past the shelf's edge nothing is
// drawn: the wall stands there (rock_wall).
shader_type spatial;
render_mode specular_disabled;

#include "ground_light.gdshaderinc"
#include "ground_maps.gdshaderinc"
#include "ground_sward.gdshaderinc"
#include "rock_strata.gdshaderinc"

uniform vec2 eye_xz;
instance uniform float cell = 1.0;
// 0 turf, 1 thatch, 2 path, 3 gravel, 4 moss, 5 fines: colour + relief, normal.xy + roughness + occlusion
// (soil_c and soil_n, declared in rock_strata; the rock's own maps there too)
uniform float blades = 1.0;            // 1 when grass is drawn, 0 without
uniform float blade_reach = 60.0;      // metres to where the ground stands in for the last of the blades
uniform float debug_view = 0.0;

varying vec3 v_w;
varying float v_grass;
varying float v_bare;

const float CRAG = 4.6;                 // metres a repeat of the slab picture covers

float relief(vec2 p, float k) {
	// what the finest rings raise: stones in the path, crumbs of earth
	float path = hg_cover(p, k, 0.0), stone = hg_cover(p, k, 4.0), bare = hg_cover(p, k, 1.0);
	float a = textureLod(soil_c, vec3(p * 0.47, 2.0), 1.0).a, b = textureLod(soil_c, vec3(p * 0.43 + 0.3, 3.0), 1.0).a;
	float slab = hg_cover(p, k, 9.0), r = textureLod(rock_c, vec3(p / CRAG, 2.0), 2.0).a;
	return ((a - 0.40) * 0.030 * max(path, bare * 0.8) + (b - 0.45) * 0.045 * stone * (1.0 - path * 0.6)) * (1.0 - slab) + (r - 0.5) * 0.16 * slab;
}

void vertex() {
	vec2 o = MODEL_MATRIX[3].xz;
	vec2 g = VERTEX.xz;
	vec2 d = abs(o + g * cell - eye_xz) / cell;
	float m = clamp((max(d.x, d.y) - 46.0) / 14.0, 0.0, 1.0);
	g -= fract(g * 0.5) * 2.0 * m;
	vec2 p = o + g * cell;
	float y = hg_height(p);
	if (cell < 0.2) y += relief(p, hg_core(p)) * (1.0 - smoothstep(6.0, 9.0, distance(p, eye_xz)));
	VERTEX = vec3(g.x, y, g.y);
	NORMAL = vec3(0.0, 1.0, 0.0);
	v_w = vec3(p.x, y, p.y);
}

struct Lay { vec3 c; float h; vec2 n; float ao; };
Lay soil(float id, vec2 p, vec2 dx, vec2 dy, float tile, float far) {
	// near scale and one three times as wide, traded by distance, so neither repeats in view
	Lay o;
	vec2 u = p / tile;
	vec4 c = textureGrad(soil_c, vec3(u, id), dx / tile, dy / tile);
	vec4 n = textureGrad(soil_n, vec3(u, id), dx / tile, dy / tile);
	if (far > 0.01) {
		mat2 r = mat2(vec2(0.83, 0.557), vec2(-0.557, 0.83));
		float t2 = tile * 3.37;
		vec2 u2 = r * p / t2, dx2 = r * dx / t2, dy2 = r * dy / t2;
		c = mix(c, textureGrad(soil_c, vec3(u2, id), dx2, dy2), far * 0.6);
		n = mix(n, textureGrad(soil_n, vec3(u2, id), dx2, dy2), far * 0.6);
	}
	o.c = c.rgb; o.h = c.a; o.n = n.xy * 2.0 - 1.0; o.ao = n.a;
	return o;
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
	vec2 dx = dFdx(p), dy = dFdy(p);
	float px = max(length(dx), length(dy));
	vec3 n = hg_normal(p, clamp(px * 1.5, 0.25, 6.0));
	float slope = 1.0 - n.y;

	// how much each kind covers, before their relief decides the edges
	float brk = hl_fbm(p * 0.9, 3) - 0.5;
	float w_path = smoothstep(0.30, 0.70, path + brk * 0.35);
	float w_bare = smoothstep(0.35, 0.65, bare + brk * 0.45);
	// between the slabs lie their crumbs, and turf where those have lain long enough
	float w_stone = smoothstep(0.35, 0.75, stone + brk * 0.3 + smoothstep(0.18, 0.35, slope) * 0.8 + 0.75 * slab * smoothstep(-0.16, 0.10, brk));
	float w_moss = smoothstep(0.42, 0.66, moss + brk * 0.4) * (1.0 - w_path);
	vec4 dr = gr_drift(p, dry);
	float w_thatch = smoothstep(0.30, 0.70, dr.x * 0.8 + 0.35 * tall + brk * 0.3);
	float far = smoothstep(6.0, 40.0, dist);

	float w[6];
	w[0] = 1.0; w[1] = w_thatch; w[2] = w_path; w[3] = w_stone; w[4] = w_moss; w[5] = max(w_bare, w_path * smoothstep(0.75, 0.95, path));
	// a kind on top hides what lies under it, by its own relief
	w[0] *= (1.0 - 0.85 * w[1]) * (1.0 - w[4]);
	float soilw = max(w[2], w[5]);
	w[0] *= 1.0 - soilw; w[1] *= (1.0 - soilw) * (1.0 - 0.8 * w[4]);
	w[2] *= 1.0 - 0.55 * w[5]; w[5] *= 1.0 - 0.35 * w[2];
	w[0] *= 1.0 - 0.7 * w[3]; w[1] *= 1.0 - 0.6 * w[3];
	float tile[6] = { 1.55, 2.1, 2.15, 1.7, 1.4, 1.6 };
	vec3 c = vec3(0.0); vec2 tn = vec2(0.0); float ao = 0.0, hsum = 0.0, wsum = 0.0;
	Lay l[6]; float best = 0.0;
	for (int i = 0; i < 6; i++) {
		if (w[i] > 0.02) {
			l[i] = soil(float(i), p + float(i) * 3.1, dx, dy, tile[i], far);
			w[i] = w[i] * (0.25 + 1.5 * l[i].h);
			best = max(best, w[i]);
		}
	}
	for (int i = 0; i < 6; i++) {
		if (w[i] > 0.02) {
			float q = max(w[i] - best + 0.28, 0.0); q *= q;
			c += l[i].c * q; tn += l[i].n * q; ao += l[i].ao * q; hsum += l[i].h * q; wsum += q;
		}
	}
	c /= wsum; tn /= wsum; ao /= wsum; hsum /= wsum;

	// one palette: the scan keeps its light and shade, the place gives the colour
	float veg = clamp((w[0] + w[1] + w[4]) / max(w[0] + w[1] + w[2] + w[3] + w[4] + w[5], 1e-3), 0.0, 1.0);
	vec3 field = gr_colour(dr);
	float lum = dot(c, vec3(0.2126, 0.7152, 0.0722));
	c = mix(c, field * (lum / 0.20), veg * 0.55);
	c *= 0.80 + 0.40 * hl_fbm(p * 0.035 + 5.0, 3);

	// the rock coming through: slabs seen from above, banded along the strike, turf and moss in the hollows between them
	float w_rock = smoothstep(0.62, 0.86, slab + brk * 0.9 - 0.8 * path);
	v_bare = max(soilw, w_rock);
	if (w_rock > 0.01) {
		vec4 cr = textureGrad(rock_c, vec3(p / CRAG, 2.0), dx / CRAG, dy / CRAG), cn = textureGrad(rock_n, vec3(p / CRAG, 2.0), dx / CRAG, dy / CRAG);
		vec4 bl = textureGrad(rock_c, vec3(p / 7.7 + 0.3, 0.0), dx / 7.7, dy / 7.7), bn = textureGrad(rock_n, vec3(p / 7.7 + 0.3, 0.0), dx / 7.7, dy / 7.7);
		mat2 q = mat2(vec2(0.42, 0.907), vec2(-0.907, 0.42));      // the gneiss picture's bands laid along the strike
		vec2 gu = q * p / 2.3, gx = q * dx / 2.3, gy = q * dy / 2.3;
		vec4 gn = textureGrad(rock_c, vec3(gu, 1.0), gx, gy);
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
		rc = mix(rc, gc, gro);
		rc = mix(rc, c, 0.45 * path);
		c = mix(c, rc, w_rock);
		vec2 rn = (cn.xy * 2.0 - 1.0) * 1.2 + (bn.xy * 2.0 - 1.0) * 0.9 * (1.0 - gro);
		tn = mix(tn, rn, w_rock);
		ao = mix(ao, cn.a * mix(1.0, bn.a, 0.6) * (1.0 - 0.5 * crack), w_rock);
	}

	// under standing blades the ground is dark; past their reach it takes the field's look
	float stand = blade_reach * (0.75 + 0.5 * hl_vnoise(p * 0.23));
	float gone = mix(1.0, smoothstep(stand * 0.45, stand, dist), blades) * tall;
	float under = blades * tall * (1.0 - smoothstep(stand * 0.5, stand, dist));
	float tf = gr_tufts(p);
	float tk = 1.0 - smoothstep(0.35, 1.6, px * 2.3);
	vec3 crop = field * mix(0.86, 0.34 + 1.12 * tf, tk);
	c = mix(c, crop, clamp(gone * 1.35, 0.0, 0.92));
	v_grass = clamp(gone * 1.2, 0.0, 1.0);
	c *= 1.0 - 0.50 * under;
	ao *= 1.0 - 0.45 * under;

	float bump = mix(1.15, 0.7, far);
	vec3 t = normalize(vec3(1.0, 0.0, 0.0) - n * n.x), b = cross(t, n);
	// texture v runs along +z, its normal's green points up the picture (-z)
	vec3 wn = normalize(n + (t * tn.x + b * tn.y) * bump);
	if (v_grass > 0.01) {
		// blades stand up: the field leans its light toward the sky, and tufts turn it
		float e = 0.22;
		vec2 gt = vec2(gr_tufts(p + vec2(e, 0.0)) - tf, gr_tufts(p + vec2(0.0, e)) - tf) / e;
		vec3 fn = normalize(vec3(-gt.x * 0.55 * tk, 1.0, -gt.y * 0.55 * tk) + (n - vec3(0.0, 1.0, 0.0)) * 0.8);
		wn = normalize(mix(wn, fn, v_grass));
	}
	float occ = ao * (1.0 - touch) * sky;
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
	DIFFUSE_LIGHT += (d * (1.0 + glare) + thru) * ATTENUATION * LIGHT_COLOR / PI;
}
