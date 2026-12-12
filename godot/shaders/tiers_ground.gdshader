shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Dedicated 1K-PBR 5-Step Sedimentary & Flood-Basalt Staircase Shader for The Tiers
// (`godot/shaders/tiers_ground.gdshader`):
//   1. `tiers-floor` (< +1,162 m): Cream `ground.travertine.white` rimstone sinter & Csa lakeshore meadow
//   2. `tiers-black` (+1,162..+1,540 m): Columnar flood-basalt risers (`rock.basalt.polygonal`) & wet cataract walls
//   3. `tiers-red`   (+1,540..+2,650 m): Horizontal `stepcut` copper redbeds (`rock.sandstone.bedded.red`) & tufa aprons
//   4. `tiers-white` (+2,650..+4,655 m): Cross-bedded white/buff sandstone (`rock.sandstone.navajo`) + 0.5 m grazed terracettes
//   5. `tiers-grey`  (> +4,655 m): High welded grey tuff & karst limestone caps (`rock.tuff`)
// Strict zero-bioluminescence & matte-organic rules: zero EMISSION, dry ground roughness 0.76..0.95,
// zero Voronoi cobblestone/pillow grids on cliff faces!

#include "res://shaders/kcolour.gdshaderinc"

// 0=lake, 1=canyon, 2=lip, 3=tread
uniform int station_mode = 0;
uniform float flood_surge_01 = 0.0;
uniform bool use_vc = true;
uniform bool has_far_col_tex = false;
uniform sampler2D far_col_tex : filter_linear, repeat_disable;
uniform vec4 far_col_box = vec4(-2240.0, -2240.0, 0.03125, 141.0);

uniform bool has_nc_tex = false;
uniform sampler2D normal_cav_tex : filter_linear, repeat_disable;
uniform vec4 nc_box = vec4(-320.0, -320.0, 0.5, 0.0);
uniform vec2 nc_dims = vec2(321.0, 321.0);

// 1. Travertine Rimstone & Tufa (`ground.travertine.white`)
uniform sampler2D trav_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D trav_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D trav_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 2. Black Step Columnar Basalt (`rock.basalt.polygonal`)
uniform sampler2D basalt_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D basalt_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D basalt_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 3. Red Step Copper Redbeds (`rock.sandstone.bedded.red`)
uniform sampler2D red_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D red_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D red_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 4. White Step Cross-Bedded Sandstone (`rock.sandstone.navajo`)
uniform sampler2D white_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D white_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D white_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 5. Grey Step Welded Tuff (`rock.tuff`)
uniform sampler2D grey_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grey_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grey_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 6. Meadow Turf & Rainforest Moss (`bark.mossy`)
uniform sampler2D moss_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn_mesh;
varying vec3 v_cam_rel;

vec3 tr_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-7 ? v * inversesqrt(l2) : fb;
}

vec2 tr_rot37(vec2 p) {
	return vec2(0.7986355 * p.x - 0.6018150 * p.y, 0.6018150 * p.x + 0.7986355 * p.y);
}

