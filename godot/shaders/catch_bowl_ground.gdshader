// The Catch and the Bowl's regional ground shader (`krator/catch_bowl.gd` + `krator/catch_bowl_coast.gd`).
// Upgraded for zero-artifact precision and full multi-biome fidelity:
//   1. Sub-micrometre camera-relative coordinates (`v_cam_rel`) + wrapped `km_h` indices: eliminates float32 ULP stair-steps
//      at 500..1,280 km world coordinates even at 1 m walking height.
//   2. Float32 `texelFetch` C2 cubic B-spline height & analytic normal from `cb_height_tex` + ray-plane analytic screen
//      differentials (`dpx`, `dpy`, `px_fp`): eliminates 8-bit normal quantization, 7.8 m GL_LINEAR bands, and 2 km mesh
//      triangle diagonal seams.
//   3. Smooth C2 Voronoi bisector ridge profile for halite salt pans (paired with `kg_polygon` & grazing-reflection guard):
//      eliminates finite-difference boxcar rectangular step artifacts and blue-sky normal inversions at 1 m AGL.
//   4. Shared `KCOAST` (`cb_coast_tex`) shoreline contour + full ground signatures for Catch, Bowl, Mantis Monsoon/Savanna,
//      White Gills (`gills`), Montane Twins (`twins` + Five Geothermal Oases), Stalker Gate, and Stalker Range.
shader_type spatial;

#include "res://shaders/kcolour.gdshaderinc"
#include "res://shaders/lib/breakup.gdshaderinc"
#include "res://shaders/lib/hextile.gdshaderinc"
#include "res://shaders/lib/kground_kinds.gdshaderinc"
#include "res://shaders/lib/cb_relief.gdshaderinc"

uniform sampler2DArray gl_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray gl_nr : filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_layers = false;
uniform float tile_m[6];
uniform float tex_fade_m = 2600.0;
uniform float tex_strength = 1.0;

uniform sampler2D cb_norm_tex : filter_linear_mipmap, repeat_disable;
uniform sampler2D cb_climate_tex : filter_linear, repeat_disable;
uniform sampler2D cb_height_tex : filter_nearest, repeat_disable;
uniform sampler2D cb_coast_tex : filter_nearest, repeat_disable;
uniform sampler2D cb_biome_tex : filter_linear, repeat_disable;
uniform bool has_cb_maps = false;
uniform bool has_height_tex = false;
uniform bool has_coast_tex = false;
uniform bool has_biome_tex = false;
uniform vec2 cb_world_span = vec2(1282000.0, 1056000.0);
uniform vec2 cb_grid_dims = vec2(642.0, 529.0);
uniform vec2 cb_coast_dims = vec2(1283.0, 1057.0);

// Exact world `(x, z, outer_radius_m, heat_strength)` for the Five Steaming Stones oases on Twins + Lake Vapora
uniform int cb_thermal_count = 0;
uniform vec4 cb_thermal_sites[8];

uniform vec2 wind_dir = vec2(0.80, -0.60);
uniform vec3 sun_dir = vec3(0.51, 0.56, 0.65);
uniform float glint_strength = 1.0;
uniform float dune_spacing = 260.0;
uniform float dune_height = 7.0;
uniform float dune_fade_m = 9000.0;
uniform float scree_fade_m = 1300.0;
uniform float ripple_fade_m = 420.0;
uniform float ripple_m = 0.52;
uniform float ripple_h = 0.045;
uniform float swell_fade_m = 5000.0;
uniform float breakup_fade_m = 20000.0;
uniform float sand_top = 2600.0;
uniform float sand_flat = 0.055;
uniform float scree_from = 0.10;
uniform float breakup = 0.16;
uniform float province = 1.0;
uniform float detail = 1.0;
uniform bool has_rain_tex = false;
uniform sampler2D rain_tex : filter_linear, repeat_disable;
uniform vec4 rain_box = vec4(0.0, 0.0, 1282000.0, 1056000.0);

// Incommensurate Pythagorean rotations eliminate axis-aligned grid artifacts between octaves
const mat2 CB_R1 = mat2(vec2(0.80, -0.60), vec2(0.60, 0.80));
const mat2 CB_R2 = mat2(vec2(0.5547002, 0.8320503), vec2(-0.8320503, 0.5547002));
const mat2 CB_R3 = mat2(vec2(-0.28, 0.96), vec2(-0.96, -0.28));

vec3 cb_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-8 ? v * inversesqrt(l2) : fb;
}

// Detail ratio clamped around neutral so hex-tiled textures carry value & grain without bleaching
vec3 kh_tame(vec3 d) {
	float l = dot(d, vec3(0.3333));
	return clamp(mix(vec3(l), d, 0.42), vec3(0.58), vec3(1.48));
}

// Quintic C2 value + closed-form analytic gradient (x=val, yz=dval/dxz) using wrapped `km_h` from lib/breakup.gdshaderinc.
// Wrapping integer cell coordinates modulo 4096 guarantees 15+ bits of float32 precision even at 1,284 km!
vec3 km_q2_vg(vec2 xz, mat2 rot, float scale_m, float seed) {
	float inv_s = 1.0 / max(scale_m, 1e-3);
	vec2 p = (rot * xz) * inv_s;
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	vec2 du = 30.0 * f * f * (f * (f - 2.0) + 1.0);
	vec2 iw = mod(i, 4096.0);
	vec2 iw1 = mod(i + 1.0, 4096.0);
	float a = km_h(vec3(iw, seed));
	float b = km_h(vec3(iw1.x, iw.y, seed));
	float c = km_h(vec3(iw.x, iw1.y, seed));
	float d = km_h(vec3(iw1, seed));
	float k0 = b - a;
	float k1 = c - a;
	float k2 = a - b - c + d;
	float val = a + k0 * u.x + k1 * u.y + k2 * u.x * u.y;
	vec2 gp = du * vec2(k0 + k2 * u.y, k1 + k2 * u.x);
	vec2 gxz = (transpose(rot) * gp) * inv_s;
	return vec3(val, gxz.x, gxz.y);
}

float km_q2(vec2 xz, mat2 rot, float scale_m, float seed) {
	return km_q2_vg(xz, rot, scale_m, seed).x;
}

// Precision-safe world evaluation for medium/fine scales: splits `near_org + np` mod `(4096 * scale_m)` before rotating!
vec3 km_q2_world_vg(vec2 near_org, vec2 np, mat2 rot, float scale_m, float seed) {
	float inv_s = 1.0 / max(scale_m, 1e-3);
	vec2 p = mod((rot * near_org) * inv_s, 4096.0) + (rot * np) * inv_s;
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	vec2 du = 30.0 * f * f * (f * (f - 2.0) + 1.0);
	vec2 iw = mod(i, 4096.0);
	vec2 iw1 = mod(i + 1.0, 4096.0);
	float a = km_h(vec3(iw, seed));
	float b = km_h(vec3(iw1.x, iw.y, seed));
	float c = km_h(vec3(iw.x, iw1.y, seed));
	float d = km_h(vec3(iw1, seed));
	float k0 = b - a;
	float k1 = c - a;
	float k2 = a - b - c + d;
	float val = a + k0 * u.x + k1 * u.y + k2 * u.x * u.y;
	vec2 gp = du * vec2(k0 + k2 * u.y, k1 + k2 * u.x);
	vec2 gxz = (transpose(rot) * gp) * inv_s;
	return vec3(val, gxz.x, gxz.y);
}

float km_q2_world(vec2 near_org, vec2 np, mat2 rot, float scale_m, float seed) {
	return km_q2_world_vg(near_org, np, rot, scale_m, seed).x;
}

