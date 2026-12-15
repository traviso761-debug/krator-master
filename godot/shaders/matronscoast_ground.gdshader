shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Matron's Coast / Snail Coast 1K-PBR Ground & Strata Shader (`godot/shaders/matronscoast_ground.gdshader`)
//   station_mode == 0 (`skerry`):     Drowned granite skerries, biogenic Coquina Conch-Middens, opalescent Mucus Highways
//   station_mode == 1 (`browsewood`): Mainland rainforest leaf-mould, ironcoal base, 3 intersecting Mucus Silver-Highways
//   station_mode == 2 (`kelpfront`):  Wave-sprayed coquina & wrack kelp-grazing littoral bench + coastal bluff
//   station_mode == 3 (`cloudslope`): +2,150 m mossy granite gorge & 6-tread shell-cemented travertine tufa cataract
// Strictly `0.0` EMISSION at all hours; matte biological & geological surfaces (`ROUGHNESS >= 0.68..0.93`).

#include "res://shaders/kcolour.gdshaderinc"

uniform int station_mode = 0;
uniform float mist_k = 0.35;
uniform bool use_vc = true;
uniform bool has_far_col_tex = false;
uniform sampler2D far_col_tex : filter_linear, repeat_disable;
uniform vec4 far_col_box = vec4(-2240.0, -2240.0, 0.03125, 141.0);

uniform bool has_nc_tex = false;
uniform sampler2D normal_cav_tex : filter_linear, repeat_disable;
uniform vec4 nc_box = vec4(-320.0, -320.0, 0.5, 0.0);
uniform vec2 nc_dims = vec2(321.0, 321.0);

// s0: Wet rainforest leaf-mould (`ground.cloudforest.litter`)
uniform sampler2D s0_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s0_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s0_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// s1: Crushed biogenic coquina shell bank (`ground.lakebed.shells`)
uniform sampler2D s1_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s1_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s1_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// s2: Drowned skerry & mountain granite (`rock.granite.tor`)
uniform sampler2D s2_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s2_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s2_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// s3: Opalescent Mucus Silver-Highway & shell-tufa sinter (`ground.sinter.opaline`)
uniform sampler2D s3_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s3_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s3_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// s4: Deep mossy rainforest carpet (`ground.moss002`)
uniform sampler2D s4_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s4_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s4_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn_mesh;
varying vec3 v_vc;

vec3 mc_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-7 ? v * inversesqrt(l2) : fb;
}

vec2 mc_rot37(vec2 p) {
	return vec2(0.7986355 * p.x - 0.6018150 * p.y, 0.6018150 * p.x + 0.7986355 * p.y);
}

vec2 mc_hash22(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	vec3 p3 = fract(vec3(pm.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.xx + p3.yz) * p3.zy);
}

float mc_vn(vec2 p, float salt) {
	vec2 q = mod(p, 4096.0) + vec2(salt * 1.73, salt * 2.91);
	vec2 i = floor(q);
	vec2 f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(mc_hash22(i).x, mc_hash22(i + vec2(1.0, 0.0)).x, u.x),
		mix(mc_hash22(i + vec2(0.0, 1.0)).x, mc_hash22(i + vec2(1.0, 1.0)).x, u.x),
		u.y
	);
}

float mc_fbm(vec2 p, float salt) {
	return 0.65 * mc_vn(p, salt) + 0.35 * mc_vn(mc_rot37(p) * 2.13 + 3.4, salt + 7.0);
}

