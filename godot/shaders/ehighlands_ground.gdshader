shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// East Highlands (`ehighlands`) 7-Station High-Puna, Fumarole-Caldera, Windward Slump-Scarp &
// 5-Bed Dipping Tiguantin Stratigraphy 1K-PBR Ground Shader (`godot/shaders/ehighlands_ground.gdshader`)
//   station_mode == 0 (`plateau`):   Frost-polygon golden-olive ichu puna, emerald bofedal cushions & dark vesicular basalt tors
//   station_mode == 1 (`lesser`):    Barren grey-black volcanic ash/scoria, high-rim snow & yellow-orange sulfur/sinter fumarole rings
//   station_mode == 2 (`tiguantin`): 5-bed WNW-dipping column (`yy = wp.y + 0.03889 * (wp.x + wp.z)` around `C0 = 2459.17 m`):
//                                    `megabreccia` -> `carbonate-shelf` -> vivid 1.5 m brick-red `tig-paleosol` contact ->
//                                    22 m `tig-ignimbrite` w/ obsidian fiamme streaks -> dark `tibasalt` pahoehoe cap!
//   station_mode == 3 (`face`):      Lower windward listric megabreccia slump scarps & lush mossy cloud-forest litter
//   station_mode == 4 (`mixed`):     Cool Nothofagus rainforest bryophyte floor & wet listric scarp rock ribs
//   station_mode == 5 (`montane`):   Upper montane fir-beech needle-moss floor & grey basalt/breccia crags
//   station_mode == 6 (`treeline`):  Subalpine treeline ecotone: mossy needle floor -> frost-sorted fell scree & puna tussock
// Strictly `0.0` EMISSION at all hours; matte puna/rock roughness (`>= 0.80`), C2-quintic `mod(p, 4096.0)` noise.

#include "res://shaders/kcolour.gdshaderinc"

uniform int station_mode = 0;
uniform bool use_vc = true;
uniform bool has_far_col_tex = false;
uniform sampler2D far_col_tex : filter_linear, repeat_disable;
uniform vec4 far_col_box = vec4(-1920.0, -1920.0, 0.0625, 241.0);

uniform bool has_nc_tex = false;
uniform sampler2D normal_cav_tex : filter_linear, repeat_disable;
uniform vec4 nc_box = vec4(-240.0, -240.0, 0.25, 0.0);
uniform vec2 nc_dims = vec2(241.0, 241.0);

// s0: Golden-olive puna tussock & alpine turf (`ground.sparse_grass`)
uniform sampler2D s0_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s0_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s0_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// s1: Cloud-forest bryophyte moss & bofedal cushion turf (`ground.sphagnum`)
uniform sampler2D s1_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s1_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s1_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// s2: Dark vesicular tibasalt, scoria & volcanic ash (`rock.basalt.polygonal`)
uniform sampler2D s2_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s2_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s2_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// s3: Welded ignimbrite tuff & listric megabreccia cliff (`rock.megabreccia`)
uniform sampler2D s3_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s3_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s3_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// s4: Cream carbonate-shelf limestone & hydrothermal sinter (`rock.limestone.karst`)
uniform sampler2D s4_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s4_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s4_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn_mesh;
varying vec3 v_vc;

vec3 eh_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-7 ? v * inversesqrt(l2) : fb;
}

vec2 eh_rot37(vec2 p) {
	return vec2(0.7986355 * p.x - 0.6018150 * p.y, 0.6018150 * p.x + 0.7986355 * p.y);
}

vec2 eh_hash22(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	vec3 p3 = fract(vec3(pm.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.xx + p3.yz) * p3.zy);
}

float eh_vn(vec2 p, float salt) {
	vec2 q = mod(p, 4096.0) + vec2(salt * 1.73, salt * 2.91);
	vec2 i = floor(q);
	vec2 f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(eh_hash22(i).x, eh_hash22(i + vec2(1.0, 0.0)).x, u.x),
		mix(eh_hash22(i + vec2(0.0, 1.0)).x, eh_hash22(i + vec2(1.0, 1.0)).x, u.x),
		u.y
	);
}