// 32-bit IEEE float C2 cubic B-spline height, analytic normal & macro convexity from `cb_height_tex` (zero 8-bit steps!)
vec4 sample_height_bspline_hnorm(vec2 wp_xz, out float h_out) {
	vec2 span = max(cb_world_span, vec2(1.0));
	vec2 dims_m1 = cb_grid_dims - 1.0;
	vec2 g = clamp(wp_xz / span, vec2(0.0), vec2(1.0)) * dims_m1;
	vec2 i = floor(g);
	vec2 f = g - i;
	vec2 f2 = f * f;
	vec2 f3 = f2 * f;

	vec4 wx = vec4(
		(1.0 - 3.0 * f.x + 3.0 * f2.x - f3.x) / 6.0,
		(4.0 - 6.0 * f2.x + 3.0 * f3.x) / 6.0,
		(1.0 + 3.0 * f.x + 3.0 * f2.x - 3.0 * f3.x) / 6.0,
		f3.x / 6.0
	);
	vec4 wz = vec4(
		(1.0 - 3.0 * f.y + 3.0 * f2.y - f3.y) / 6.0,
		(4.0 - 6.0 * f2.y + 3.0 * f3.y) / 6.0,
		(1.0 + 3.0 * f.y + 3.0 * f2.y - 3.0 * f3.y) / 6.0,
		f3.y / 6.0
	);
	vec4 dwx = vec4(
		-0.5 * (1.0 - 2.0 * f.x + f2.x),
		0.5 * (3.0 * f2.x - 4.0 * f.x),
		0.5 * (-3.0 * f2.x + 2.0 * f.x + 1.0),
		0.5 * f2.x
	);
	vec4 dwz = vec4(
		-0.5 * (1.0 - 2.0 * f.y + f2.y),
		0.5 * (3.0 * f2.y - 4.0 * f.y),
		0.5 * (-3.0 * f2.y + 2.0 * f.y + 1.0),
		0.5 * f2.y
	);
	vec4 d2wx = vec4(1.0 - f.x, 3.0 * f.x - 2.0, 1.0 - 3.0 * f.x, f.x);
	vec4 d2wz = vec4(1.0 - f.y, 3.0 * f.y - 2.0, 1.0 - 3.0 * f.y, f.y);

	ivec2 base = ivec2(i) - ivec2(1);
	ivec2 max_c = ivec2(cb_grid_dims) - ivec2(1);
	float h_val = 0.0;
	float dh_dgx = 0.0;
	float dh_dgz = 0.0;
	float d2_x = 0.0;
	float d2_z = 0.0;
	for (int dz = 0; dz < 4; dz++) {
		int zz = clamp(base.y + dz, 0, max_c.y);
		vec4 r = vec4(
			texelFetch(cb_height_tex, ivec2(clamp(base.x, 0, max_c.x), zz), 0).r,
			texelFetch(cb_height_tex, ivec2(clamp(base.x + 1, 0, max_c.x), zz), 0).r,
			texelFetch(cb_height_tex, ivec2(clamp(base.x + 2, 0, max_c.x), zz), 0).r,
			texelFetch(cb_height_tex, ivec2(clamp(base.x + 3, 0, max_c.x), zz), 0).r
		);
		float rx = dot(r, wx);
		h_val += rx * wz[dz];
		dh_dgx += dot(r, dwx) * wz[dz];
		dh_dgz += rx * dwz[dz];
		d2_x += dot(r, d2wx) * wz[dz];
		d2_z += rx * d2wz[dz];
	}
	vec2 inv_step = dims_m1 / span;
	float dhx = dh_dgx * inv_step.x;
	float dhz = dh_dgz * inv_step.y;
	vec3 nrm = cb_safe_n(vec3(-dhx, 1.0, -dhz), vec3(0.0, 1.0, 0.0));
	float lap = -(d2_x + d2_z) * 0.25;
	float conv = clamp(0.5 + lap / 180.0, 0.0, 1.0);
	h_out = h_val;
	return vec4(nrm, conv);
}

// Fallback 4-tap B-spline on `cb_norm_tex` if `cb_height_tex` is not bound
vec4 sample_cb_norm_bspline(vec2 wp_xz) {
	vec2 g = clamp(wp_xz / max(cb_world_span, vec2(1.0)), vec2(0.0), vec2(1.0)) * (cb_grid_dims - 1.0) + 0.5;
	vec2 i = floor(g);
	vec2 f = g - i;
	vec2 f2 = f * f;
	vec2 f3 = f2 * f;
	vec2 w0 = (1.0 - 3.0 * f + 3.0 * f2 - f3) * (1.0 / 6.0);
	vec2 w1 = (4.0 - 6.0 * f2 + 3.0 * f3) * (1.0 / 6.0);
	vec2 w2 = (1.0 + 3.0 * f + 3.0 * f2 - 3.0 * f3) * (1.0 / 6.0);
	vec2 w3 = f3 * (1.0 / 6.0);
	vec2 s0 = w0 + w1;
	vec2 s1 = w2 + w3;
	vec2 t0 = (i - 1.0 + w1 / max(s0, vec2(1e-5))) / cb_grid_dims;
	vec2 t1 = (i + 1.0 + w3 / max(s1, vec2(1e-5))) / cb_grid_dims;
	return mix(
		mix(textureLod(cb_norm_tex, vec2(t0.x, t0.y), 0.0), textureLod(cb_norm_tex, vec2(t1.x, t0.y), 0.0), s1.x),
		mix(textureLod(cb_norm_tex, vec2(t0.x, t1.y), 0.0), textureLod(cb_norm_tex, vec2(t1.x, t1.y), 0.0), s1.x),
		s1.y
	);
}

// Manual 4x4 texelFetch float16 C2 cubic B-spline on `cb_coast_tex` (matches `catch_bowl_water.gdshader` bit-for-bit!)
vec4 sample_coast_bspline(vec2 wp_xz) {
	vec2 g = clamp(wp_xz / max(cb_world_span, vec2(1.0)), vec2(0.0), vec2(1.0)) * (cb_coast_dims - 1.0);
	vec2 i = floor(g);
	vec2 f = g - i;
	vec2 f2 = f * f;
	vec2 f3 = f2 * f;
	vec4 wx = vec4(
		(1.0 - 3.0 * f.x + 3.0 * f2.x - f3.x) / 6.0,
		(4.0 - 6.0 * f2.x + 3.0 * f3.x) / 6.0,
		(1.0 + 3.0 * f.x + 3.0 * f2.x - 3.0 * f3.x) / 6.0,
		f3.x / 6.0
	);
	vec4 wz = vec4(
		(1.0 - 3.0 * f.y + 3.0 * f2.y - f3.y) / 6.0,
		(4.0 - 6.0 * f2.y + 3.0 * f3.y) / 6.0,
		(1.0 + 3.0 * f.y + 3.0 * f2.y - 3.0 * f3.y) / 6.0,
		f3.y / 6.0
	);
	ivec2 base = ivec2(i) - ivec2(1);
	ivec2 max_c = ivec2(cb_coast_dims) - ivec2(1);
	vec4 sum = vec4(0.0);
	for (int dz = 0; dz < 4; dz++) {
		int zz = clamp(base.y + dz, 0, max_c.y);
		vec4 row = texelFetch(cb_coast_tex, ivec2(clamp(base.x, 0, max_c.x), zz), 0) * wx.x
			+ texelFetch(cb_coast_tex, ivec2(clamp(base.x + 1, 0, max_c.x), zz), 0) * wx.y
			+ texelFetch(cb_coast_tex, ivec2(clamp(base.x + 2, 0, max_c.x), zz), 0) * wx.z
			+ texelFetch(cb_coast_tex, ivec2(clamp(base.x + 3, 0, max_c.x), zz), 0) * wx.w;
		sum += row * wz[dz];
	}
	return sum;
}