void mc_sample_dual(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec3 wp, vec2 dpdx_xz, vec2 dpdy_xz, vec3 dpdx_3, vec3 dpdy_3,
	float inv_tile, float blend_w, float cliff_k,
	out vec3 out_a, out vec2 out_n, out float out_r
) {
	vec2 uv1 = wp.xz * inv_tile;
	float sc2 = inv_tile * 0.59;
	vec2 p_cliff = vec2((wp.x - wp.z) * 0.7071 + wp.y * 0.16, wp.y * 1.04 + (wp.x + wp.z) * 0.14);
	vec2 uv2 = mix(mc_rot37(wp.xz), p_cliff, cliff_k) * sc2 + vec2(0.31, 0.67);
	vec2 duv2_dx = mix(mc_rot37(dpdx_xz), vec2((dpdx_3.x - dpdx_3.z) * 0.7071 + dpdx_3.y * 0.16, dpdx_3.y * 1.04 + (dpdx_3.x + dpdx_3.z) * 0.14), cliff_k) * sc2;
	vec2 duv2_dy = mix(mc_rot37(dpdy_xz), vec2((dpdy_3.x - dpdy_3.z) * 0.7071 + dpdy_3.y * 0.16, dpdy_3.y * 1.04 + (dpdy_3.x + dpdy_3.z) * 0.14), cliff_k) * sc2;
	vec3 a1 = k_tex(max(textureGrad(t_a, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rgb, vec3(0.0)));
	vec3 a2 = k_tex(max(textureGrad(t_a, uv2, duv2_dx, duv2_dy).rgb, vec3(0.0)));
	vec2 n1 = textureGrad(t_n, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rg * 2.0 - 1.0;
	vec2 n2 = textureGrad(t_n, uv2, duv2_dx, duv2_dy).rg * 2.0 - 1.0;
	float r1 = textureGrad(t_r, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).r;
	float r2 = textureGrad(t_r, uv2, duv2_dx, duv2_dy).r;
	float w = max(blend_w * 0.46, cliff_k * 0.92);
	out_a = mix(a1, a2, w);
	out_n = mix(n1, n2, w);
	out_r = mix(r1, r2, w);
}

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn_mesh = mc_safe_n((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz, vec3(0.0, 1.0, 0.0));
	v_vc = COLOR.rgb;
}

void fragment() {
	vec3 wp = v_wp;
	vec3 wn = mc_safe_n(v_wn_mesh, vec3(0.0, 1.0, 0.0));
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
	float cliff_k = smoothstep(0.22, 0.54, slope);
	vec3 dpdx_3 = dFdx(wp);
	vec3 dpdy_3 = dFdy(wp);
	vec2 dpdx_xz = dpdx_3.xz;
	vec2 dpdy_xz = dpdy_3.xz;
	float macro_n = mc_fbm(wp.xz * 0.018, 11.0);
	float fine_n = mc_fbm(wp.xz * 0.13, 29.0);

	vec3 a_lit, a_shl, a_grn, a_muc, a_mos;
	vec2 n_lit, n_shl, n_grn, n_muc, n_mos;
	float r_lit, r_shl, r_grn, r_muc, r_mos;
	mc_sample_dual(s0_alb, s0_nrm, s0_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.24, macro_n, cliff_k, a_lit, n_lit, r_lit);
	mc_sample_dual(s1_alb, s1_nrm, s1_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.28, macro_n, cliff_k, a_shl, n_shl, r_shl);
	mc_sample_dual(s2_alb, s2_nrm, s2_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.19, macro_n, cliff_k, a_grn, n_grn, r_grn);
	mc_sample_dual(s3_alb, s3_nrm, s3_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.30, macro_n, cliff_k, a_muc, n_muc, r_muc);
	mc_sample_dual(s4_alb, s4_nrm, s4_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.26, macro_n, cliff_k, a_mos, n_mos, r_mos);

	// Detect baked synthetic masks from vertex colour (`highway` silver-violet, `coquina` warm shell-cream, `tufa` cataract white)
	float highway_k = smoothstep(0.04, 0.14, vc.b - vc.g) * smoothstep(0.45, 0.68, vc.b);
	float shell_k = smoothstep(0.52, 0.74, 0.5 * (vc.r + vc.g)) * (1.0 - highway_k);

	// Forest leaf-mould & hyper-humid moss carpet base
	vec3 forest_base = mix(a_lit * vec3(0.32, 0.36, 0.24), a_mos * vec3(0.24, 0.44, 0.23), 0.48 + 0.36 * macro_n);
	vec2 nrm_xy = mix(n_lit, n_mos, 0.52);
	float rgh = 0.88;

	// Steep exposures: lower granite basement (`shroudhills-granite`) under upper carbonate/coquina beds (`ria-carbonate-bluff`)
	float grn_top = station_mode == 3 ? 38.0 : 9.0;
	float carb_band = smoothstep(grn_top - 2.0, grn_top + 4.0, wp.y);
	float bed_wave = 0.5 + 0.5 * sin(wp.y * 1.35 + 2.8 * macro_n + 0.9 * fine_n);
	vec3 cliff_col = mix(
		a_grn * vec3(0.48, 0.50, 0.50),
		mix(a_shl * vec3(0.76, 0.73, 0.66), a_grn * vec3(0.56, 0.54, 0.48), 0.35 * bed_wave),
		carb_band
	);
	vec3 alb = mix(forest_base, cliff_col, cliff_k * 0.88);
	nrm_xy = mix(nrm_xy, mix(n_grn, n_shl, carb_band), cliff_k * 0.88);

	// Coquina conch-midden & littoral wrack bench (`kelpfront` & `skerry` shell aprons, `cloudslope` tufa cataract)
	vec3 coquina_col = mix(a_shl * vec3(0.84, 0.81, 0.73), a_muc * vec3(0.88, 0.87, 0.83), station_mode == 3 ? 0.65 : 0.25);
	alb = mix(alb, coquina_col, shell_k * 0.84);
	nrm_xy = mix(nrm_xy, n_shl, shell_k * 0.78);
	rgh = mix(rgh, 0.83, shell_k);

	// Sunken opalescent Mucus Silver-Highways: dried silver-lavender-pearl mucin ribbon (matte-satin, zero emission!)
	float irid_shift = 0.5 + 0.5 * sin(wp.x * 0.55 - wp.z * 0.48 + 3.4 * fine_n);
	vec3 mucin_tint = mix(vec3(0.70, 0.68, 0.79), vec3(0.64, 0.76, 0.76), irid_shift);
	vec3 highway_col = a_muc * mucin_tint;
	alb = mix(alb, highway_col, highway_k * 0.86);
	nrm_xy = mix(nrm_xy, n_muc, highway_k * 0.75);
	rgh = mix(rgh, 0.70, highway_k * 0.85);

	// Intertidal granite & barnacle-rasped megachiton zone on coastal stations (`skerry` & `kelpfront`)
	if (station_mode == 0 || station_mode == 2) {
		float tidal_k = 1.0 - smoothstep(-0.2, 1.8, wp.y);
		vec3 tidal_rock = mix(a_grn * vec3(0.28, 0.31, 0.30), a_shl * vec3(0.56, 0.54, 0.48), 0.35 * fine_n);
		alb = mix(alb, tidal_rock, tidal_k * 0.84);
		nrm_xy = mix(nrm_xy, n_grn, tidal_k * 0.75);
		rgh = mix(rgh, 0.76, tidal_k * 0.65);
	}

	// Gentle tint coupling with station vertex colour & ambient cavity occlusion
	alb = mix(alb, alb * clamp(vc * 2.1, vec3(0.55), vec3(1.35)), 0.24);
	alb *= mix(1.0, 0.70, clamp(cav * 0.85, 0.0, 1.0));

	vec3 t_world = mc_safe_n(vec3(1.0, 0.0, 0.0) - wn * wn.x, vec3(1.0, 0.0, 0.0));
	vec3 b_world = mc_safe_n(cross(wn, t_world), vec3(0.0, 0.0, 1.0));
	vec3 n_world = normalize(wn + (t_world * nrm_xy.x + b_world * nrm_xy.y) * 0.52);

	ALBEDO = clamp(alb, vec3(0.015), vec3(0.92));
	NORMAL = normalize((VIEW_MATRIX * vec4(n_world, 0.0)).xyz);
	ROUGHNESS = clamp(rgh - 0.03 * mist_k, 0.68, 0.94);
	METALLIC = 0.0;
	SPECULAR = 0.18;
}
