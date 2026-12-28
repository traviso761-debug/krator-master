// A river's ribbon from core/export's water section (krator/water_import.gd builds the mesh from KWater.ribbon: the same
// vertices as core/water's WATER.ribbon), drawn as WATER.drawFlow draws it (core/water/51-core-water-kinds.js): the
// surface falls with the line (the mesh carries it), the normals advected along the current (lib/water_kinds' wk_flow_n),
// white water on the rapids and along the banks, paler toward the banks, fading under them. CUSTOM0 = (vx, vz, slope, bank).
// 2026-10-27 (the core pass), all off by default: use_keep (CUSTOM1.x: drawFlow's keep, a per-vertex weight the port samples from the
// host's own function: the ribbon fades out where other water lies); cf_n discs (x, z, r, feather) fading the ribbon out inside each
// confluence it belongs to (WATER.fadeRibbons; twin KWater.confluence_ribbon_fade); the breakup with the current (lib/water_breakup).
// 2026-12-14 (the owner: Waterways-style rivers, a stronger Ālph): use_bake reads CUSTOM1 = (keep, foam, speed, 0) baked by
// es_ground _ribbon (bars and rocks over the channel floor, fast water); flow_k scales the current (the dam's breach water,
// xa_dam), foam_k adds white water over the whole surface by its slope and speed.
// 2026-12-24 (the owner: "linear artifact"): use_thin (UV.x: the ribbon's width there, metres). Miles off, a river narrower than a pixel is caught
// by one pixel and missed by the next, a row of blue dots over the plain: it goes as it comes down to a pixel's width.
shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_opaque;

#include "res://shaders/kcolour.gdshaderinc"
#include "res://shaders/lib/water_kinds.gdshaderinc"
#include "res://shaders/lib/water_rain.gdshaderinc"
#include "res://shaders/lib/water_breakup.gdshaderinc"
// THE SIERRA PASS (2026-12-21; after Sierra Water by Rehan, MIT: godot/THIRD_PARTY_NOTICES.md): ssr_k the banks mirrored, glint_k
// the sun's glitter (lib/water_sierra; the lake waves are water_still's alone). Both 0 here: KWaterBake.sierra_material
#include "res://shaders/lib/water_sierra.gdshaderinc"

uniform vec3 shallow = vec3(0.16, 0.32, 0.26);   // linear
uniform vec3 deep = vec3(0.012, 0.05, 0.058);
uniform float roughness = 0.12;
uniform float metal = 0.1;
uniform float margin = 1.5;
uniform bool transparent = true;
uniform bool use_keep = false;
uniform bool use_flow_origin = false;
uniform vec2 flow_origin = vec2(0.0);
uniform int cf_n = 0;
uniform vec4 cf_disc[4];
uniform bool use_bake = false;
uniform bool use_thin = false;
uniform float flow_k = 1.0;
// THE VARIED RIPPLE (2026-12-16, the owner: the dam's water "repetitive at a certain distance"): the ripple is a few cosines, so
// on a straight sheet its glints stood in an even lattice. vary_k (KWaterBake.vary_material) bends the field through a still
// warp (48 m and 15 m) and lets its strength come and go in patches (80 m); 0: as it was
uniform float vary_k = 0.0;
vec2 wv_warp(vec2 p) {
	return (vec2(wk_noise(p * 0.021 + vec2(1.7, 0.0)), wk_noise(p * 0.021 + vec2(8.3, 4.4))) - 0.5) * 10.0
		+ (vec2(wk_noise(p * 0.067 + vec2(5.1, 0.0)), wk_noise(p * 0.067 + vec2(2.2, 9.9))) - 0.5) * 3.0;
}
float wv_env(vec2 p) { return 0.35 + 1.3 * wk_noise(p * 0.012 + vec2(3.3, 7.7)); }
uniform float foam_k = 0.0;
// metres from the eye by which the white water is gone (0: never): a 6 m river seen from kilometres up is under a pixel wide and
// its foam read as a dotted white line over the land (openworld/se-basins/PLAN.md issue 9)
uniform float foam_far = 0.0;
// use_flow_tex (2026-12-14, after Waterways' flow and foam maps): krator/water_bake.gd flow_texture, the ribbon's own texture in
// UV2 (u across, v down its rows): rg the current (+-flow_tex_vmax m/s, turned round what breaks the surface and quickened
// through a blocked row), b the white water (pillows round rocks, wakes behind them), a the obstacles' near field (rougher water)
uniform bool use_flow_tex = false;
uniform sampler2D flow_tex : filter_linear_mipmap, repeat_disable;
uniform float flow_tex_vmax = 8.0;