float eh_fbm(vec2 p, float salt) {
	return 0.65 * eh_vn(p, salt) + 0.35 * eh_vn(eh_rot37(p) * 2.13 + 3.4, salt + 7.0);
}

void eh_sample_dual(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec3 wp, vec3 wn_abs, vec3 dpdx_3, vec3 dpdy_3,
	float inv_tile, float blend_w, float cliff_k,
	out vec3 out_a, out vec2 out_n, out float out_r
) {
	vec2 uv1 = wp.xz * inv_tile;
	vec2 d1x = dpdx_3.xz * inv_tile;
	vec2 d1y = dpdy_3.xz * inv_tile;

	float sc2 = inv_tile * 0.61;
	vec2 uv_rot = eh_rot37(wp.xz) * sc2 + vec2(0.29, 0.69);
	vec2 drot_x = eh_rot37(dpdx_3.xz) * sc2;
	vec2 drot_y = eh_rot37(dpdy_3.xz) * sc2;

	vec3 a1 = k_tex(max(textureGrad(t_a, uv1, d1x, d1y).rgb, vec3(0.0)));
	vec2 n1 = textureGrad(t_n, uv1, d1x, d1y).rg * 2.0 - 1.0;
	float r1 = textureGrad(t_r, uv1, d1x, d1y).r;

	vec3 a_rot = k_tex(max(textureGrad(t_a, uv_rot, drot_x, drot_y).rgb, vec3(0.0)));
	vec2 n_rot = textureGrad(t_n, uv_rot, drot_x, drot_y).rg * 2.0 - 1.0;
	float r_rot = textureGrad(t_r, uv_rot, drot_x, drot_y).r;

	vec3 a_flat = mix(a1, a_rot, blend_w * 0.45);
	vec2 n_flat = mix(n1, n_rot, blend_w * 0.45);
	float r_flat = mix(r1, r_rot, blend_w * 0.45);

	if (cliff_k > 0.01) {
		float wx_cliff = wn_abs.x / max(wn_abs.x + wn_abs.z, 1e-4);
		vec2 uv_zy = wp.zy * sc2 + vec2(0.17, 0.43);
		vec2 uv_xy = wp.xy * sc2 + vec2(0.61, 0.23);
		vec3 a_zy = k_tex(max(textureGrad(t_a, uv_zy, dpdx_3.zy * sc2, dpdy_3.zy * sc2).rgb, vec3(0.0)));
		vec3 a_xy = k_tex(max(textureGrad(t_a, uv_xy, dpdx_3.xy * sc2, dpdy_3.xy * sc2).rgb, vec3(0.0)));
		vec2 n_zy = textureGrad(t_n, uv_zy, dpdx_3.zy * sc2, dpdy_3.zy * sc2).rg * 2.0 - 1.0;
		vec2 n_xy = textureGrad(t_n, uv_xy, dpdx_3.xy * sc2, dpdy_3.xy * sc2).rg * 2.0 - 1.0;
		float r_zy = textureGrad(t_r, uv_zy, dpdx_3.zy * sc2, dpdy_3.zy * sc2).r;
		float r_xy = textureGrad(t_r, uv_xy, dpdx_3.xy * sc2, dpdy_3.xy * sc2).r;
		out_a = mix(a_flat, mix(a_xy, a_zy, wx_cliff), cliff_k);
		out_n = mix(n_flat, mix(n_xy, n_zy, wx_cliff), cliff_k);
		out_r = mix(r_flat, mix(r_xy, r_zy, wx_cliff), cliff_k);
	} else {
		out_a = a_flat;
		out_n = n_flat;
		out_r = r_flat;
	}
}

float eh_lesser_warm(vec2 xz) {
	// 6 cone fumaroles around `CONE = (260, 140)` (`cr = 95, r_vent = 76`): tight 24-30 m hydrothermal oases in dark volcanic scoria!
	float w = 1.0 - smoothstep(5.0, 30.0, length(xz - vec2(260.0, 140.0)));
	for (int i = 0; i < 5; i++) {
		float a = float(i) * 1.256637 + 0.32;
		vec2 vp = vec2(260.0 + cos(a) * 76.0, 140.0 + sin(a) * 76.0);
		w = max(w, 1.0 - smoothstep(4.0, 24.0, length(xz - vp)));
	}
	return clamp(w, 0.0, 1.0);
}

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn_mesh = eh_safe_n((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz, vec3(0.0, 1.0, 0.0));
	v_vc = COLOR.rgb;
}

