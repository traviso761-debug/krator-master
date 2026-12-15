shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Dedicated NE Canyons ("ne rim") 1K-PBR Navajo Cross-Bedded Red Sandstone, Manganese Desert-Varnish
// Parting-Seep Streaks, Silver-Grey Orthoquartzite Tepui Caprock Unconformity (`benches`), Black
// Cryptobiotic Slickrock Caps, Mottled Spinifex Savanna, Polygonal White Salt-Pan Crusts & Creek Humus
// (`godot/shaders/necanyons_ground.gdshader`).
// Strict zero-ground-glow & matte-organic rules: zero EMISSION on terrain, dry roughness 0.76..0.95.

#include "res://shaders/kcolour.gdshaderinc"

// 0=canyons, 1=benches, 2=savanna, 3=fort-kreia
uniform int station_mode = 0;
uniform bool use_vc = true;
uniform bool has_far_col_tex = false;
uniform sampler2D far_col_tex : filter_linear, repeat_disable;
uniform vec4 far_col_box = vec4(-2240.0, -2240.0, 0.03125, 141.0);

uniform bool has_nc_tex = false;
uniform sampler2D normal_cav_tex : filter_linear, repeat_disable;
uniform vec4 nc_box = vec4(-320.0, -320.0, 0.5, 0.0);
uniform vec2 nc_dims = vec2(321.0, 321.0);

// 1. Cross-Bedded Red Canyon Sandstone (`rock.sandstone.bedded.red`)
uniform sampler2D red_ss_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D red_ss_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D red_ss_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 2. Desert-Varnish Streaked Sandstone (`rock.sandstone.varnish`)
uniform sampler2D varn_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D varn_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D varn_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 3. Silver-Grey Orthoquartzite Tepui Caprock (`rock.quartzite.tepui`)
uniform sampler2D tepui_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tepui_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tepui_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 4. Polygonal Evaporite Salt-Pan Crust (`ground.salt`)
uniform sampler2D salt_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D salt_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D salt_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 5. Mottled Spinifex Savanna Sand & Wadi Cobble (`rock.loess`)
uniform sampler2D sand_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sand_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sand_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// 6. Hyperjungle Gallery Creek Humus & Seep-Alcove Moss (`bark.mossy`)
uniform sampler2D moss_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn_mesh;
varying vec3 v_cam_rel;

vec3 nc_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-7 ? v * inversesqrt(l2) : fb;
}

vec2 nc_rot37(vec2 p) {
	return vec2(0.7986355 * p.x - 0.6018150 * p.y, 0.6018150 * p.x + 0.7986355 * p.y);
}

vec2 nc_rot53(vec2 p) {
	return vec2(0.6018150 * p.x - 0.7986355 * p.y, 0.7986355 * p.x + 0.6018150 * p.y);
}