// Smooth C2 halite saucer-rim & pressure-ridge height (in metres) from continuous `kg_vor2` bisector distance `v.y`:
// zero boxcar step discontinuities -> zero rectangular finite-difference ribbons at 1 m AGL!
float salt_ridge_height(vec2 np_warped, float inv_cell, float jit, float sd) {
	vec2 cid; vec2 rel;
	vec2 v = kg_vor2(np_warped * inv_cell, jit, sd, cid, rel);
	vec3 qh = kg_hash3(vec3(cid, sd + 5.1));
	float d_m = v.y / max(inv_cell, 1e-3);   // physical distance from polygon suture in metres
	float ridge_pk = 0.13 + 0.08 * qh.y;     // pressure-ridge crest 13..21 cm inside the suture
	float u_cr = (d_m - ridge_pk) / 0.145;
	float thrust = (0.048 + 0.024 * qh.z) * exp(-u_cr * u_cr);
	float u_tr = d_m / 0.068;
	float suture = -0.026 * exp(-u_tr * u_tr);
	// Subtle secondary inner desiccation sub-polygons (~0.95 m)
	vec2 cid2; vec2 rel2;
	vec2 v2 = kg_vor2(np_warped * 1.05 + vec2(3.7, 9.1), 0.76, sd + 31.0, cid2, rel2);
	float d2_m = v2.y / 1.05;
	float sub_cr = -0.008 * exp(-(d2_m / 0.045) * (d2_m / 0.045));
	return thrust + suture + sub_cr;
}

varying vec3 v_wpos;
varying vec3 v_cam_rel;
varying vec3 v_wnorm;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wpos = wp;
	v_cam_rel = wp - CAMERA_POSITION_WORLD;
	v_wnorm = cb_safe_n((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz, vec3(0.0, 1.0, 0.0));
}

vec3 desert_hypsometric_srgb(float h) {
	vec3 c_salt  = vec3(0.84, 0.80, 0.72);
	vec3 c_floor = vec3(0.73, 0.57, 0.37);
	vec3 c_fan   = vec3(0.56, 0.43, 0.31);
	vec3 c_rock  = vec3(0.40, 0.33, 0.29);
	vec3 c_high  = vec3(0.50, 0.49, 0.51);
	vec3 c_crest = vec3(0.88, 0.90, 0.94);

	vec3 c = mix(c_salt, c_floor, smoothstep(-1080.0, -560.0, h));
	c = mix(c, c_fan, smoothstep(320.0, 980.0, h));
	c = mix(c, c_rock, smoothstep(2150.0, 3050.0, h));
	c = mix(c, c_high, smoothstep(4200.0, 5100.0, h));
	c = mix(c, c_crest, smoothstep(6400.0, 7500.0, h));
	return k_s2l(max(c, vec3(0.0)));
}

// Sinuous barchanoid / akle dune phase with precision-safe C2 quintic rotated domain warp & analytic gradient
vec3 dune_u_vg(vec2 near_org, vec2 np) {
	vec2 w = normalize(wind_dir);
	vec2 perp = vec2(-w.y, w.x);
	float sp = max(dune_spacing, 1.0);
	vec3 wx = km_q2_world_vg(near_org, np, CB_R1, 1450.0, 4.3);
	vec3 wz = km_q2_world_vg(near_org, np, CB_R2, 1450.0, 9.7);
	float w_amp = sp * 1.15;
	vec2 warp_v = vec2(wx.x - 0.5, wz.x - 0.5) * w_amp;
	vec2 dxzw_dx = vec2(1.0 + wx.y * w_amp, wz.y * w_amp);
	vec2 dxzw_dz = vec2(wx.z * w_amp, 1.0 + wz.z * w_amp);

	float aw_base = mod(dot(near_org, w), sp * 2048.0) + dot(np + warp_v, w);
	float ac_base = mod(dot(near_org, perp), 480.0 * 2048.0) + dot(np + warp_v, perp);
	vec2 grad_aw = vec2(dot(dxzw_dx, w), dot(dxzw_dz, w));
	vec2 grad_ac = vec2(dot(dxzw_dx, perp), dot(dxzw_dz, perp));

	vec3 m_mac = km_q2_world_vg(near_org, np, CB_R3, 4500.0, 11.0);
	vec2 lobe_in = vec2(ac_base / 480.0, aw_base / 350.0);
	vec3 m_lob = km_q2_vg(lobe_in, CB_R1, 1.0, 15.0);
	vec2 horn_in = vec2(ac_base / 175.0, aw_base / 150.0);
	vec3 m_hrn = km_q2_vg(horn_in, CB_R2, 1.0, 25.0);

	float u = mod(dot(near_org, w) / sp, 4096.0) + dot(np + warp_v, w) / sp
		+ (m_mac.x - 0.5) * 1.35 + (m_lob.x - 0.5) * 0.88 + (m_hrn.x - 0.5) * 0.30;
	vec2 gu = grad_aw / sp
		+ m_mac.yz * 1.35
		+ (m_lob.y * (grad_ac / 480.0) + m_lob.z * (grad_aw / 350.0)) * 0.88
		+ (m_hrn.y * (grad_ac / 175.0) + m_hrn.z * (grad_aw / 150.0)) * 0.30;
	return vec3(u, gu.x, gu.y);
}

float dune_u(vec2 xz) {
	return dune_u_vg(vec2(0.0), xz).x;
}

// Asymmetric profile over one dune: 0.72 of it is the windward rise, 0.28 the leeward slipface
float dune_prof(float u) {
	float f = fract(u);
	return f < 0.72 ? smoothstep(0.0, 1.0, f / 0.72) : 1.0 - smoothstep(0.0, 1.0, (f - 0.72) / 0.28);
}

float dune_dp_du(float u) {
	float f = fract(u);
	float ts = clamp(f / 0.72, 0.0, 1.0);
	float d_stoss = (6.0 * ts * (1.0 - ts)) / 0.72;
	float tl = clamp((f - 0.72) / 0.28, 0.0, 1.0);
	float d_lee = -(6.0 * tl * (1.0 - tl)) / 0.28;
	float w_lee = smoothstep(0.685, 0.755, f) * (1.0 - smoothstep(0.955, 1.0, f));
	return mix(d_stoss, d_lee, w_lee);
}