float tr_hash12(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	vec3 p3 = fract(vec3(pm.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float tr_vn(vec2 p, float salt) {
	vec2 q = mod(p, 4096.0) + vec2(salt * 1.73, salt * 2.91);
	vec2 i = floor(q);
	vec2 f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(tr_hash12(i), tr_hash12(i + vec2(1.0, 0.0)), u.x),
		mix(tr_hash12(i + vec2(0.0, 1.0)), tr_hash12(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float tr_fbm(vec2 p, float salt) {
	return 0.56 * tr_vn(p, salt)
		+ 0.28 * tr_vn(tr_rot37(p) * 2.09 + 4.1, salt + 7.0)
		+ 0.16 * tr_vn(tr_rot37(p) * 4.23 - 2.3, salt + 13.0);
}

void tr_sample_dual(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec2 wp_xz, vec2 dpdx_xz, vec2 dpdy_xz, float inv_tile, float blend_w,
	out vec3 out_a, out vec2 out_n, out float out_r
) {
	vec2 uv1 = wp_xz * inv_tile;
	float sc2 = inv_tile * 0.41;
	vec2 uv2 = tr_rot37(wp_xz) * sc2 + vec2(0.33, 0.67);
	vec3 a1 = k_tex(max(textureGrad(t_a, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rgb, vec3(0.0)));
	vec3 a2 = k_tex(max(textureGrad(t_a, uv2, tr_rot37(dpdx_xz) * sc2, tr_rot37(dpdy_xz) * sc2).rgb, vec3(0.0)));
	vec2 n1 = textureGrad(t_n, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rg * 2.0 - 1.0;
	vec2 n2 = textureGrad(t_n, uv2, tr_rot37(dpdx_xz) * sc2, tr_rot37(dpdy_xz) * sc2).rg * 2.0 - 1.0;
	float r1 = textureGrad(t_r, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).r;
	float r2 = textureGrad(t_r, uv2, tr_rot37(dpdx_xz) * sc2, tr_rot37(dpdy_xz) * sc2).r;
	out_a = mix(a1, a2, blend_w);
	out_n = mix(n1, n2, blend_w);
	out_r = mix(r1, r2, blend_w);
}

void tr_sample_cliff_tri(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec3 p, vec2 w_lat, vec3 dpdx, vec3 dpdy, float inv_tile,
	out vec3 out_a, out vec2 out_n, out float out_r
) {
	vec2 uv_zy = p.zy * inv_tile;
	vec2 uv_xy = p.xy * inv_tile;
	vec3 a_zy = k_tex(max(textureGrad(t_a, uv_zy, dpdx.zy * inv_tile, dpdy.zy * inv_tile).rgb, vec3(0.0)));
	vec3 a_xy = k_tex(max(textureGrad(t_a, uv_xy, dpdx.xy * inv_tile, dpdy.xy * inv_tile).rgb, vec3(0.0)));
	vec2 n_zy = textureGrad(t_n, uv_zy, dpdx.zy * inv_tile, dpdy.zy * inv_tile).rg * 2.0 - 1.0;
	vec2 n_xy = textureGrad(t_n, uv_xy, dpdx.xy * inv_tile, dpdy.xy * inv_tile).rg * 2.0 - 1.0;
	float r_zy = textureGrad(t_r, uv_zy, dpdx.zy * inv_tile, dpdy.zy * inv_tile).r;
	float r_xy = textureGrad(t_r, uv_xy, dpdx.xy * inv_tile, dpdy.xy * inv_tile).r;
	out_a = a_zy * w_lat.x + a_xy * w_lat.y;
	out_n = n_zy * w_lat.x + n_xy * w_lat.y;
	out_r = r_zy * w_lat.x + r_xy * w_lat.y;
}

// Horizontal `stepcut` bedding & columnar-basalt fluting without regular pillow/Voronoi grids!
float tr_cliff_strata_field(vec3 p, bool is_basalt, out float out_bed_band, out float out_coul) {
	float warp = (tr_fbm(p.xz * 0.016, 31.0) - 0.5) * 6.5;
	float sy = p.y + warp;
	out_bed_band = 0.5 + 0.5 * sin(sy * (is_basalt ? 0.35 : 0.78) + tr_vn(p.xz * 0.04, 37.0) * 1.8);
	float flute = is_basalt
		? (1.0 - abs(tr_vn(vec2((p.x + p.z * 0.65) * 0.68, sy * 0.025), 41.0) * 2.0 - 1.0))
		: (0.5 + 0.5 * sin(sy * 1.65 + tr_vn(p.xz * 0.08, 43.0) * 2.4));
	float coul = 1.0 - abs(tr_vn(vec2((p.x - p.z * 0.5) * 0.06, sy * 0.015), 47.0) * 2.0 - 1.0);
	out_coul = clamp(pow(clamp(1.0 - coul, 0.0, 1.0), 3.6) * 0.72, 0.0, 1.0);
	return clamp(0.55 * flute + 0.45 * out_bed_band - 0.28 * out_coul, 0.0, 1.0);
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wp = wp;
	v_cam_rel = wp - CAMERA_POSITION_WORLD;
	v_wn_mesh = tr_safe_n(mat3(MODEL_MATRIX) * NORMAL, vec3(0.0, 1.0, 0.0));
}

void fragment() {
	float dist = length(v_cam_rel);
	vec3 dpdx = dFdx(v_wp);
	vec3 dpdy = dFdy(v_wp);
	float px_3d = max(max(length(dpdx), length(dpdy)), dist * 0.0018);

	vec3 base_vc = vec3(0.36, 0.38, 0.26);
	if (has_far_col_tex) {
		vec2 fuv = ((v_wp.xz - far_col_box.xy) * far_col_box.z + 0.5) / max(far_col_box.w, 1.0);
		base_vc = texture(far_col_tex, clamp(fuv, vec2(0.0), vec2(1.0))).rgb;
	} else if (use_vc) {
		base_vc = max(COLOR.rgb, vec3(0.0));
	}

	vec3 wn = tr_safe_n(v_wn_mesh, vec3(0.0, 1.0, 0.0));
	float cav = 1.0;
	float raw_wet = 0.0;
	if (has_nc_tex) {
		vec2 nc_uv = ((v_wp.xz - nc_box.xy) * nc_box.z + 0.5) / max(nc_dims, vec2(1.0));
		if (nc_uv.x >= 0.0 && nc_uv.x <= 1.0 && nc_uv.y >= 0.0 && nc_uv.y <= 1.0) {
			float nc_edge = smoothstep(0.0, 0.045, min(min(nc_uv.x, 1.0 - nc_uv.x), min(nc_uv.y, 1.0 - nc_uv.y)));
			vec4 nc = texture(normal_cav_tex, nc_uv);
			vec2 nxz = nc.rg * 2.0 - 1.0;
			float ny = sqrt(max(0.02, 1.0 - dot(nxz, nxz)));
			wn = tr_safe_n(mix(wn, vec3(nxz.x, ny, nxz.y), 0.90 * nc_edge), wn);
			cav = mix(1.0, nc.b, nc_edge);
			raw_wet = nc.a * nc_edge;
		}
	}

	float steep = 1.0 - clamp(wn.y, 0.0, 1.0);
	float cliff_w = smoothstep(0.14, 0.36, steep);
	// Moderate slopes (`steep in [0.04..0.24]`) carry grazed 0.5 m sheep/ostrich `terracettes`!
	float terracette_mask = smoothstep(0.03, 0.09, steep) * (1.0 - smoothstep(0.22, 0.34, steep));
	float oct_b = smoothstep(0.24, 0.76, tr_vn(v_wp.xz * 0.055, 19.0));
	float mac_v = tr_fbm(v_wp.xz * 0.015, 29.0);
	float det_fade = 1.0 - smoothstep(160.0, 580.0, dist);

	vec3 a_tv, a_bs, a_rd, a_wh, a_gr, a_ms;
	vec2 n_tv, n_bs, n_rd, n_wh, n_gr, n_ms;
	float r_tv, r_bs, r_rd, r_wh, r_gr, r_ms;

	tr_sample_dual(trav_alb, trav_nrm, trav_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.2, oct_b, a_tv, n_tv, r_tv);
	tr_sample_dual(basalt_alb, basalt_nrm, basalt_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.4, oct_b, a_bs, n_bs, r_bs);
	tr_sample_dual(red_alb, red_nrm, red_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.8, oct_b, a_rd, n_rd, r_rd);
	tr_sample_dual(white_alb, white_nrm, white_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 4.0, oct_b, a_wh, n_wh, r_wh);
	tr_sample_dual(grey_alb, grey_nrm, grey_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.8, oct_b, a_gr, n_gr, r_gr);
	tr_sample_dual(moss_alb, moss_nrm, moss_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.0, oct_b, a_ms, n_ms, r_ms);

	// 5-formation vertical KSTRATA ladder (`tiers-floor` -> `tiers-black` -> `tiers-red` -> `tiers-white` -> `tiers-grey`)
	float ey = v_wp.y + (mac_v - 0.5) * 4.5;
	float w_black = smoothstep(1158.0, 1166.0, ey) * (1.0 - smoothstep(1585.0, 1604.0, ey));
	if (station_mode == 2) {
		w_black = smoothstep(292.0, 315.0, ey);
	}
	float w_red = smoothstep(1598.0, 1608.0, ey) * (1.0 - smoothstep(2640.0, 2665.0, ey));
	float w_white = smoothstep(2650.0, 2680.0, ey) * (1.0 - smoothstep(4652.0, 4664.0, ey));
	float w_grey = smoothstep(4656.0, 4668.0, ey);

	vec3 c = mix(a_tv * vec3(0.56, 0.53, 0.43), a_ms * vec3(0.32, 0.44, 0.22), 0.52) * (0.85 + 0.30 * mac_v);
	vec2 tn_ground = mix(n_tv, n_ms, 0.5);
	float rough = 0.87;

	if (station_mode == 2 && ey < 305.0) {
		// Lush +269 m `Am` spray rainforest basin below the 911 m Great Lip cataract!
		c = mix(a_ms * vec3(0.20, 0.38, 0.16), a_bs * vec3(0.18, 0.22, 0.18), 0.28) * (0.84 + 0.32 * mac_v);
		tn_ground = n_ms;
		rough = 0.83;
	}
	if (w_black > 0.01) {
		vec3 blk_c = mix(a_bs * vec3(0.18, 0.19, 0.22), a_ms * vec3(0.28, 0.38, 0.20), (station_mode == 2 ? 0.55 : 0.25) * (1.0 - cliff_w));
		c = mix(c, blk_c * (0.85 + 0.30 * mac_v), w_black);
		tn_ground = mix(tn_ground, n_bs, w_black);
	}
	if (w_red > 0.01) {
		// Red Step copper redbeds with malachite-green copper seam glints along fractures!
		float cu_seam = smoothstep(0.78, 0.91, tr_fbm(v_wp.xz * 0.11 + ey * 0.05, 83.0));
		vec3 red_c = mix(a_rd * vec3(0.58, 0.26, 0.17), vec3(0.20, 0.48, 0.36), cu_seam * 0.36);
		c = mix(c, red_c * (0.85 + 0.30 * mac_v), w_red);
		tn_ground = mix(tn_ground, n_rd, w_red);
	}
	if (w_white > 0.01) {
		vec3 wh_c = a_wh * vec3(0.68, 0.63, 0.52) * (0.85 + 0.28 * mac_v);
		c = mix(c, wh_c, w_white);
		tn_ground = mix(tn_ground, n_wh, w_white);
	}
	if (w_grey > 0.01) {
		vec3 gr_c = a_gr * vec3(0.54, 0.56, 0.58) * (0.85 + 0.28 * mac_v);
		c = mix(c, gr_c, w_grey);
		tn_ground = mix(tn_ground, n_gr, w_grey);
	}

	// Cream travertine/tufa rimstone aprons (`tiers/lake` & `tiers/canyon` stream banks)
	float trav_vc = smoothstep(0.58, 0.72, min(base_vc.r, base_vc.g));
	if (trav_vc > 0.02 && station_mode <= 1) {
		vec3 tv_c = a_tv * vec3(0.80, 0.77, 0.69) * (0.88 + 0.22 * mac_v);
		c = mix(c, tv_c, trav_vc * 0.88);
		tn_ground = mix(tn_ground, n_tv * 1.15, trav_vc);
		rough = mix(rough, 0.80, trav_vc);
	}

	// 0.5 m contour-following grazed `terracettes` on moderate slopes!
	if (terracette_mask > 0.01 && det_fade > 0.02) {
		float tc_wave = sin(v_wp.y * 12.566 + tr_vn(v_wp.xz * 0.08, 71.0) * 2.2);
		float tc_tread = smoothstep(-0.3, 0.5, tc_wave);
		c *= mix(0.92, 1.06, tc_tread * terracette_mask * det_fade);
		wn = tr_safe_n(wn + vec3(0.0, 0.16 * tc_wave * terracette_mask * det_fade, 0.0), wn);
	}

	float ao = clamp(cav, 0.28, 1.0);
	if (cliff_w > 0.005) {
		vec3 an = abs(wn);
		vec2 w_lat = vec2(an.x, an.z) / max(an.x + an.z, 1e-4);
		bool is_basalt_cl = (w_black > 0.45);
		float bed_b = 0.0;
		float coul = 0.0;
		float cl_h = tr_cliff_strata_field(v_wp, is_basalt_cl, bed_b, coul);
		float nyq_c = 1.0 - smoothstep(0.45, 2.4, px_3d);
		if (nyq_c > 0.01) {
			float eps_c = clamp(px_3d * 0.85, 0.16, 0.55);
			float d1, d2;
			float gx = tr_cliff_strata_field(v_wp + vec3(eps_c, 0.0, 0.0), is_basalt_cl, d1, d2) - cl_h;
			float gy = tr_cliff_strata_field(v_wp + vec3(0.0, eps_c, 0.0), is_basalt_cl, d1, d2) - cl_h;
			float gz = tr_cliff_strata_field(v_wp + vec3(0.0, 0.0, eps_c), is_basalt_cl, d1, d2) - cl_h;
			vec3 grad = vec3(gx, gy, gz) / eps_c;
			grad -= wn * dot(grad, wn);
			wn = tr_safe_n(wn - grad * (0.78 * cliff_w * nyq_c), wn);
		}

		vec3 cl_a; vec2 cl_n; float cl_r;
		if (w_grey > 0.45) {
			tr_sample_cliff_tri(grey_alb, grey_nrm, grey_rgh, v_wp, w_lat, dpdx, dpdy, 1.0 / 3.8, cl_a, cl_n, cl_r);
			cl_a *= vec3(0.54, 0.56, 0.58);
		} else if (w_white > 0.45) {
			tr_sample_cliff_tri(white_alb, white_nrm, white_rgh, v_wp, w_lat, dpdx, dpdy, 1.0 / 4.0, cl_a, cl_n, cl_r);
			cl_a *= vec3(0.68, 0.63, 0.52);
		} else if (w_red > 0.45) {
			tr_sample_cliff_tri(red_alb, red_nrm, red_rgh, v_wp, w_lat, dpdx, dpdy, 1.0 / 3.8, cl_a, cl_n, cl_r);
			cl_a *= vec3(0.58, 0.25, 0.16);
		} else {
			tr_sample_cliff_tri(basalt_alb, basalt_nrm, basalt_rgh, v_wp, w_lat, dpdx, dpdy, 1.0 / 3.4, cl_a, cl_n, cl_r);
			cl_a *= vec3(0.17, 0.18, 0.21);
		}
		// Purple `bandlichen` orchil dye streaks along dry upper cliff bands!
		float orchil = smoothstep(0.75, 0.90, tr_fbm(vec2(v_wp.x + v_wp.z, v_wp.y * 0.5) * 0.065, 97.0)) * float(station_mode != 2);
		cl_a = mix(cl_a, vec3(0.38, 0.18, 0.34), orchil * 0.32);
		cl_a *= (0.78 + 0.38 * cl_h) * (1.0 - 0.40 * coul);
		c = mix(c, cl_a, cliff_w);
		wn = tr_safe_n(wn + vec3(cl_n.x * w_lat.y, cl_n.y, cl_n.x * w_lat.x) * (0.84 * cliff_w * det_fade), wn);
		rough = mix(rough, 0.84, cliff_w);
		ao *= mix(1.0, clamp(1.0 - 0.38 * coul, 0.28, 1.0), cliff_w);
	} else {
		wn = tr_safe_n(wn + vec3(tn_ground.x, 0.0, tn_ground.y) * (0.34 * det_fade), wn);
	}

	float shore_damp = clamp(smoothstep(0.56, 0.94, raw_wet) + flood_surge_01 * float(station_mode == 1) * smoothstep(1593.5, 1589.5, v_wp.y), 0.0, 1.0);
	if (shore_damp > 0.01) {
		c *= mix(1.0, 0.70, shore_damp);
		rough = mix(rough, 0.56, shore_damp * 0.65);
	}

	if (!FRONT_FACING) {
		wn = -wn;
	}
	ALBEDO = k_albedo(clamp(c, vec3(0.0), vec3(2.0)));
	NORMAL = tr_safe_n((VIEW_MATRIX * vec4(wn, 0.0)).xyz, vec3(0.0, 0.0, 1.0));
	ROUGHNESS = clamp(rough, 0.52, 0.96);
	SPECULAR = 0.12;
	AO = clamp(ao, 0.22, 1.0);
	AO_LIGHT_AFFECT = 0.52;
}