// clear_look (2026-12-15, the owner: "explore using the shaders from the zip", after QZVFX water3d, CC0): the bed seen
// through the water as the light that left it (EMISSION, not lit a second time as ALBEDO and blended over itself: that read
// as a milky film), dimmed by the water it crosses (Beer-Lambert over the view ray, `clarity` m), the water's own colour
// scattered back where it is thick, and caustics (shaders/tex/water_caustics.png, QZVFX's) on the bed in the shallows.
// Set by KWaterBake.clear_material
uniform bool clear_look = false;
uniform float clarity = 3.0;
uniform vec3 clear_sigma = vec3(1.6, 0.8, 0.7);   // a clarity's absorption by channel (red goes first)
uniform float glow = 0.35;
uniform sampler2D caustic_tex : filter_linear_mipmap, repeat_enable;
uniform float caustic_k = 0.6;
uniform float caustic_scale = 0.35;
uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear_mipmap;
// THE FOAM'S LACE (2026-12-22; after Sierra Water's froth field, MIT: godot/THIRD_PARTY_NOTICES.md): lace_tex
// (tools/bake_foam_lace.py; r patches, g threads, b flecks) read along the current's two phases, and the white water's edge
// keyed by it, so the foam draws as threads and patches, not blotches. 0: the value noise as before (KWaterBake.sierra_material).
// lace_scale is tiles a metre: 1/8, so a tile divides both the 64 m rebase and v_p's 512 m camera tile (no seam at either)
uniform float lace_k = 0.0;
uniform sampler2D lace_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float lace_scale = 0.125;

varying vec4 v_f;
varying vec2 v_w;
varying vec2 v_p;   // Camera-anchored high-precision local world XZ (eliminates float32 ULP quantization at >150 km!)
varying float v_k;
varying vec2 v_b;   // baked foam, speed (use_bake)
varying vec2 v_uv2;