void fragment() {
	vec3 wp = v_wp;
	vec3 wn = eh_safe_n(v_wn_mesh, vec3(0.0, 1.0, 0.0));
	float cav = 0.0;
	if (has_nc_tex) {
		vec2 gf = (wp.xz - nc_box.xy) * nc_box.z;
		if (gf.x >= 0.0 && gf.y >= 0.0 && gf.x <= nc_dims.x - 1.0 && gf.y <= nc_dims.y - 1.0) {
			vec4 nc = textureLod(normal_cav_tex, (gf + vec2(0.5)) / nc_dims, 0.0);
			vec2 nxz = nc.xy * 2.0 - 1.0;
			wn = normalize(vec3(nxz.x, sqrt(max(1.0 - dot(nxz, nxz), 0.02)), nxz.y));
			cav = nc.z;
		}
	}

	vec3 vc = v_vc;
	if (!use_vc && has_far_col_tex) {
		vec2 fuv = (wp.xz - far_col_box.xy) * far_col_box.z / max(far_col_box.w - 1.0, 1.0);
		vc = textureLod(far_col_tex, clamp(fuv, vec2(0.0), vec2(1.0)), 0.0).rgb;
	}

	float slope = 1.0 - clamp(wn.y, 0.0, 1.0);
	float cliff_k = smoothstep(0.18, 0.48, slope);
	vec3 wn_abs = abs(wn);
	vec3 dpdx_3 = dFdx(wp);
	vec3 dpdy_3 = dFdy(wp);
	float macro_n = eh_fbm(wp.xz * 0.015, 23.0);
	float fine_n = eh_fbm(wp.xz * 0.14, 53.0);

	vec3 a_pun, a_mos, a_bas, a_bre, a_lim;
	vec2 n_pun, n_mos, n_bas, n_bre, n_lim;
	float r_pun, r_mos, r_bas, r_bre, r_lim;
	eh_sample_dual(s0_alb, s0_nrm, s0_rgh, wp, wn_abs, dpdx_3, dpdy_3, 0.24, macro_n, cliff_k, a_pun, n_pun, r_pun);
	eh_sample_dual(s1_alb, s1_nrm, s1_rgh, wp, wn_abs, dpdx_3, dpdy_3, 0.28, macro_n, cliff_k, a_mos, n_mos, r_mos);
	eh_sample_dual(s2_alb, s2_nrm, s2_rgh, wp, wn_abs, dpdx_3, dpdy_3, 0.22, macro_n, cliff_k, a_bas, n_bas, r_bas);
	eh_sample_dual(s3_alb, s3_nrm, s3_rgh, wp, wn_abs, dpdx_3, dpdy_3, 0.18, macro_n, cliff_k, a_bre, n_bre, r_bre);
	eh_sample_dual(s4_alb, s4_nrm, s4_rgh, wp, wn_abs, dpdx_3, dpdy_3, 0.20, macro_n, cliff_k, a_lim, n_lim, r_lim);

	vec3 puna_turf = mix(a_pun * vec3(0.56, 0.50, 0.30), a_mos * vec3(0.28, 0.44, 0.20), 0.32 + 0.34 * macro_n);
	vec3 basalt_rock = a_bas * vec3(0.26, 0.26, 0.28);
	vec3 breccia_rock = mix(a_bre * vec3(0.46, 0.44, 0.40), a_lim * vec3(0.62, 0.58, 0.50), 0.30 * fine_n);

	vec3 alb = puna_turf;
	vec2 nrm_xy = n_pun;
	float rgh = 0.88;

	if (station_mode == 1) {
		// `lesser`: Polar volcanic desert of dark grey-black volcanic scoria & ash + high-rim snow + yellow-orange hydrothermal sulfur/sinter oases!
		float warm = eh_lesser_warm(wp.xz);
		vec3 ash_floor = mix(a_bas * vec3(0.16, 0.16, 0.17), a_bas * vec3(0.28, 0.26, 0.25), 0.35 + 0.45 * macro_n);
		ash_floor = mix(ash_floor, a_lim * vec3(0.22, 0.22, 0.24), 0.22 * fine_n);
		float snow_k = smoothstep(204.0, 232.0, wp.y + 14.0 * macro_n) * (1.0 - cliff_k * 0.55) * (1.0 - smoothstep(0.02, 0.24, warm));
		vec3 snow_col = mix(vec3(0.84, 0.87, 0.92), a_lim * vec3(0.92, 0.94, 0.97), 0.45);
		// Concentric hydrothermal rings: inner bare sulfur/sinter (`warm > 0.62`) -> orange-ochre mat algae -> emerald cushion oasis (`0.16..0.60`)!
		float inner_sinter = smoothstep(0.58, 0.82, warm);
		float algae_ring = smoothstep(0.36, 0.60, warm) * (1.0 - inner_sinter);
		float cushion_ring = smoothstep(0.14, 0.36, warm) * (1.0 - smoothstep(0.48, 0.68, warm));
		vec3 sinter_col = mix(a_lim * vec3(0.88, 0.82, 0.46), a_lim * vec3(0.92, 0.68, 0.14), 0.45 + 0.45 * fine_n);
		vec3 algae_col = mix(a_mos * vec3(0.74, 0.42, 0.12), a_mos * vec3(0.24, 0.48, 0.22), 0.38);
		alb = mix(ash_floor, snow_col, snow_k * 0.88);
		alb = mix(alb, a_mos * vec3(0.22, 0.48, 0.20), cushion_ring * 0.86);
		alb = mix(alb, algae_col, algae_ring * 0.88);
		alb = mix(alb, sinter_col, inner_sinter * 0.94);
		nrm_xy = mix(n_bas, n_lim, inner_sinter);
		rgh = mix(0.89, 0.82, inner_sinter);
	} else if (station_mode == 2) {
		// `tiguantin`: Exact 5-Bed Dipping Stratigraphic Column (`46-host-land.js` `T.STACK`)!
		//   `yy = wp.y + 0.055 * (wp.x + wp.z) * 0.70710678`, `C0 = 2459.17 m`
		float yy = wp.y + 0.03889087 * (wp.x + wp.z) + 1.1 * (macro_n - 0.5) + 0.35 * (fine_n - 0.5);
		float c0 = 2459.17;
		float w_mega = 1.0 - smoothstep(c0 - 27.0, c0 - 25.0, yy);
		float w_carb = smoothstep(c0 - 27.0, c0 - 25.0, yy) * (1.0 - smoothstep(c0 - 0.35, c0 + 0.25, yy));
		float w_paleo = smoothstep(c0 - 0.35, c0 + 0.25, yy) * (1.0 - smoothstep(c0 + 1.35, c0 + 1.95, yy));
		float w_ignim = smoothstep(c0 + 1.35, c0 + 1.95, yy) * (1.0 - smoothstep(c0 + 22.8, c0 + 24.2, yy));
		float w_tibas = smoothstep(c0 + 22.8, c0 + 24.2, yy);

		// NE megabreccia spur knoll around `(180.3, -10.6, R=95)`
		float spur_k = 1.0 - smoothstep(58.0, 115.0, length(wp.xz - vec2(180.3, -10.6)));

		// Horizontal flattened dark-obsidian fiamme lenses inside the 22 m welded `tig-ignimbrite`!
		float fiamme = smoothstep(0.76, 0.92, sin(yy * 5.2 + (wp.x - wp.z) * 0.18 + fine_n * 3.2) * 0.5 + 0.5);
		vec3 col_ignim = mix(a_bre * vec3(0.66, 0.58, 0.47), basalt_rock * 0.72, fiamme * 0.68);
		vec3 col_paleo = mix(a_bre * vec3(0.72, 0.21, 0.13), a_pun * vec3(0.82, 0.28, 0.16), 0.5 + 0.4 * fine_n); // Vivid brick-red paleosol!
		vec3 col_carb = a_lim * vec3(0.84, 0.80, 0.70);
		vec3 col_tibas = basalt_rock * vec3(0.88, 0.90, 0.96);

		vec3 strata_col = col_carb * w_carb + col_paleo * w_paleo + col_ignim * w_ignim + col_tibas * w_tibas + breccia_rock * w_mega;
		strata_col = mix(strata_col, breccia_rock, spur_k * 0.88);

		// Gentle treads & sheet top carry mossy cloud-forest litter; steep gully cliffs & paleosol band expose the vivid 5-bed column!
		vec3 cloud_moss = mix(a_mos * vec3(0.18, 0.36, 0.17), puna_turf, 0.35 * macro_n);
		float expose_k = clamp(cliff_k * 1.15 + w_paleo * 0.78 + spur_k * smoothstep(0.12, 0.34, slope), 0.0, 1.0);
		alb = mix(cloud_moss, strata_col, expose_k);
		nrm_xy = mix(n_mos, mix(n_bre, n_lim, w_carb), expose_k);
		rgh = mix(0.88, 0.83, expose_k);
	} else if (station_mode >= 3) {
		// Windward East Scarp (`3: face`, `4: mixed`, `5: montane`, `6: treeline`):
		// Lush bryophyte cloud-forest moss & needle litter broken by listric megabreccia slump scarps!
		vec3 scarp_moss = mix(a_mos * vec3(0.16, 0.35, 0.17), a_pun * vec3(0.28, 0.38, 0.19), 0.38 + 0.32 * macro_n);
		if (station_mode == 6) {
			// `treeline` (`y = 231..306 m`): upper puna tussock & frost-sorted scree above `y > 274 m`!
			float high_fell = smoothstep(266.0, 288.0, wp.y + 8.0 * macro_n);
			scarp_moss = mix(scarp_moss, mix(puna_turf, breccia_rock, 0.42 * fine_n), high_fell * 0.88);
		}
		float slump_rib = smoothstep(0.62, 0.86, sin((wp.x * 0.045 + wp.y * 0.22) + 2.2 * macro_n) * 0.5 + 0.5);
		vec3 scarp_rock = mix(breccia_rock, basalt_rock * 1.25, slump_rib * 0.48);
		alb = mix(scarp_moss, scarp_rock, cliff_k);
		nrm_xy = mix(n_mos, n_bre, cliff_k);
		rgh = mix(0.89, 0.83, cliff_k);
	} else {
		// `plateau` (0): Frost-sorted polygonal puna stripes, emerald bofedal cushion hollows & dark lichened vesicular basalt!
		float poly_net = smoothstep(0.74, 0.93, abs(sin(wp.x * 0.42 + fine_n * 2.4)) * abs(cos(wp.z * 0.42 + macro_n * 2.4)));
		float bofedal = (1.0 - smoothstep(224.0, 232.0, wp.y)) * (1.0 - cliff_k);
		vec3 frost_gravel = mix(puna_turf, breccia_rock * 0.92, poly_net * 0.46);
		alb = mix(frost_gravel, a_mos * vec3(0.20, 0.45, 0.20), bofedal * 0.80);
		float rock_k = clamp(cliff_k + smoothstep(245.0, 253.0, wp.y) * 0.55, 0.0, 1.0);
		vec3 lich_basalt = mix(basalt_rock, a_lim * vec3(0.72, 0.66, 0.32), smoothstep(0.68, 0.88, fine_n) * 0.42);
		alb = mix(alb, lich_basalt, rock_k);
		nrm_xy = mix(n_pun, n_bas, rock_k);
		rgh = mix(0.88, 0.82, rock_k);
	}

	alb *= mix(1.0, 0.78, clamp(cav * 0.85, 0.0, 0.55));

	vec3 t_world = normalize(vec3(1.0, 0.0, 0.0) - wn * wn.x);
	vec3 b_world = cross(wn, t_world);
	vec3 bumped_w = normalize(wn + (t_world * nrm_xy.x + b_world * nrm_xy.y) * 0.40);

	ALBEDO = clamp(alb, vec3(0.015), vec3(0.95));
	NORMAL = normalize((VIEW_MATRIX * vec4(bumped_w, 0.0)).xyz);
	ROUGHNESS = clamp(rgh + (r_pun - 0.5) * 0.07, 0.78, 0.95);
	METALLIC = 0.0;
	SPECULAR = 0.14;
	EMISSION = vec3(0.0);
}