void fragment() {
	float dist = length(v_cam_rel);
	vec2 near_org = floor(CAMERA_POSITION_WORLD.xz / 8192.0) * 8192.0;
	vec2 np = (CAMERA_POSITION_WORLD.xz - near_org) + v_cam_rel.xz;
	vec2 wp_exact = near_org + np;
	float wp_y = CAMERA_POSITION_WORLD.y + v_cam_rel.y;

	vec3 n = cb_safe_n(v_wnorm, vec3(0.0, 1.0, 0.0));
	float macro_conv = 0.5;
	if (has_height_tex) {
		float h_bs;
		vec4 hn = sample_height_bspline_hnorm(wp_exact, h_bs);
		n = hn.xyz;
		macro_conv = hn.w;
		if (has_relief_tex) {
			// the Twins' 500 m relief (catch_bowl_relief.gd): its slope joins the raster's, its height the hypsometry's
			vec2 rg = cb_relief_grad(wp_exact);
			vec2 bg = vec2(-n.x, -n.z) / max(n.y, 0.05);
			n = cb_safe_n(vec3(-(bg.x + rg.x), 1.0, -(bg.y + rg.y)), n);
			h_bs += cb_relief_bilin(wp_exact);
		}
		wp_y = mix(wp_y, h_bs, 0.65);   // eliminates 2 km linear vertex height bands in hypsometry!
	} else if (has_cb_maps) {
		vec4 nc = sample_cb_norm_bspline(wp_exact);
		vec3 bn = nc.rgb * 2.0 - 1.0;
		if (dot(bn, bn) > 0.1) {
			n = cb_safe_n(bn, n);
		}
		macro_conv = nc.a;
	}

	// Triangle-diagonal-independent analytic screen differentials projected onto the smooth B-spline tangent plane!
	vec3 rd = v_cam_rel / max(dist, 1e-4);
	vec3 drd_dx = dFdx(rd);
	vec3 drd_dy = dFdy(rd);
	float rd_dot_n = dot(rd, n);
	float safe_den = rd_dot_n >= 0.0 ? max(rd_dot_n, 0.085) : min(rd_dot_n, -0.085);
	vec2 dpx = dist * (drd_dx.xz - rd.xz * (dot(drd_dx, n) / safe_den));
	vec2 dpy = dist * (drd_dy.xz - rd.xz * (dot(drd_dy, n) / safe_den));
	float px_fp = max(max(length(dpx), length(dpy)), dist * 0.0018);

	float d = clamp(detail, 0.0, 1.0);
	float near = (1.0 - smoothstep(0.0, dune_fade_m, dist)) * d;
	float nearS = (1.0 - smoothstep(scree_fade_m * 0.3, scree_fade_m, dist)) * d;
	float nearR = (1.0 - smoothstep(ripple_fade_m * 0.35, ripple_fade_m, dist)) * d;
	float nearW = (1.0 - smoothstep(swell_fade_m * 0.25, swell_fade_m, dist)) * d;
	float nearB = (1.0 - smoothstep(0.0, breakup_fade_m, dist)) * d;
	float slope = clamp(1.0 - n.y, 0.0, 1.0);

	// Rotated C2 contour breakup on elevation before looking up hypsometric linear color
	float h_break = (km_q2_world(near_org, np, CB_R1, 1350.0, 6.0) - 0.5) * 210.0
		+ (km_q2_world(near_org, np, CB_R2, 340.0, 14.0) - 0.5) * 55.0;
	vec3 col = desert_hypsometric_srgb(wp_y + h_break);
	col *= 1.0 - clamp(slope * 1.30, 0.0, 0.45);
	col *= 0.94 + 0.12 * macro_conv;
	float rough = 0.94;
	float spec_amt = 0.18;
	float ao = 1.0;

	// Sample float16 climate, biome-polygon & KCOAST rasters (with rain_tex fallback)
	float rain_mm = 35.0;
	float temp_c = 24.0;
	float w_prox = 0.0;
	vec2 cg = clamp(wp_exact / max(cb_world_span, vec2(1.0)), vec2(0.0), vec2(1.0));
	vec2 cuv = (cg * (cb_grid_dims - 1.0) + 0.5) / cb_grid_dims;
	if (has_cb_maps) {
		vec4 cm = texture(cb_climate_tex, cuv);
		float bio_warp = (km_q2_world(near_org, np, CB_R1, 2200.0, 61.0) - 0.5) * 165.0
			+ (km_q2_world(near_org, np, CB_R2, 620.0, 67.0) - 0.5) * 75.0;
		rain_mm = max(0.0, cm.r * 2000.0 + bio_warp);
		temp_c = cm.g * 90.0 - 40.0;
		w_prox = cm.b;
	} else if (has_rain_tex) {
		vec2 rwarp = vec2(km_q2_world(near_org, np, CB_R1, 680.0, 61.0) - 0.5, km_q2_world(near_org, np, CB_R2, 680.0, 67.0) - 0.5) * 1400.0;
		vec2 ruv = clamp((wp_exact + rwarp - rain_box.xy) / max(rain_box.zw, vec2(1.0)), vec2(0.0), vec2(1.0));
		rain_mm = texture(rain_tex, ruv).r * 4000.0;
	}

	// Biome polygon weights: x = Montane Twins, y = White Gills, z = Stalker Gate, w = Stalker Range / Outer Wall
	vec4 bio_w = has_biome_tex ? texture(cb_biome_tex, cuv) : vec4(0.0);
	float b_warp = (km_q2_world(near_org, np, CB_R2, 1600.0, 107.0) - 0.5) * 0.22;
	float twins_k = smoothstep(0.18, 0.72, bio_w.x + b_warp * 0.7);
	float gills_k = smoothstep(0.16, 0.68, bio_w.y + b_warp * 0.8);
	float sgate_k = smoothstep(0.18, 0.72, bio_w.z + b_warp * 0.7);
	float srange_k = smoothstep(0.52, 0.88, bio_w.w + b_warp * 0.5);
	float volc_high_k = clamp(max(max(twins_k, sgate_k), srange_k), 0.0, 1.0);

	// Shared KCOAST signed coastline distance `coast_c_m` (< 0 in water, > 0 inland in metres)
	float coast_c_m = (0.5 - w_prox) * 9000.0;
	float coast_rock_w = 0.0;
	float coast_marsh_w = 0.5;
	if (has_coast_tex) {
		vec4 cf = sample_coast_bspline(wp_exact);
		coast_c_m = cf.r;
		coast_rock_w = clamp(cf.b, 0.0, 1.0);
		coast_marsh_w = clamp(cf.a, 0.0, 1.0);
		if (abs(coast_c_m) < 2600.0) {
			float amp = mix(72.0, 26.0, coast_rock_w) * (1.0 + 0.45 * coast_marsh_w);
			float n1 = km_q2_world(near_org, np, CB_R1, 380.0, 83.0) - 0.5;
			float n2 = km_q2_world(near_org, np, CB_R2, 115.0, 89.0) - 0.5;
			float n3 = (km_q2(np, CB_R3, 28.0, 97.0) - 0.5) * 9.5 * (1.0 - smoothstep(1200.0, 9500.0, dist));
			float n4 = (km_q2(np, CB_R1, 7.2, 103.0) - 0.5) * 2.1 * (1.0 - smoothstep(140.0, 850.0, dist));
			coast_c_m += (n1 * 0.72 + n2 * 0.28) * 2.0 * amp + n3 + n4;
		}
	}

	float savanna_k = smoothstep(700.0, 980.0, rain_mm) * smoothstep(12.0, 20.0, temp_c) * (1.0 - smoothstep(0.26, 0.48, slope));
	float monsoon_k = smoothstep(980.0, 1320.0, rain_mm) * smoothstep(14.0, 22.0, temp_c) * (1.0 - smoothstep(0.34, 0.56, slope));

	// --- 1. CATCH & BOWL ARID PROVINCES (erg sand seas, dark reg gravel, Bowl halite playa)
	float pv = km_n(vec3((CB_R1 * wp_exact) / 9000.0, 21.0)) * 0.65 + km_n(vec3((CB_R2 * wp_exact) / 31000.0, 23.0)) * 0.35;
	float low = (1.0 - smoothstep(sand_top - 400.0, sand_top + 900.0, wp_y))
		* (1.0 - smoothstep(0.08, 0.18, slope));
	float arid_k = (1.0 - smoothstep(0.08, 0.52, savanna_k)) * (1.0 - volc_high_k * 0.92) * (1.0 - gills_k * 0.85);
	float erg = smoothstep(0.48, 0.66, pv) * low * province * arid_k;
	float reg = smoothstep(0.46, 0.28, pv) * low * province * arid_k;
	float salty = (1.0 - smoothstep(-980.0, -480.0, wp_y + h_break * 0.45)) * (1.0 - smoothstep(0.02, 0.06, slope)) * arid_k;
	col = mix(col, col * vec3(1.14, 0.96, 0.72), erg);
	col = mix(col, col * vec3(0.62, 0.60, 0.62), reg);
	rough += 0.03 * reg;

	// --- 2. KCOAST SHELving BEACHES, HALITE RIM & WET SWASH RUNUP (matched to `catch_bowl_water.gdshader`)
	float shore_band_w = mix(mix(280.0, 950.0, coast_marsh_w), 55.0, coast_rock_w);
	float coast_beach = (1.0 - smoothstep(0.0, shore_band_w, max(0.0, coast_c_m))) * step(-180.0, coast_c_m);
	float wet_swash = (1.0 - smoothstep(-2.0, mix(26.0, 6.0, coast_rock_w), coast_c_m)) * step(-120.0, coast_c_m);
	if (coast_beach > 0.004) {
		if (wp_y < -350.0 && savanna_k < 0.35) {
			// Arid Bowl Salt Lake shore: gleaming white crystalline halite evaporite pan + brine-darkened swash
			vec3 halite_col = k_s2l(vec3(0.90, 0.88, 0.84));
			col = mix(col, halite_col, coast_beach * 0.86);
			salty = max(salty, coast_beach * (1.0 - wet_swash * 0.65));
			rough = mix(rough, 0.66, coast_beach * 0.65);
			spec_amt = mix(spec_amt, 0.34, coast_beach * 0.65);
		} else if (savanna_k >= 0.35) {
			// Mantis wet monsoon delta / gallery shore: rich dark alluvial silt & shelving sandbar
			vec3 mud_col = k_s2l(vec3(0.24, 0.21, 0.16));
			col = mix(col, mud_col, coast_beach * 0.72 * (1.0 - coast_rock_w));
			rough = mix(rough, 0.68, coast_beach * 0.55);
		} else {
			// Alpine cirque tarns & Lake Vapora shore: clean cobble/shingle or pale hydrothermal silica beach
			bool is_vapora = (wp_y > 1750.0 && wp_y < 2150.0 && wp_exact.x > 880000.0);
			vec3 sh_col = k_s2l(is_vapora ? vec3(0.78, 0.76, 0.70) : vec3(0.46, 0.45, 0.44));
			col = mix(col, sh_col, coast_beach * 0.70 * (1.0 - coast_rock_w * 0.5));
		}
		if (wet_swash > 0.01) {
			col *= mix(1.0, 0.62, wet_swash * 0.75);
			rough = mix(rough, 0.36, wet_swash * 0.72);
			spec_amt = mix(spec_amt, 0.42, wet_swash * 0.65);
		}
	}

	// --- 3. MANTIS SAVANNA & SOCOTRAN MONSOON FOREST BIOME FLOOR (rich red-ochre loam, humus & sun-dappled glades)
	if (savanna_k > 0.002) {
		float p_mac = km_q2_world(near_org, np, CB_R1, 2200.0, 71.0) * 0.46
			+ km_q2_world(near_org, np, CB_R2, 680.0, 73.0) * 0.34
			+ km_q2_world(near_org, np, CB_R3, 190.0, 77.0) * 0.20;
		float patch_close = km_q2(np, CB_R1, 28.0, 79.0) * 0.60 + km_q2(np, CB_R2, 7.5, 81.0) * 0.40;
		vec3 sav_grass = k_s2l(vec3(0.43, 0.46, 0.20));
		vec3 sav_loam  = k_s2l(vec3(0.46, 0.32, 0.20));   // warm iron-rich tropical laterite/ochre soil
		vec3 sav_lush  = k_s2l(vec3(0.28, 0.39, 0.15));
		vec3 sav_col = mix(sav_loam, sav_grass, clamp((p_mac - 0.24) / 0.46, 0.0, 1.0));
		sav_col = mix(sav_col, sav_lush, clamp((p_mac - 0.50) / 0.34, 0.0, 1.0) * 0.65);

		vec3 mon_humus = k_s2l(vec3(0.16, 0.13, 0.09));   // rich dark forest leaf-litter humus
		vec3 mon_moss  = k_s2l(vec3(0.15, 0.27, 0.10));
		vec3 mon_glade = k_s2l(vec3(0.25, 0.38, 0.14));
		vec3 mon_col = mix(mon_humus, mon_moss, smoothstep(0.22, 0.64, p_mac * 0.65 + patch_close * 0.35));
		mon_col = mix(mon_col, mon_glade, smoothstep(0.55, 0.86, patch_close) * 0.52);

		vec3 bio_col = mix(sav_col, mon_col, monsoon_k);
		bio_col *= 0.90 + 0.20 * patch_close * (1.0 - smoothstep(280.0, 1800.0, dist));
		col = mix(col, bio_col, savanna_k);
		rough = mix(rough, 0.92, savanna_k);
		spec_amt = mix(spec_amt, 0.10, savanna_k);
	}

	// --- 4. MONTANE TWINS (`twins`), WHITE GILLS (`gills`), STALKER GATE & STALKER RANGE BIOME FLOORS
	if (twins_k > 0.004 || gills_k > 0.004 || sgate_k > 0.004 || srange_k > 0.004) {
		float v_mac = km_q2_world(near_org, np, CB_R1, 420.0, 113.0);
		float v_med = km_q2_world(near_org, np, CB_R2, 88.0, 119.0);
		float v_fin = km_q2(np, CB_R3, 14.0, 127.0);

		if (twins_k > 0.004) {
			// TWINS.GROUND (`biomes/twins/src/50-biome-twins-species.js`): ilmenite titanium-basalt, cinder scree,
			// glossy black obsidian coulees, orange/ochre rock lichens, lee-hollow snow & rime feathers
			vec3 c_basalt   = k_s2l(vec3(0.18, 0.17, 0.19));
			vec3 c_scree    = k_s2l(vec3(0.26, 0.24, 0.22));
			vec3 c_obsidian = k_s2l(vec3(0.08, 0.08, 0.10));
			vec3 c_lichen   = k_s2l(vec3(0.43, 0.35, 0.18));
			vec3 c_snow     = k_s2l(vec3(0.88, 0.90, 0.94));
			vec3 c_rime     = k_s2l(vec3(0.79, 0.83, 0.87));

			vec3 tw_col = mix(c_basalt, c_scree, smoothstep(0.28, 0.72, v_mac * 0.65 + (1.0 - slope) * 0.35));
			float obs_w = smoothstep(0.68, 0.84, v_mac * 0.55 + v_med * 0.45) * (1.0 - smoothstep(0.18, 0.36, slope));
			tw_col = mix(tw_col, c_obsidian, obs_w * 0.85);
			float lich_w = smoothstep(0.58, 0.80, v_fin) * (1.0 - smoothstep(4600.0, 5400.0, wp_y)) * 0.38;
			tw_col = mix(tw_col, c_lichen, lich_w * (1.0 - obs_w));

			// The range's faces (catch_bowl_relief.gd): bare black basalt on the steep, banded where the flows stack, and
			// the slope's own shade (the arid base colour's darkening does not reach `tw_col`)
			float cliff_w = smoothstep(0.30, 0.58, slope);
			float flow_band = smoothstep(0.30, 0.70, fract(wp_y / 34.0 + v_mac * 0.8));
			tw_col = mix(tw_col, c_basalt * mix(0.70, 1.12, flow_band), cliff_w * 0.85);
			tw_col *= 1.0 - clamp(slope * 0.85, 0.0, 0.34);

			// Periglacial snow: in lee hollows above ~5,000 m, as snowfields on the Twins' upper cones above ~5,600 m
			// (broken by rock where it is steep), and rime feathers on the highest crests. The range under 5,000 m is the
			// dry, wind-scoured ET col of PLAN.md 1.4: black and brown, not white.
			float cold_h = smoothstep(5000.0, 5900.0, wp_y + (v_mac - 0.5) * 380.0);
			float lee_hollow = (1.0 - macro_conv) * (1.0 - smoothstep(0.10, 0.26, slope));
			float snow_w = cold_h * smoothstep(0.38, 0.70, lee_hollow + (v_med - 0.5) * 0.45);
			snow_w = max(snow_w, smoothstep(5550.0, 6150.0, wp_y + (v_mac - 0.5) * 300.0) * (1.0 - smoothstep(0.32, 0.58, slope)));
			float rime_w = smoothstep(5200.0, 6200.0, wp_y) * (1.0 - snow_w) * 0.45;
			tw_col = mix(tw_col, c_rime, rime_w);
			tw_col = mix(tw_col, c_snow, snow_w);

			col = mix(col, tw_col, twins_k);
			rough = mix(rough, mix(0.88, 0.38, obs_w * 0.75), twins_k);
			spec_amt = mix(spec_amt, mix(0.22, 0.48, obs_w), twins_k);
		}

		if (gills_k > 0.004) {
			// WHITE GILLS (`biomes/gills/PLAN.md` §6-7): dark dacite/basalt volcanic flank cut by curvilinear ring-fissures
			// & downwind breath-meadow aprons of chalky bone-white brucite/carbonate lime dust & travertine!
			vec3 g_volc  = k_s2l(vec3(0.24, 0.22, 0.21));
			vec3 g_ash   = k_s2l(vec3(0.38, 0.36, 0.34));
			vec3 g_dew   = k_s2l(vec3(0.84, 0.84, 0.79));   // `W.dew` white carbonate/brucite mist apron
			vec3 g_trav  = k_s2l(vec3(0.74, 0.75, 0.68));   // limed turf & travertine crust

			float ring_fiss = sin((wp_exact.x * 0.0042 + wp_exact.y * 0.0031) + 1.8 * sin(wp_exact.x * 0.0011 - wp_exact.y * 0.0014));
			float near_gill = 1.0 - smoothstep(0.18, 0.68, abs(ring_fiss) + (v_med - 0.5) * 0.25);
			float throat_dark = 1.0 - smoothstep(0.0, 0.11, abs(ring_fiss));
			vec3 gl_col = mix(g_volc, g_ash, smoothstep(0.25, 0.75, v_mac));
			gl_col = mix(gl_col, g_trav, near_gill * 0.68 * (1.0 - smoothstep(0.18, 0.36, slope)));
			gl_col = mix(gl_col, g_dew, near_gill * smoothstep(0.38, 0.78, v_med * 0.6 + v_fin * 0.4) * 0.78);
			gl_col *= 1.0 - 0.42 * throat_dark;   // dark fissure throat line

			col = mix(col, gl_col, gills_k);
			rough = mix(rough, mix(0.90, 0.76, near_gill), gills_k);
		}

		if (sgate_k > 0.004 || srange_k > 0.004) {
			// STALKER GATE (`PAL.shear`) & STALKER RANGE: sheer blue-black columnar basalt horsts, grey-green weathered
			// faces, pale angular frost-shattered talus chutes, and high hypobaric rime/neve on Stalker Range (>5,400 m)
			float sg_all = clamp(max(sgate_k, srange_k), 0.0, 1.0);
			vec3 sg_basalt = k_s2l(vec3(0.19, 0.21, 0.24));
			vec3 sg_weath  = k_s2l(vec3(0.31, 0.35, 0.33));
			vec3 sg_talus  = k_s2l(vec3(0.50, 0.50, 0.49));
			vec3 sg_tundra = k_s2l(vec3(0.33, 0.38, 0.24));
			vec3 sg_rime   = k_s2l(vec3(0.84, 0.88, 0.92));

			vec3 s_col = mix(sg_talus, sg_weath, smoothstep(0.08, 0.24, slope));
			s_col = mix(s_col, sg_basalt, smoothstep(0.22, 0.44, slope));
			// Sheltered graben floor lee-pocket alpine cushion/slotgrass tint in Stalker Gate (< 2,950 m)
			float slot_life = sgate_k * (1.0 - smoothstep(2550.0, 3150.0, wp_y)) * (1.0 - smoothstep(0.08, 0.20, slope));
			s_col = mix(s_col, sg_tundra, slot_life * smoothstep(0.35, 0.75, v_mac * 0.6 + v_med * 0.4) * 0.62);
			// Hypobaric frost & neve across high Stalker Range horsts
			float hi_frost = smoothstep(4900.0, 6600.0, wp_y + (v_mac - 0.5) * 400.0);
			s_col = mix(s_col, sg_rime, hi_frost * (1.0 - smoothstep(0.26, 0.48, slope)) * 0.85);

			col = mix(col, s_col, sg_all);
			rough = mix(rough, 0.88, sg_all);
		}
	}

	// --- 5. FIVE STEAMING STONES GEOTHERMAL OASES (Twins Route B) & LAKE VAPORA HYDROTHERMAL APRONS
	for (int ti = 0; ti < cb_thermal_count; ti++) {
		vec4 ts = cb_thermal_sites[ti];
		float rad = max(ts.z, 50.0);
		vec2 d_th = wp_exact - ts.xy;
		float r2 = dot(d_th, d_th);
		if (r2 < rad * rad * 2.25) {
			float dr = sqrt(r2) / rad;
			float th_n = km_q2(np, CB_R1, 42.0, 137.0 + float(ti) * 7.0) * 0.65
				+ km_q2(np, CB_R2, 11.0, 149.0 + float(ti) * 5.0) * 0.35;
			float dr_w = dr + (th_n - 0.5) * 0.34;
			float core_sinter = (1.0 - smoothstep(0.08, 0.38, dr_w)) * ts.w;
			float mat_ring = smoothstep(0.14, 0.30, dr_w) * (1.0 - smoothstep(0.36, 0.58, dr_w)) * ts.w;
			float turf_ring = smoothstep(0.26, 0.46, dr_w) * (1.0 - smoothstep(0.68, 1.08, dr_w)) * ts.w;

			vec3 c_sinter = k_s2l(vec3(0.86, 0.83, 0.76));
			vec3 c_mat    = k_s2l(vec3(0.78, 0.45, 0.16));   // orange/ochre thermophilic cyanobacteria
			vec3 c_sulph  = k_s2l(vec3(0.84, 0.74, 0.22));
			vec3 c_turf   = k_s2l(vec3(0.28, 0.46, 0.18));   // snow-free emerald bobby-sock sedge & steam-moss

			col = mix(col, c_turf * (0.86 + 0.28 * th_n), clamp(turf_ring, 0.0, 1.0));
			col = mix(col, mix(c_mat, c_sulph, smoothstep(0.62, 0.88, th_n)), clamp(mat_ring * 0.88, 0.0, 1.0));
			col = mix(col, c_sinter, clamp(core_sinter * 0.92, 0.0, 1.0));
			rough = mix(rough, 0.58, clamp(core_sinter + mat_ring * 0.5, 0.0, 0.85));
		}
	}

	float sand_mask = 0.0;
	if (nearB > 0.001) {
		float m1 = km_q2_world(near_org, np, CB_R1, 460.0, 3.0) - 0.5;
		float m2 = km_q2_world(near_org, np, CB_R2, 92.0, 5.0) - 0.5;
		col *= 1.0 + breakup * (m1 * 1.15 * nearB + m2 * 0.60 * nearS);

		// --- DUNES: sinuous barchanoid ridges with variable summit/saddle height along the crest
		float sand = (1.0 - smoothstep(sand_top - 500.0, sand_top, wp_y))
			* (1.0 - smoothstep(sand_flat * 0.6, sand_flat, slope))
			* smoothstep(0.40, 0.62, pv)
			* smoothstep(0.24, 0.60, km_q2_world(near_org, np, CB_R3, 5200.0, 2.0))
			* (1.0 - salty * 0.85)
			* (1.0 - coast_beach * 0.80)
			* arid_k;
		sand_mask = sand;
		if (sand > 0.001) {
			vec2 w = normalize(wind_dir);
			vec2 perp = vec2(-w.y, w.x);
			vec3 uvg = dune_u_vg(near_org, np);
			float u0 = uvg.x;
			vec2 grad_u = uvg.yz;
			float u_frac = fract(u0);
			float hc = dune_prof(u0);
			float crest_mod = 0.34 + 0.82 * smoothstep(0.18, 0.84,
				km_q2_world(near_org, np, CB_R1, 350.0, 27.0) * 0.62
				+ km_q2_world(near_org, np, CB_R2, 890.0, 33.0) * 0.38);

			float slip = smoothstep(0.70, 0.75, u_frac) * (1.0 - smoothstep(0.94, 0.995, u_frac));
			float db = (u_frac - 0.72) / 0.042;
			float brink = exp(-db * db);
			float dp = dune_dp_du(u0) * dune_height * crest_mod;

			vec2 view_xz = length(v_cam_rel.xz) > 1e-3 ? normalize(v_cam_rel.xz) : w;
			vec2 grad_dir = length(grad_u) > 1e-5 ? normalize(grad_u) : w;
			float graze_flat = 1.0 - smoothstep(0.04, 0.22, abs(v_cam_rel.y) / max(dist, 1.0));
			float parallel_crest = clamp(1.0 - abs(dot(view_xz, grad_dir)), 0.0, 1.0);
			float flat_guard = 1.0 - 0.48 * graze_flat * (parallel_crest * parallel_crest);

			vec2 slopev = -(grad_u * dp) * sand * near * flat_guard;
			n = cb_safe_n(n + vec3(slopev.x, 0.0, slopev.y), n);

			// --- WIND RIPPLES on windward stoss (sub-micrometre `np`)
			float nearR_stoss = nearR * (1.0 - slip * 0.92);
			if (nearR_stoss > 0.002) {
				float phase0 = mod(dot(near_org, w) / max(ripple_m, 0.05), 1.0);
				float ru = phase0 + dot(np, w) / max(ripple_m, 0.05);
				ru += (km_q2(np, CB_R1, 3.6, 31.0) - 0.5) * 1.45;
				float rf = fract(ru);
				float rprof = rf < 0.68 ? smoothstep(0.0, 1.0, rf / 0.68) : 1.0 - smoothstep(0.0, 1.0, (rf - 0.68) / 0.32);
				float r_dp = (rf < 0.68 ? (6.0 * (rf / 0.68) * (1.0 - rf / 0.68)) / 0.68 : -(6.0 * ((rf - 0.68) / 0.32) * (1.0 - (rf - 0.68) / 0.32)) / 0.32);
				float rg = (r_dp * ripple_h / max(ripple_m, 0.05)) * (1.0 - smoothstep(0.10, 0.28, px_fp));
				n = cb_safe_n(n + vec3(-w.x * rg, 0.0, -w.y * rg) * sand * nearR_stoss, n);
				col *= 1.0 + sand * nearR_stoss * 0.06 * (rprof - 0.5) * 2.0;
			}

			// --- GRAINFLOW / AVALANCHE TONGUES on the leeward slipface
			float slip_near = slip * sand * (1.0 - smoothstep(250.0, 1400.0, dist)) * d;
			if (slip_near > 0.005) {
				float av = km_q2(vec2(dot(np, perp) / 4.2, dot(np, w) / 26.0), CB_R1, 1.0, 41.0) - 0.5;
				col *= 1.0 + slip_near * av * 0.12;
			}

			float amp_k = sand * near * crest_mod;
			col *= 1.0 + amp_k * (0.11 * (hc - 0.5) * 2.0 - 0.07 * slip + 0.025 * brink);
			col = mix(col, col * vec3(1.04, 0.94, 0.82), slip * amp_k * 0.75);
			ao *= 1.0 - 0.14 * (1.0 - hc) * amp_k;
			float dune_rough = mix(0.79, 0.96, slip);
			rough = mix(rough, dune_rough, sand * near * 0.85);
			spec_amt = mix(spec_amt, mix(0.28, 0.13, slip), sand * near);
		}

		// --- SMOOTH C2 POLYGONAL SALT-PAN THRUST RIDGES (zero rectangular finite-difference boxcar seams at 1 m AGL!)
		float salt_near = salty * (1.0 - smoothstep(140.0, 520.0, dist)) * d;
		if (salt_near > 0.004) {
			// Warp `np` exclusively with rotated C2 quintic noise (zero C1 square lattice kinks!)
			vec2 pw_mac = vec2(km_q2(np, CB_R1, 2.85, 19.0) - 0.5, km_q2(np, CB_R2, 2.85, 23.0) - 0.5) * 1.18;
			vec2 pw_fin = vec2(km_q2(np, CB_R3, 0.82, 29.0) - 0.5, km_q2(np, CB_R1, 0.82, 31.0) - 0.5) * 0.24;
			vec2 np_salt = np + pw_mac + pw_fin;

			// Call `kg_polygon` with warp=0 (since `np_salt` already carries smooth rotated C2 warp!) & soft physical width
			vec3 q_id;
			vec4 poly_k = vec4(1.0 / 3.6, 0.042, 0.0, 0.82);
			vec3 poly = kg_polygon(np_salt, poly_k, 0.088, max(px_fp, 0.055), 19.0, q_id);

			// Differentiate smooth C∞ Gaussian saucer-ridge height (2 cm stencil -> silky curved 3D ridges, zero step plates!)
			float ridge_fade = 1.0 - smoothstep(0.08, 0.34, px_fp);
			if (ridge_fade > 0.005) {
				float eps_s = 0.022;
				float dh_x = (salt_ridge_height(np_salt + vec2(eps_s, 0.0), poly_k.x, poly_k.w, 19.0)
					- salt_ridge_height(np_salt - vec2(eps_s, 0.0), poly_k.x, poly_k.w, 19.0)) / (2.0 * eps_s);
				float dh_z = (salt_ridge_height(np_salt + vec2(0.0, eps_s), poly_k.x, poly_k.w, 19.0)
					- salt_ridge_height(np_salt - vec2(0.0, eps_s), poly_k.x, poly_k.w, 19.0)) / (2.0 * eps_s);
				vec2 g_clamp = clamp(vec2(dh_x, dh_z), vec2(-0.34), vec2(0.34)) * (0.62 * salt_near * ridge_fade);
				n = cb_safe_n(n + vec3(-g_clamp.x, 0.0, -g_clamp.y), n);
			}

			col *= 1.0 + salt_near * ((q_id.x - 0.5) * 0.08 + poly.y * 0.09 - poly.x * 0.22);
			col = mix(col, col * vec3(0.80, 0.69, 0.54), poly.x * salt_near * 0.72);
			ao *= 1.0 - 0.20 * poly.x * salt_near;
			rough = mix(rough, 0.76 + 0.16 * poly.x, salt_near * 0.80);
			spec_amt = mix(spec_amt, 0.24, salt_near * (1.0 - poly.x * 0.5));
		}

		// --- THE SWELL: rolling pediment, volcanic bench & sabkha micro-undulation (precision-safe `km_q2_world_vg`!)
		float stony = (1.0 - smoothstep(0.30, 0.55, pv)) * 0.55 + smoothstep(0.06, 0.16, slope) * 0.80
			+ smoothstep(sand_top, sand_top + 900.0, wp_y) * 0.70;
		float swell = clamp(stony, 0.0, 1.0) * nearW * (1.0 - salty * 0.65) * (1.0 - savanna_k * 0.5);
		if (swell > 0.001) {
			vec3 sw1 = km_q2_world_vg(near_org, np, CB_R1, 185.0, 17.0);
			vec3 sw2 = km_q2_world_vg(near_org, np, CB_R2, 62.0, 29.0);
			vec2 sw_grad = sw1.yz * 10.5 + sw2.yz * 2.2;
			n = cb_safe_n(n + vec3(-sw_grad.x, 0.0, -sw_grad.y) * swell, n);
			col *= 1.0 + 0.05 * swell * ((sw1.x - 0.5) * 1.4 + (sw2.x - 0.5) * 0.8);
		}

		// --- SCREE on the scarps using precision-safe rotated C2 analytic gradients
		float scree = smoothstep(scree_from, scree_from * 2.6, slope) * nearS;
		if (scree > 0.001) {
			vec3 sc1 = km_q2_world_vg(near_org, np, CB_R2, 32.0, 13.0);
			vec3 sc2 = km_q2_world_vg(near_org, np, CB_R3, 11.0, 37.0);
			vec2 sc_grad = sc1.yz * 7.8 + sc2.yz * 2.1;
			n = cb_safe_n(n + vec3(-sc_grad.x, 0.0, -sc_grad.y) * scree, n);
			col *= 1.0 - 0.12 * scree;
			ao *= 1.0 - 0.15 * scree;
			rough = min(1.0, rough + 0.04 * scree);
		}
	}

	// --- THE GRAIN (sampled on sub-micrometre `np` with triangle-independent `dpx`, `dpy`)
	if (has_layers) {
		float tnear = 1.0 - smoothstep(tex_fade_m * 0.45, tex_fade_m, dist);
		if (tnear > 0.002) {
			float highy = smoothstep(sand_top, sand_top + 1200.0, wp_y) * (1.0 - smoothstep(0.10, 0.22, slope));
			float base_fl = 0.0;
			float best = max(erg, 0.08);
			if (reg > best) { best = reg; base_fl = 3.0; }
			if (salty > best) { best = salty; base_fl = 1.0; }
			if (highy > best) { best = highy; base_fl = 2.0; }
			if (savanna_k > best) { best = savanna_k; base_fl = 2.0; }
			if (volc_high_k > best) { best = volc_high_k; base_fl = 5.0; }
			float rock_fl = slope > scree_from * 2.2 ? 4.0 : 5.0;
			float rockw = smoothstep(scree_from * 0.8, scree_from * 2.4, slope);

			int bi = int(base_fl);
			int ri = int(rock_fl);
			vec3 ab; vec4 nb;
			kh_sample(gl_albedo, gl_nr, base_fl, np / tile_m[bi], dpx / tile_m[bi], dpy / tile_m[bi], ab, nb);
			vec3 ar; vec4 nr2;
			kh_sample(gl_albedo, gl_nr, rock_fl, np / tile_m[ri], dpx / tile_m[ri], dpy / tile_m[ri], ar, nr2);
			// THE MEAN IS THE TEXTURE'S TOP MIP (lod 9), never an external table
			vec3 mb = k_tex(max(textureLod(gl_albedo, vec3(0.5, 0.5, base_fl), 9.0).rgb, vec3(0.0)));
			vec3 mr = k_tex(max(textureLod(gl_albedo, vec3(0.5, 0.5, rock_fl), 9.0).rgb, vec3(0.0)));
			vec3 ab_d = kh_tame(k_tex(max(ab, vec3(0.0))) / max(mb, vec3(0.02)));
			vec3 ar_d = kh_tame(k_tex(max(ar, vec3(0.0))) / max(mr, vec3(0.02)));
			vec3 grain = mix(ab_d, ar_d, rockw);
			vec4 gnr = mix(nb, nr2, rockw);

			vec3 tinted = col * mix(vec3(1.0), grain, 0.82);
			col = mix(col, tinted, tnear * tex_strength);
			vec2 tn = clamp(gnr.rg * 2.0 - 1.0, vec2(-1.0), vec2(1.0)) * tnear * tex_strength;
			n = cb_safe_n(n + vec3(tn.x, 0.0, tn.y) * (0.52 * (1.0 - salty * 0.45)), n);
			rough = clamp(mix(rough, 0.78 + 0.18 * gnr.b, tnear * 0.65 * tex_strength), 0.68, 1.0);
		}
	}

	// --- MINERAL QUARTZ & HALITE MICRO-GLINTS (dry ground only, faded near boots & clamped against HDR bloom fireflies!)
	float glint_carrier = clamp(max(max(sand_mask, erg * 0.7), salty * 1.15), 0.0, 1.0)
		* smoothstep(3.5, 11.0, dist) * glint_strength * d * arid_k;
	if (glint_carrier > 0.01 && px_fp < 1.1) {
		vec3 sdir = cb_safe_n(sun_dir, vec3(0.0, 1.0, 0.0));
		float sun_up = smoothstep(0.02, 0.20, sdir.y);
		vec3 p_loc = vec3(np.x, wp_y, np.y);
		vec3 cam_loc = p_loc - v_cam_rel;
		float g_fine = kg_glint(p_loc, cam_loc, sdir, 0.22, 0.52, 36.0, 0.40, px_fp, 17.0);
		float g_coarse = kg_glint(p_loc, cam_loc, sdir, 0.68, 0.44, 24.0, 0.26, px_fp, 53.0);
		float glint = clamp((g_fine * 0.70 + g_coarse * 0.50) * glint_carrier * sun_up, 0.0, 0.95);
		vec3 glint_tint = mix(vec3(0.95, 0.78, 0.48), vec3(0.95, 0.92, 0.86), clamp(salty, 0.0, 1.0));
		col += glint_tint * min(glint * 0.20, 0.12);
		spec_amt = clamp(spec_amt + glint * 0.28, 0.0, 0.55);
	}

	// Grazing-normal horizon-reflection guard: prevents bump normals on horizontal terrain at 1 m AGL from tilting
	// away from the camera (`dot(n, -rd) <= 0`), which would trigger Schlick F=1.0 blue-sky reflection bands!
	vec3 V_world = -rd;
	float ndv = dot(n, V_world);
	if (ndv < 0.14) {
		n = cb_safe_n(mix(vec3(0.0, 1.0, 0.0), n, clamp((ndv + 0.05) / 0.19, 0.15, 1.0)), vec3(0.0, 1.0, 0.0));
		ndv = dot(n, V_world);
	}
	spec_amt *= smoothstep(0.03, 0.20, ndv);

	col = clamp(col, vec3(0.0), vec3(2.8));
	ALBEDO = k_albedo(col);
	NORMAL = cb_safe_n((VIEW_MATRIX * vec4(n, 0.0)).xyz, vec3(0.0, 0.0, 1.0));
	ROUGHNESS = clamp(rough, 0.28, 1.0);
	SPECULAR = clamp(spec_amt, 0.0, 0.55);
	AO = clamp(ao, 0.35, 1.0);
	AO_LIGHT_AFFECT = 0.35;
}