void vertex() {
	v_f = CUSTOM0;
	v_k = use_keep ? CUSTOM1.x : 1.0;
	v_b = use_bake ? CUSTOM1.yz : vec2(0.0, length(CUSTOM0.xy));
	v_uv2 = UV2;
	vec2 w_abs = use_flow_origin ? (VERTEX.xz + flow_origin) : (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	v_w = w_abs;
	vec2 cam_tile = floor(INV_VIEW_MATRIX[3].xz / 512.0) * 512.0;
	v_p = w_abs - cam_tile;
	NORMAL = vec3(0.0, 1.0, 0.0);
}

void fragment() {
	vec2 v = v_f.xy * flow_k;
	vec2 vb = v_b;
	float turb = 0.0;
	if (use_flow_tex) {
		vec4 ft = texture(flow_tex, v_uv2);
		v = (ft.rg * 2.0 - 1.0) * flow_tex_vmax * flow_k;
		vb = vec2(ft.b, length(v));
		turb = ft.a;
	}
	float k = v_k;
	for (int i = 0; i < cf_n; i++) {
		k *= smoothstep(cf_disc[i].z - cf_disc[i].w, cf_disc[i].z, length(v_w - cf_disc[i].xy));
	}
	if (use_thin) {
		vec2 across = vec2(-v_f.y, v_f.x) / max(length(v_f.xy), 1.0e-4);
		k *= smoothstep(0.5, 1.5, UV.x / max(length(vec2(dot(dFdx(v_p), across), dot(dFdy(v_p), across))), 1.0e-4));
	}
	if (!transparent && k < 0.5) {
		discard;
	}

	// Derivative-filtered multi-octave advected current normal + Toksvig roughness variance
	vec4 n4 = wk_flow_n_aa(vary_k > 0.0 ? v_p + wv_warp(v_p) * vary_k : v_p, v, v_f.z + 0.12 * turb);
	vec3 n = n4.xyz;
	if (vary_k > 0.0) {
		n = normalize(vec3(n.x * mix(1.0, wv_env(v_p), vary_k), n.y, n.z * mix(1.0, wv_env(v_p), vary_k)));
	}
	if (bk_on) {
		n = wb_breakup_f(n, v_p, v);
	}
	n = wk_rain_n(n, v_p);   // rain rings (lib/water_rain): the normal as it came when dry
	vec3 vn = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	if (!FRONT_FACING) {
		vn = -vn;
		NORMAL = vn;
		float ndv_u = clamp(dot(vn, VIEW), 0.0, 1.0);
		float snell = smoothstep(0.56, 0.74, ndv_u);
		vec3 sky_thr = textureLod(screen_tex, clamp(SCREEN_UV + vn.xz * 0.025, vec2(0.002), vec2(0.998)), 0.4).rgb;
		vec3 tir_col = mix(deep * 1.4, shallow * 1.6 + vec3(0.04, 0.14, 0.18), 0.55);
		ALBEDO = k_albedo(mix(tir_col, sky_thr * vec3(0.72, 0.92, 0.98), snell * 0.85));
		ALPHA = clamp(mix(0.94, 0.52, snell) * smoothstep(-margin, 0.25, v_f.w) * k, 0.0, 1.0);
		ROUGHNESS = 0.08;
		METALLIC = 0.05;
		SPECULAR = 0.9;
	} else {
	NORMAL = vn;

	// Advected organic foam on rapids and bank eddies
	float p0 = fract(atm_wave_t * wk_flow_t.x);
	float w0 = 1.0 - abs(2.0 * p0 - 1.0);
	float nz = mix(wk_noise((v_p - v * fract(p0 + 0.5) * wk_flow_t.y) * 0.55 + 7.3), wk_noise((v_p - v * p0 * wk_flow_t.y) * 0.55), w0);
	float fo = wk_flow_foam(v_f.z, v_f.w);
	// baked white water (shallows, rocks, fast reaches) and the breach's boost, broken up by the advected noise
	float fb = clamp(vb.x + foam_k * (0.35 + 2.2 * v_f.z + 0.08 * vb.y * flow_k), 0.0, 1.0);
	fo = max(fo, fb);
	float fk = fo * smoothstep(0.42 - 0.22 * fb, 0.82 - 0.2 * fb, nz + 0.15 * fo);
	if (lace_k > 0.0) {
		// the same two phases as the noise above: each tap carried down the current for its half-cycle, cross-faded
		vec2 lq = v_p * lace_scale;
		vec2 ls = v * wk_flow_t.y * lace_scale;
		vec3 la = texture(lace_tex, lq - ls * fract(p0 + 0.5) + vec2(0.441, 0.768)).rgb;
		vec3 lb = texture(lace_tex, lq - ls * p0).rgb;
		vec3 lc = mix(la, lb, w0);
		// the lace as a cover (Swash's foam bake, MIT: the texture equalised, so a threshold is an area): foam lies where G,
		// the lace's threads with a little of its patches, is under the cover, the cover the amount, capped at 0.92 so even a
		// rock's pillow keeps its holes. The edge is soft (0.16 either side of the threshold) and the foam's opacity grows
		// with the amount, so the cover's mean, fo x (0.2 + 0.75 fo), sits a little over the old fo x noise to pay for the
		// greyer foam below. Runs 1-3 took Swash's thickness T = mean - spread G on fo: a bank's foam fell to flecks and a
		// rock's pillow went a hard white blot; run 4's cover with two-flux opacity, 1.2 T / (1 + T), left the soft streaks
		// of the rapids and the river's bank all but bare
		float cov = min(fo, 0.92);
		float G = clamp(0.85 * (1.0 - lc.g) + 0.15 * (1.0 - lc.r) + 0.06 * (lc.b - 0.5), 0.0, 1.0);
		float fk_l = min(smoothstep(G - 0.16, G + 0.16, cov) * (0.2 + 0.75 * fo), 0.92);
		fk = mix(fk, fk_l, lace_k);
	}
	// the foam's own colour: Swash's fine foam (0.66, about 1.5x lit dry sand: "no deep snow") with the lace, else as it was
	vec3 foam_c = mix(vec3(0.86, 0.90, 0.92), vec3(0.66, 0.655, 0.645), lace_k);
	if (foam_far > 0.0) fk *= 1.0 - smoothstep(foam_far * 0.3, foam_far, -VERTEX.z);

	// Reconstruct linear riverbed depth for Beer-Lambert absorption & depth-gated refraction
	float frag_z = -VERTEX.z;
	float raw_d0 = texture(depth_tex, SCREEN_UV).r;
	vec4 up0 = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, raw_d0, 1.0);
	float bed_z0 = -up0.z / max(1e-5, up0.w);
	float col_depth = max(0.0, bed_z0 - frag_z);
	if (raw_d0 <= 1e-6 || col_depth > 40.0) {
		col_depth = clamp(v_f.w * 0.65, 0.15, 6.0);
	}

	vec2 refr_ofs = vn.xz * 0.032 * clamp(col_depth * 0.45, 0.05, 1.0) / max(1.0, frag_z * 0.06);
	vec2 refr_uv = clamp(SCREEN_UV + refr_ofs, vec2(0.002), vec2(0.998));
	float raw_dr = texture(depth_tex, refr_uv).r;
	vec4 upr = INV_PROJECTION_MATRIX * vec4(refr_uv * 2.0 - 1.0, raw_dr, 1.0);
	float bed_zr = -upr.z / max(1e-5, upr.w);
	if (bed_zr < frag_z) {
		refr_uv = SCREEN_UV;
		bed_zr = bed_z0;
	}
	float w_depth = clamp(max(bed_zr - frag_z, v_f.w * 0.25), 0.04, 14.0);

	// Beer-Lambert exponential depth absorption + natural alpine glacial sediment scatter
	vec3 water_tint = mix(shallow, deep, smoothstep(0.35, 4.2, w_depth));
	vec3 sigma = vec3(1.15, 0.48, 0.42);
	vec3 trans = exp(-sigma * w_depth);
	vec3 c = water_tint;
	if (transparent) {
		vec3 bed_rgb = textureLod(screen_tex, refr_uv, clamp(w_depth * 0.25, 0.0, 1.5)).rgb;
		c = mix(water_tint, bed_rgb * mix(vec3(1.0), shallow * 3.2 + vec3(0.35), 0.55), trans * 0.78);
	}
	c = mix(c, foam_c, fk);

	// Schlick Fresnel reflectance (grazing views reflect sky cleanly; steep views see into the refracted riverbed)
	float ndv = clamp(dot(vn, VIEW), 0.0, 1.0);
	float fresnel = 0.02 + 0.98 * pow(1.0 - ndv, 5.0);

	ALBEDO = k_albedo(c);
	float edge_fade = smoothstep(-margin, 0.25, v_f.w) * k;
	ALPHA = transparent ? clamp(mix(0.84, 0.98, max(fresnel, smoothstep(0.15, 3.2, w_depth))) * edge_fade, 0.0, 1.0) : 1.0;
	float rough_aa = sqrt(roughness * roughness + clamp(n4.w * 1.85, 0.0, 0.18));
	float rough_o = mix(rough_aa, 0.82, fk);
	float metal_o = metal * (1.0 - fk * 0.8);
	float spec_o = mix(0.52, 0.92, fresnel) * (1.0 - fk * 0.6);
	if (clear_look) {
		float rd = texture(depth_tex, refr_uv).r;
		vec4 ub = INV_PROJECTION_MATRIX * vec4(refr_uv * 2.0 - 1.0, rd, 1.0);
		vec3 bv = ub.xyz / max(1e-5, abs(ub.w)) * sign(ub.w);
		bool sky_b = rd <= 1e-6;
		vec3 bw = (INV_VIEW_MATRIX * vec4(bv, 1.0)).xyz;
		vec3 fw = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
		float thick = sky_b ? 40.0 : clamp(-bv.z - frag_z, 0.0, 40.0);
		float vdep = sky_b ? 40.0 : max(fw.y - bw.y, 0.0);
		vec3 bed_c = textureLod(screen_tex, refr_uv, clamp(thick * 0.15, 0.0, 1.5)).rgb;
		if (!sky_b) {
			vec2 ctile = floor(INV_VIEW_MATRIX[3].xz / 512.0) * 512.0;
			vec2 cu = (bw.xz - ctile) * caustic_scale;
			float ct = atm_wave_t;
			float c1 = texture(caustic_tex, cu + vec2(ct * 0.02, ct * 0.013)).r;
			float c2 = texture(caustic_tex, cu * 1.31 - vec2(ct * 0.017, -ct * 0.021)).r;
			float reach = clamp(vdep * 3.0, 0.0, 1.0) * clamp(1.0 - vdep / (clarity * 2.0), 0.0, 1.0) * (1.0 - smoothstep(60.0, 160.0, frag_z));
			bed_c *= 1.0 + min(c1, c2) * caustic_k * reach * 1.5;
		}
		vec3 tr3 = exp(-clear_sigma * (thick / clarity));
		float tr = dot(tr3, vec3(1.0 / 3.0));
		vec3 tint = mix(shallow, deep, 1.0 - exp(-thick / (clarity * 2.5)));
		ALBEDO = k_albedo(tint * (1.0 - tr) * (1.0 - fresnel) * 0.5 + foam_c * fk);
		EMISSION = (bed_c * tr3 + tint * (1.0 - tr3) * glow) * (1.0 - fresnel) * (1.0 - fk);
		ALPHA = clamp(edge_fade, 0.0, 1.0);
	}
	// W2: the sun's glitter (lib/water_sierra), the metal let go
	if (glint_k > 0.0) {
		rough_o = mix(rough_o, ws_glint_rough(rough_o, fwidth(vn), frag_z), 1.0 - fk);
		vec2 wd = ws_wind_dir();
		vec3 tw = (VIEW_MATRIX * vec4(wd.x, 0.0, wd.y, 0.0)).xyz;
		TANGENT = normalize(tw - vn * dot(tw, vn) + vec3(1e-5));
		BINORMAL = cross(vn, TANGENT);
		ANISOTROPY = 0.2 * glint_k * (1.0 - fk);
		metal_o *= 1.0 - glint_k;
	}
	// W1: the banks mirrored where the march hits; the sky's reflection let go there
	if (ssr_k > 0.0) {
		vec4 rf = ws_ssr(depth_tex, screen_tex, PROJECTION_MATRIX, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX, VERTEX, vn, normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz), rough_o);
		float h = rf.a * ssr_k * (1.0 - fk);
		EMISSION += rf.rgb * ws_fresnel(ndv) * h * ssr_gain;
		spec_o *= pow(1.0 - h, 4.0);
		metal_o *= 1.0 - h;
	}
	ROUGHNESS = rough_o;
	METALLIC = metal_o;
	SPECULAR = spec_o;
	}
}