float nc_hash12(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	vec3 p3 = fract(vec3(pm.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float nc_vn(vec2 p, float salt) {
	vec2 q = mod(p, 4096.0) + vec2(salt * 1.73, salt * 2.91);
	vec2 i = floor(q);
	vec2 f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(nc_hash12(i), nc_hash12(i + vec2(1.0, 0.0)), u.x),
		mix(nc_hash12(i + vec2(0.0, 1.0)), nc_hash12(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float nc_fbm(vec2 p, float salt) {
	return 0.54 * nc_vn(p, salt)
		+ 0.30 * nc_vn(nc_rot37(p) * 2.07 + 3.1, salt + 7.0)
		+ 0.16 * nc_vn(nc_rot53(p) * 4.19 - 1.7, salt + 13.0);
}

void nc_sample_dual(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec2 wp_xz, vec2 dpdx_xz, vec2 dpdy_xz, float inv_tile, float blend_w,
	out vec3 out_a, out vec2 out_n, out float out_r
) {
	vec2 uv1 = wp_xz * inv_tile;
	float sc2 = inv_tile * 0.41;
	vec2 uv2 = nc_rot37(wp_xz) * sc2 + vec2(0.37, 0.71);
	vec3 a1 = k_tex(max(textureGrad(t_a, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rgb, vec3(0.0)));
	vec3 a2 = k_tex(max(textureGrad(t_a, uv2, nc_rot37(dpdx_xz) * sc2, nc_rot37(dpdy_xz) * sc2).rgb, vec3(0.0)));
	vec2 n1 = textureGrad(t_n, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rg * 2.0 - 1.0;
	vec2 n2 = textureGrad(t_n, uv2, nc_rot37(dpdx_xz) * sc2, nc_rot37(dpdy_xz) * sc2).rg * 2.0 - 1.0;
	float r1 = textureGrad(t_r, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).r;
	float r2 = textureGrad(t_r, uv2, nc_rot37(dpdx_xz) * sc2, nc_rot37(dpdy_xz) * sc2).r;
	out_a = mix(a1, a2, blend_w);
	out_n = mix(n1, n2, blend_w);
	out_r = mix(r1, r2, blend_w);
}

void nc_sample_cliff_tri(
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

// Polygonal salt-pan pressure-ridge crack network strictly on flat savanna evaporite pans (`station_mode == 2`)
float nc_salt_polygon_ridge(vec2 wp_xz) {
	vec2 p = (wp_xz + vec2(nc_fbm(wp_xz * 0.08, 17.0) - 0.5, nc_fbm(wp_xz * 0.08 + 3.7, 23.0) - 0.5) * 1.4) / 3.4;
	vec2 n = floor(p);
	vec2 f = fract(p);
	float f1 = 8.0;
	float f2 = 8.0;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 g = vec2(float(i), float(j));
			vec2 cid = n + g;
			vec2 jit = vec2(nc_hash12(cid + 13.0), nc_hash12(cid + 41.0));
			vec2 o = g + 0.16 + 0.68 * jit - f;
			float d = length(o);
			if (d < f1) { f2 = f1; f1 = d; }
			else if (d < f2) { f2 = d; }
		}
	}
	return 1.0 - smoothstep(0.025, 0.13, f2 - f1);
}

// Sweeping Navajo eolian cross-bedded red sandstone & vertical orthoquartzite tepui joint pillars (ZERO cobblestone grids!)
float nc_sandstone_cliff_field(vec3 p, bool is_tepui_cap, out float out_bed_tone, out float out_coul) {
	vec2 rxz = nc_rot37(p.xz);
	if (is_tepui_cap) {
		// Blocky pale-grey orthoquartzite tepui pillars with deep vertical solution diaclases & 18 m bedding ledges
		float w_q = (nc_fbm(rxz * 0.03, 71.0) - 0.5) * 5.0;
		float pil_1 = 1.0 - abs(nc_vn(vec2((rxz.x + rxz.y * 0.3) * 0.24 + w_q * 0.1, p.y * 0.016), 73.0) * 2.0 - 1.0);
		float pil_2 = 1.0 - abs(nc_vn(vec2((rxz.x - rxz.y * 0.4) * 0.52, p.y * 0.032), 79.0) * 2.0 - 1.0);
		out_bed_tone = smoothstep(0.22, 0.80, 0.5 + 0.5 * sin((p.y + w_q * 0.4) * 0.35));
		out_coul = clamp(pow(clamp(1.0 - pil_1, 0.0, 1.0), 3.8) * 0.72, 0.0, 1.0);
		return clamp(0.62 * (0.65 * pil_1 + 0.35 * pil_2) + 0.38 * out_bed_tone - 0.34 * out_coul, 0.0, 1.0);
	}
	// Sweeping 22-deg eolian dune foreset cross-beds interrupted by horizontal bounding surfaces every ~16 m
	float set_idx = floor(p.y / 16.0);
	float set_dir = (mod(set_idx, 2.0) < 0.5) ? 0.36 : -0.28;
	float foreset = 0.5 + 0.5 * sin((p.y + (rxz.x * set_dir) + nc_fbm(rxz * 0.025, 83.0) * 9.0) * 0.85);
	float bound_ledge = smoothstep(0.84, 0.98, 0.5 + 0.5 * sin(p.y * (6.28318 / 16.0)));
	float coul = 1.0 - abs(nc_vn(vec2(rxz.x * 0.048, p.y * 0.012), 89.0) * 2.0 - 1.0);
	out_bed_tone = mix(foreset, 0.85, bound_ledge * 0.55);
	out_coul = clamp(pow(clamp(1.0 - coul, 0.0, 1.0), 3.6) * 0.65 + bound_ledge * 0.22, 0.0, 1.0);
	return clamp(0.64 * foreset + 0.36 * (1.0 - bound_ledge) - 0.28 * out_coul, 0.0, 1.0);
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wp = wp;
	v_cam_rel = wp - CAMERA_POSITION_WORLD;
	v_wn_mesh = nc_safe_n(mat3(MODEL_MATRIX) * NORMAL, vec3(0.0, 1.0, 0.0));
}

void fragment() {
	float dist = length(v_cam_rel);
	vec3 dpdx = dFdx(v_wp);
	vec3 dpdy = dFdy(v_wp);
	float px_3d = max(max(length(dpdx), length(dpdy)), dist * 0.0018);

	vec2 z_warp = vec2(nc_vn(v_wp.xz * 0.045, 11.0) - 0.5, nc_vn(v_wp.xz * 0.045 + 7.3, 13.0) - 0.5) * 8.0;
	vec3 base_vc = vec3(0.46, 0.23, 0.14);
	if (has_far_col_tex) {
		vec2 fuv = ((v_wp.xz + z_warp - far_col_box.xy) * far_col_box.z + 0.5) / max(far_col_box.w, 1.0);
		base_vc = texture(far_col_tex, clamp(fuv, vec2(0.0), vec2(1.0))).rgb;
	} else if (use_vc) {
		base_vc = max(COLOR.rgb, vec3(0.0));
	}

	vec3 wn = nc_safe_n(v_wn_mesh, vec3(0.0, 1.0, 0.0));
	float cav = 1.0;
	float raw_wet = 0.0;
	if (has_nc_tex) {
		vec2 nc_uv = ((v_wp.xz - nc_box.xy) * nc_box.z + 0.5) / max(nc_dims, vec2(1.0));
		if (nc_uv.x >= 0.0 && nc_uv.x <= 1.0 && nc_uv.y >= 0.0 && nc_uv.y <= 1.0) {
			float nc_edge = smoothstep(0.0, 0.045, min(min(nc_uv.x, 1.0 - nc_uv.x), min(nc_uv.y, 1.0 - nc_uv.y)));
			vec4 nc = texture(normal_cav_tex, nc_uv);
			vec2 nxz = nc.rg * 2.0 - 1.0;
			float ny = sqrt(max(0.02, 1.0 - dot(nxz, nxz)));
			wn = nc_safe_n(mix(wn, vec3(nxz.x, ny, nxz.y), 0.90 * nc_edge), wn);
			cav = mix(1.0, nc.b, nc_edge);
			raw_wet = nc.a * nc_edge;
		}
	}

	float steep = 1.0 - clamp(wn.y, 0.0, 1.0);
	float cliff_w = smoothstep(0.14, 0.36, steep);
	float oct_b = smoothstep(0.24, 0.76, nc_vn(v_wp.xz * 0.055, 19.0));
	float mac_v = nc_fbm(v_wp.xz * 0.016, 29.0);
	float det_fade = 1.0 - smoothstep(160.0, 580.0, dist);

	vec3 a_rs, a_vn, a_tp, a_sl, a_sd, a_ms;
	vec2 n_rs, n_vn, n_tp, n_sl, n_sd, n_ms;
	float r_rs, r_vn, r_tp, r_sl, r_sd, r_ms;

	nc_sample_dual(red_ss_alb, red_ss_nrm, red_ss_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.6, oct_b, a_rs, n_rs, r_rs);
	nc_sample_dual(varn_alb, varn_nrm, varn_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.4, oct_b, a_vn, n_vn, r_vn);
	nc_sample_dual(tepui_alb, tepui_nrm, tepui_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.8, oct_b, a_tp, n_tp, r_tp);
	nc_sample_dual(salt_alb, salt_nrm, salt_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 2.6, oct_b, a_sl, n_sl, r_sl);
	nc_sample_dual(sand_alb, sand_nrm, sand_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 3.2, oct_b, a_sd, n_sd, r_sd);
	nc_sample_dual(moss_alb, moss_nrm, moss_rgh, v_wp.xz, dpdx.xz, dpdy.xz, 1.0 / 2.2, oct_b, a_ms, n_ms, r_ms);

	// Sharp two-formation unconformity on `benches` (`station_mode == 1`): silver-grey orthoquartzite tepui above `+408.0 m`!
	float tepui_unconf_w = (station_mode == 1) ? smoothstep(406.5, 409.5, v_wp.y + (mac_v - 0.5) * 1.4) : 0.0;
	float green_creek_w = smoothstep(0.02, 0.10, base_vc.g - base_vc.r) * (1.0 - cliff_w);
	float salt_pan_w = (station_mode == 2) ? smoothstep(0.60, 0.72, min(base_vc.r, min(base_vc.g, base_vc.b))) * (1.0 - cliff_w) : 0.0;

	vec3 c = mix(a_rs * vec3(0.68, 0.34, 0.21), a_sd * vec3(0.62, 0.40, 0.24), 0.42) * (0.84 + 0.32 * mac_v);
	vec2 tn_ground = mix(n_rs, n_sd, 0.42);
	float rough = 0.87;
	float spec = 0.11;
	float ao = clamp(cav, 0.28, 1.0);

	if (station_mode == 2) {
		// SAVANNA (-1,150 m): mottled golden-ochre spinifex & red iron-sand + polygonal white `WATER.pan` salt crusts!
		float m_patch = smoothstep(0.28, 0.72, nc_fbm(v_wp.xz * 0.042, 97.0));
		c = mix(a_rs * vec3(0.66, 0.33, 0.18), a_sd * vec3(0.70, 0.54, 0.26), m_patch) * (0.84 + 0.30 * mac_v);
		if (salt_pan_w > 0.02) {
			float poly_r = nc_salt_polygon_ridge(v_wp.xz);
			vec3 pan_c = mix(a_sl * vec3(0.84, 0.82, 0.78), vec3(0.94, 0.93, 0.90), poly_r * 0.65);
			c = mix(c, pan_c, salt_pan_w * 0.94);
			tn_ground = mix(tn_ground, n_sl * (1.0 + 0.5 * poly_r), salt_pan_w);
			rough = mix(rough, 0.78, salt_pan_w);
		}
	} else if (station_mode == 1 && tepui_unconf_w > 0.02) {
		// Dark grey-black weathered orthoquartzite tepui table-top pavement (`rock.quartzite.tepui`)
		vec3 cap_q = a_tp * vec3(0.50, 0.51, 0.54) * (0.80 + 0.36 * mac_v);
		c = mix(c, cap_q, tepui_unconf_w * 0.92);
		tn_ground = mix(tn_ground, n_tp, tepui_unconf_w);
	} else if (station_mode == 0 && v_wp.y > -675.0 && cliff_w < 0.25) {
		// Black knobby cryptobiotic soil crust on undisturbed High Cap slickrock summits!
		float crypto = smoothstep(-675.0, -662.0, v_wp.y) * smoothstep(0.35, 0.75, nc_fbm(v_wp.xz * 0.09, 101.0));
		c = mix(c, a_vn * vec3(0.18, 0.16, 0.14), crypto * 0.78);
		rough = mix(rough, 0.93, crypto);
	}

	if (green_creek_w > 0.02) {
		c = mix(c, a_ms * vec3(0.22, 0.38, 0.15) * (0.84 + 0.32 * mac_v), green_creek_w * 0.85);
		tn_ground = mix(tn_ground, n_ms, green_creek_w * 0.80);
		rough = mix(rough, 0.90, green_creek_w);
	}

	// Steep cross-bedded Navajo red-sandstone & orthoquartzite tepui capwall triplanar cliff pass
	if (cliff_w > 0.005) {
		vec3 an = abs(wn);
		vec2 w_lat = vec2(an.x, an.z) / max(an.x + an.z, 1e-4);
		bool is_tepui = (tepui_unconf_w > 0.5);
		float bed_t = 0.5;
		float coul = 0.0;
		float cl_h = nc_sandstone_cliff_field(v_wp, is_tepui, bed_t, coul);
		float nyq_c = 1.0 - smoothstep(0.45, 2.4, px_3d);
		if (nyq_c > 0.01) {
			float eps_c = clamp(px_3d * 0.85, 0.16, 0.55);
			float d1, d2;
			float gx = nc_sandstone_cliff_field(v_wp + vec3(eps_c, 0.0, 0.0), is_tepui, d1, d2) - cl_h;
			float gy = nc_sandstone_cliff_field(v_wp + vec3(0.0, eps_c, 0.0), is_tepui, d1, d2) - cl_h;
			float gz = nc_sandstone_cliff_field(v_wp + vec3(0.0, 0.0, eps_c), is_tepui, d1, d2) - cl_h;
			vec3 grad = vec3(gx, gy, gz) / eps_c;
			grad -= wn * dot(grad, wn);
			wn = nc_safe_n(wn - grad * (0.82 * cliff_w * nyq_c), wn);
		}

		vec3 rs_a, tp_a; vec2 rs_n, tp_n; float rs_r, tp_r;
		nc_sample_cliff_tri(red_ss_alb, red_ss_nrm, red_ss_rgh, v_wp, w_lat, dpdx, dpdy, 1.0 / 3.6, rs_a, rs_n, rs_r);
		nc_sample_cliff_tri(tepui_alb, tepui_nrm, tepui_rgh, v_wp, w_lat, dpdx, dpdy, 1.0 / 3.8, tp_a, tp_n, tp_r);

		// Red Navajo cross-bedded sandstone with dark vertical manganese desert-varnish parting-seep curtains on `-Z` shady walls!
		vec3 red_bed = mix(vec3(0.54, 0.21, 0.12), vec3(0.76, 0.37, 0.20), bed_t) * (0.58 + 0.82 * rs_a);
		float streak = smoothstep(0.62, 0.88, nc_vn(vec2((v_wp.x + v_wp.z * 0.7) * 0.22, v_wp.y * 0.008), 127.0));
		float north_shade = smoothstep(-0.1, 0.6, -wn.z);
		red_bed = mix(red_bed, red_bed * vec3(0.28, 0.24, 0.24), streak * (0.38 + 0.48 * north_shade));

		// Silver-grey orthoquartzite tepui caprock above +408 m unconformity on `benches`
		vec3 grey_cap = mix(vec3(0.46, 0.48, 0.51), vec3(0.66, 0.67, 0.70), bed_t) * (0.60 + 0.80 * tp_a);
		vec3 cl_col = mix(red_bed, grey_cap, tepui_unconf_w);
		cl_col *= 1.0 - 0.42 * coul;

		c = mix(c, cl_col, cliff_w);
		vec2 cl_nm = mix(rs_n, tp_n, tepui_unconf_w);
		wn = nc_safe_n(wn + vec3(cl_nm.x * w_lat.y, cl_nm.y, cl_nm.x * w_lat.x) * (0.88 * cliff_w * det_fade), wn);
		rough = mix(rough, 0.85, cliff_w);
		ao *= mix(1.0, clamp(1.0 - 0.40 * coul, 0.28, 1.0), cliff_w);
	} else {
		wn = nc_safe_n(wn + vec3(tn_ground.x, 0.0, tn_ground.y) * (0.34 * det_fade), wn);
	}

	float shore_damp = smoothstep(0.58, 0.95, raw_wet);
	if (shore_damp > 0.01) {
		c *= mix(1.0, 0.72, shore_damp);
		rough = mix(rough, 0.56, shore_damp * 0.65);
	}

	if (!FRONT_FACING) {
		wn = -wn;
	}
	ALBEDO = k_albedo(clamp(c, vec3(0.0), vec3(2.0)));
	NORMAL = nc_safe_n((VIEW_MATRIX * vec4(wn, 0.0)).xyz, vec3(0.0, 0.0, 1.0));
	ROUGHNESS = clamp(rough, 0.54, 0.96);
	SPECULAR = clamp(spec, 0.08, 0.20);
	AO = clamp(ao, 0.20, 1.0);
	AO_LIGHT_AFFECT = 0.52;
}
